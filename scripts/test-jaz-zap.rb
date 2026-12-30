# typed: strict
# frozen_string_literal: true

require "digest"

# Fakes app helper shutdown and Keychain access for Jaz cask cleanup.
module JazZapFixtures
  def self.verify(script, temporary, check)
    token = "jaz"
    directory = "#{temporary}/process-#{token}"
    home = "#{directory}/home"
    FileUtils.mkdir_p("#{home}/.jaz/acp/claude")
    FileUtils.mkdir_p("#{home}/.jaz/acp/codex-home")
    ps = "#{directory}/ps"
    security = "#{directory}/security"
    log = "#{directory}/security.log"
    fixture_pids = [1234, 5678, 7890]

    File.write(ps, <<~SH)
      #!/bin/sh
      [ "$ZAP_TEST_FAIL" != ps ] || exit 50
      for pid in 1234 5678 7890; do
        [ -f "$ZAP_TEST_STATE/$pid" ] && continue
        case "$pid" in
          1234) printf '%s\\n' "1234 #{directory}/Jaz.app/Contents/MacOS/Jaz" ;;
          5678) printf '%s\\n' "5678 #{directory}/Jaz.app/Contents/Resources/bin/jaz" ;;
          7890) printf '%s\\n' "7890 #{home}/Applications/Jaz Apps/Fixture.app/Contents/MacOS/app_shim" ;;
        esac
      done
      printf '%s\\n' '2345 #{directory}/Other.app/Contents/MacOS/Other'
      printf '%s\\n' '3456 #{directory}/Jaz.app.other/Contents/MacOS/jaz'
      printf '%s\\n' '4567 /opt/homebrew/Cellar/jaz-backend/0.0.350/bin/jaz'
    SH

    File.write(security, <<~RB)
      #!/usr/bin/ruby
      exit 50 if ENV["ZAP_TEST_FAIL"] == "security"
      args = ARGV.dup
      exit 64 unless args.shift == "delete-generic-password"
      service = account = nil
      until args.empty?
        case args.shift
        when "-s" then service = args.shift
        when "-a" then account = args.shift
        else exit 64
        end
      end
      exit 64 if service.nil?
      key = [service, account].compact.join("|")
      log = ENV.fetch("ZAP_TEST_LOG")
      previous = File.exist?(log) ? File.readlines(log, chomp: true).count(key) : 0
      File.open(log, "a") { |file| file.puts(key) }
      exit(previous < 2 ? 0 : 44)
    RB

    [ps, security].each { |path| File.chmod(0755, path) }
    source = script.fetch(:args).fetch(1)
                   .sub("home = Dir.home", "home = #{home.inspect}")
                   .gsub('"/bin/ps"', ps.inspect)
                   .gsub('"/usr/bin/security"', security.inspect)
    source.prepend(<<~RUBY)
      Process.define_singleton_method(:kill) do |signal, pid|
        raise "Refusing non-fixture PID: \#{pid}" unless #{fixture_pids.inspect}.include?(pid)
        state = File.join(ENV.fetch("ZAP_TEST_STATE"), pid.to_s)
        if signal == 0
          raise Errno::ESRCH if File.exist?(state)
          next 1
        end
        raise "Unexpected signal: \#{signal}" unless signal == "TERM"
        raise Errno::ESRCH if File.exist?(state)
        raise Errno::EPERM if ENV["ZAP_TEST_FAIL"] == "kill"
        next 1 if ENV["ZAP_TEST_FAIL"] == "stubborn"
        File.write(state, "stopped")
        1
      end
      def sleep(_duration); end
    RUBY
    env = { "ZAP_TEST_STATE" => directory, "ZAP_TEST_LOG" => log, "ZAP_TEST_FAIL" => "" }
    execute = ->(environment = env) { Open3.capture2e(environment, script.fetch(:executable), "-e", source) }

    output, status = execute.call
    check.call(status.success?, "#{token}: process/Keychain cleanup failed: #{output}")
    check.call(fixture_pids.all? { |pid| File.file?("#{directory}/#{pid}") },
               "#{token}: app helper was left running")

    claude_path = "#{home}/.jaz/acp/claude"
    claude_digest = Digest::SHA256.hexdigest(claude_path)[0, 8]
    claude_service = "Claude Code-credentials-#{claude_digest}"
    codex_home = File.realpath("#{home}/.jaz/acp/codex-home")
    codex_digest = Digest::SHA256.hexdigest(codex_home)[0, 16]
    codex_account = "cli|#{codex_digest}"
    expected = {
      "Jaz Safe Storage"                => 3,
      "dev.wins.jaz.master-key|default" => 3,
      claude_service                    => 3,
      "Codex Auth|#{codex_account}"     => 3,
    }
    calls = File.readlines(log, chomp: true).tally
    check.call(calls == expected, "#{token}: wrong Keychain cleanup scope: #{calls.inspect}")

    output, status = execute.call
    check.call(status.success?, "#{token}: absent helpers and credentials should succeed: #{output}")
    calls = File.readlines(log, chomp: true).tally
    check.call(calls == expected.transform_values { |count| count + 1 },
               "#{token}: cleanup did not stop at absent Keychain items: #{calls.inspect}")

    %w[ps security kill stubborn].each do |failure|
      fixture_pids.each { |pid| FileUtils.rm_f("#{directory}/#{pid}") }
      output, status = execute.call(env.merge("ZAP_TEST_FAIL" => failure))
      check.call(!status.success?, "#{token}: #{failure} failure was swallowed: #{output}")
    end
  end
end
