#!/usr/bin/env bash
set -euo pipefail

tap=$1
base_branch=$2
shift 2
repo=$GITHUB_REPOSITORY
pulls="repos/$repo/pulls"

tap_root=$(brew --repository "$tap")
cd "$tap_root"
worktree_status=$(git status --porcelain)
if [[ -n $worktree_status ]]; then
  echo "Autobump requires a clean tap checkout." >&2
  exit 1
fi

base_commit=$(git rev-parse HEAD)
original_branch=$(git symbolic-ref --quiet --short HEAD || true)
git switch --quiet --detach "$base_commit"

restore_checkout() {
  git reset --quiet --hard "$base_commit" || return
  if [[ -n $original_branch ]]; then
    git switch --quiet "$original_branch"
  fi
}
trap restore_checkout EXIT

push_bump_branch() {
  local ref=$1 package_file=$2 remote_branch remote_changes
  remote_branch=$(git ls-remote --refs origin "$ref") || return
  if [[ -z $remote_branch ]]; then
    git push origin "HEAD:$ref"
    return
  fi

  # A previous attempt can push successfully and fail to open the PR. Reuse
  # that branch only if it contains the same bump, without rewriting it.
  git fetch --no-tags origin "$ref" || return
  remote_changes=$(git diff --name-only "$base_commit...FETCH_HEAD") || return
  if [[ $remote_changes != "$package_file" ]] || ! git diff --quiet HEAD FETCH_HEAD -- "$package_file"; then
    echo "Existing branch $ref contains different changes." >&2
    return 1
  fi
}

close_superseded_bumps() {
  local package=$1 branch=$2 latest=$3 older_prs pr state
  older_prs=$(gh api --paginate --method GET "$pulls" -f state=open -f base="$base_branch" -F per_page=100 |
    jq -r --arg prefix "$package " --arg repo "$repo" --arg branch "$branch" '
      .[] | select(.head.repo.full_name == $repo and .head.ref != $branch and (.title | startswith($prefix))) | .number
    ') || return
  for pr in $older_prs; do
    if ! gh pr close "$pr" --repo "$repo" --delete-branch \
      --comment "Superseded by the automated $package $latest bump."; then
      state=$(gh pr view "$pr" --repo "$repo" --json state --jq .state) || return
      [[ $state =~ ^(CLOSED|MERGED)$ ]] || return 1
    fi
  done
}

bump_package() {
  local package=$1 livecheck outdated latest kind package_file branch ref state title changed_files
  livecheck=$(brew livecheck --json "$tap/$package") || return
  outdated=$(jq -er '.[0].version.outdated | booleans | tostring' <<<"$livecheck") || return
  if [[ $outdated == false ]]; then
    echo "Skipping $package: already up to date"
    return
  fi
  latest=$(jq -er '.[0].version.latest | strings | select(length > 0)' <<<"$livecheck") || return
  if jq -e '.[0].cask' <<<"$livecheck" >/dev/null; then
    kind=cask
    package_file="Casks/$package.rb"
  else
    kind=formula
    package_file="Formula/$package.rb"
  fi

  branch="bump-$package-${latest//[,:]/-}"
  ref="refs/heads/$branch"
  git check-ref-format "$ref" || return
  # The repository's PR endpoint reads the exact head's state. GitHub search
  # can still report a previous bump as open after it has merged.
  state=$(gh api --method GET "$pulls" -f state=all -f base="$base_branch" -f head="${repo%%/*}:$branch" \
    --jq 'if any(.[]; .state == "open") then "open" else .[0].state // empty end') || return
  if [[ $state == closed ]]; then
    echo "Skipping $package: a merged or closed PR already targets $latest"
    return
  fi
  if [[ $state != open ]]; then
    brew "bump-$kind-pr" --write-only --commit "--version=$latest" "$tap/$package" || return
    changed_files=$(git diff --name-only "$base_commit" HEAD) || return
    if [[ $changed_files != "$package_file" ]]; then
      echo "Homebrew did not commit the expected update to $package_file." >&2
      return 1
    fi
    title=$(git log -1 --format=%s) || return
    push_bump_branch "$ref" "$package_file" || return
    gh pr create --repo "$repo" --base "$base_branch" --head "$branch" --title "$title" \
      --body "Automated update prepared with Homebrew from the livecheck release $latest." || return
  else
    echo "Skipping $package: open PR already targets $latest"
  fi

  close_superseded_bumps "$package" "$branch" "$latest"
}

failed_packages=()
for package in "$@"; do
  if ! bump_package "$package"; then
    echo "::error::Failed to bump $package; continuing with remaining packages"
    failed_packages+=("$package")
  fi
  git reset --quiet --hard "$base_commit"
done

if [[ ${#failed_packages[@]} -gt 0 ]]; then
  echo "::error::Bump failed for: ${failed_packages[*]}"
  {
    echo '### Failed package bumps'
    printf -- '- %s\n' "${failed_packages[@]}"
  } >> "$GITHUB_STEP_SUMMARY"
  exit 1
fi
