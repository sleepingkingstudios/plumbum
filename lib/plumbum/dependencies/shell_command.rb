# frozen_string_literal: true

require 'open3'

require 'plumbum/dependencies'
require 'plumbum/errors/shell_command_failure'

module Plumbum::Dependencies
  # Utility wrapper for running shell commands and capturing output.
  #
  # @example Run A Shell Command
  #   result = shell_command.call('bundler-audit')
  #   # Runs the `bundler-audit` command. The shell command outputs to STDOUT
  #   # and STDERR as normal.
  #
  #   result.class
  #   #=> Cuprum::Result
  #   result.success?
  #   #=> true
  #
  # @example Run A Shell Command With Custom Environment
  #   directory = './install'
  #   arguments = [directory]
  #
  #   shell_command.call('bundler-audit', arguments:)
  #   # Runs the `bundler-audit ./install` command.
  #
  # @example Run A Shell Command With Options
  #   options = { format: :json, quiet: true }
  #
  #   shell_command.call('bundler-audit', options:)
  #   # Runs the `bundler-audit --format=json --quiet` command.
  #
  # @example Run A Shell Command With Custom Environment
  #   environment = { bundle_gemfile: 'gemfiles/extras.gemfile'}
  #
  #   shell_command.call('bundler-audit', environment:)
  #   # Runs the `BUNDLE_GEMFILE=gemfiles/extras.gemfile bundler-audit` command.
  #
  # @example Run A Shell Command And Capture Output
  #   result = shell_command.capture('bundler-audit')
  #   # Runs the `bundler-audit` command and captures the STDERR and STDOUT
  #   # output streams.
  #
  #   result.class
  #   #=> Cuprum::Result
  #   result.success?
  #   #=> true
  #
  #   result.value.class
  #   #=> Plumbum::Dependencies::ShellCommand::CapturedOutput
  #   result.value.status.exitstatus
  #   #=> 0 # The status code returned by the command.
  #   result.value.error
  #   #=> The captured STDERR output.
  #   result.value.output
  #   #=> The captured STDOUT output.
  class ShellCommand
    # Data object representing the captured output and status of a process.
    CapturedOutput = Data.define(:error, :output, :status) do
      # @return [true, false] true if the process was successful, otherwise
      #   false.
      def success? = status.success?
    end

    # @overload capture(command,.arguments: [], environment: {}, options: {})
    #   Executes the shell command and returns the captured output.
    #
    #   @param command [String] the command to run.
    #   @param arguments [Array<String>] command-line flags or arguments to pass
    #     to the command.
    #   @param enviroment [Hash<String, Object>] environment variables to set
    #     for the command.
    #   @param options [Hash<String, Object>] command line options and values to
    #     pass to the command.
    #
    #   @return [Cuprum::Result<Plumbum::Dependencies::ShellCommand::CapturedOutput>]
    #     a Result wrapping the process status and captured output. The Result
    #     will have a status of :success if the process ran successfully;
    #     otherwise, the Result will have a status of :failure
    def capture(command, **)
      value = capture_command(command, **)

      return Cuprum::Result.new(value:) if value.success?

      error = Plumbum::Errors::ShellCommandFailure.new(
        command:,
        details:     value.error,
        exit_status: value.status.exitstatus
      )

      Cuprum::Result.new(error:, value:)
    end

    # @overload spawn(command, arguments: [], enviroment:, options: {})
    #   Spawns a process to run the shell command.
    #
    #   @param command [String] the command to run.
    #   @param arguments [Array<String>] command-line flags or arguments to pass
    #     to the command.
    #   @param enviroment [Hash<String, Object>] environment variables to set
    #     for the command.
    #   @param options [Hash<String, Object>] command line options and values to
    #     pass to the command.
    #
    #   @return [Cuprum::Result<nil>] a result with status :success if the
    #     process ran successfully; otherwise, a result with status :failure and
    #     an Error.
    def spawn(command, **)
      status = spawn_command(command, **)

      return Cuprum::Result.new if status.success?

      error = Plumbum::Errors::ShellCommandFailure.new(
        command:,
        exit_status: status.exitstatus
      )

      Cuprum::Result.new(error:)
    end

    private

    def blank?(value)
      value.nil? || (value.respond_to?(:empty?) && value.empty?)
    end

    def build_command(command, arguments: nil, environment: nil, options: nil)
      # @todo [RUBY_VERSION <= '3.3'] remove || {} fallbacks.
      [
        format_environment(**(environment || {})),
        command,
        format_arguments(*arguments),
        format_options(**(options || {}))
      ]
        .reject { |value| value.nil? || value.empty? }
        .join(' ')
    end

    def capture_command(command, **)
      command = build_command(command, **)

      output, error, status = Open3.capture3(command)

      CapturedOutput.new(output:, error:, status:)
    end

    def format_arguments(*arguments)
      arguments.join(' ')
    end

    def format_environment(**environment)
      environment
        .reject { |_, value| blank?(value) }
        .map do |key, value|
          key = tools.string_tools.underscore(key.to_s).upcase

          "#{key}=#{value.inspect}"
        end
        .join(' ')
    end

    def format_options(**options) # rubocop:disable Metrics/AbcSize, Metrics/CyclomaticComplexity, Metrics/MethodLength
      options
        .reject { |_, value| blank?(value) }
        .map do |key, value|
          next if value.nil? || (value.respond_to?(:empty?) && value.empty?)

          key   = key.to_s
          value = value.inspect

          next "#{key}=#{value}" if key.start_with?('-')

          key = tools.string_tools.underscore(key).tr('_', '-')

          "#{key.length == 1 ? '-' : '--'}#{key}=#{value}"
        end
        .join(' ')
    end

    def spawn_command(command, **)
      command   = build_command(command, **)
      pid       = Process.spawn(command)
      _, status = Process.wait2(pid)

      status
    end

    def tools
      SleepingKingStudios::Tools::Toolbelt.instance
    end
  end
end
