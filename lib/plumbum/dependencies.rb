# frozen_string_literal: true

require 'plumbum'

module Plumbum
  # Dependencies provide a standard interface that abstracts side effects.
  #
  # Dependency classes wrap side effects such as accessing the file system,
  # reading from or writing to standard IO streams, or performing system
  # commands.
  #
  # Each dependency class also provides a `::Mock` version that isolates that
  # functionality. For example, the file system mock creates an in-memory data
  # structure that simulates reading and writing files without making any
  # changes to the actual file system.
  module Dependencies
    autoload :Clock,        'plumbum/dependencies/clock'
    autoload :FileSystem,   'plumbum/dependencies/file_system'
    autoload :ShellCommand, 'plumbum/dependencies/shell_command'
    autoload :StandardIo,   'plumbum/dependencies/standard_io'

    @semaphore = Thread::Mutex.new

    # @return [Plumbum::ManyProvider] a provider for the standard dependencies.
    def self.default_provider
      @semaphore.synchronize do
        @default_provider ||= Plumbum::ManyProvider.new(
          values: {
            clock:         Clock.new,
            file_system:   FileSystem.new,
            shell_command: ShellCommand.new,
            standard_io:   StandardIo.new
          }
        )
      end
    end

    # A provider for the standard dependencies.
    #
    # The returned provider is a lazy delegator that wraps a multiple provider.
    # If the delegate is used without configuring a specific provider, it will
    # return a default provider with the standard dependency values:
    #
    # - `provider.get(:clock)
    # - `provider.get(:file_system)`
    # - `provider.get(:shell_command)`
    # - `provider.get(:standard_io)`
    #
    # The delegate can also be configured with a specific provider (for example,
    # a thread-local provider scoped to each test in a test environment). The
    # delegate *must* be configured *before* any of the dependencies are
    # referenced; otherwise, a Plumbum::Errors::ImmutableError will be raised.
    #
    # @return [Plumbum::Providers::Delegate] the provider for the standard
    #   dependencies.
    def self.provider
      @semaphore.synchronize do
        @provider ||= Plumbum::Providers::Delegate.new(write_once: true) do
          Plumbum::Dependencies.default_provider
        end
      end
    end
  end
end
