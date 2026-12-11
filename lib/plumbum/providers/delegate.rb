# frozen_string_literal: true

require 'plumbum/providers'

module Plumbum::Providers
  # A provider that delegates its values to a linked other provider.
  #
  # Use a Delegate provider when you need a level of indirection between the
  # provider definition and its values. For example, a provider might delegate
  # to a static provider in the development and production environments, while
  # using a per-example scoped provider in the test environment.
  class Delegate
    include Plumbum::Provider

    # @param provider [Plumbum::Provider, nil] the initial provider for the
    #   delegate.
    # @param options [Hash] additional options for the provider.
    def initialize(provider = nil, **options, &default)
      super()

      validate_provider(provider)

      @provider  = provider
      @options   = validate_options(options)
      @default   = default
      @semaphore = Thread::Mutex.new if default
    end

    # @return [Plumbum::Provider] the current provider for the delegate.
    def provider
      return @provider if @provider

      if default
        @semaphore.synchronize do
          provider = @provider || default.call

          validate_provider(provider)

          @provider = provider
        end

        return @provider
      end

      nil
    end

    # @param provider [Plumbum::Provider] the current provider for the delegate.
    def provider=(provider)
      validate_provider(provider)

      if write_once? && provider?
        raise Plumbum::Errors::ImmutableError,
          "unable to set provider for #{self.class} - delegate already has " \
          'a provider'
      elsif read_only?
        raise Plumbum::Errors::ImmutableError,
          "unable to set provider for #{self.class} - delegate is read_only"
      end

      # @todo: Handle read-only, write-once.

      @provider = provider
    end

    # @return [true, false] true if the delegate has a defined provider,
    #   otherwise returns false.
    def provider?
      !@provider.nil?
    end

    # @return [true, false] if true, indicates the provider is read only, and an
    #   exception will be raised when attempting to set or change its value(s).
    def read_only?
      options.fetch(:read_only, false)
    end

    private

    attr_reader :default

    # rubocop:disable-next Naming/PredicatePrefix
    def has_value?(...) = provider&.send(:has_value?, ...) || false

    def raw_value(...) = provider&.send(:raw_value, ...)

    def set_value(...) = provider&.set_value(...)

    def valid_key?(...) = provider&.valid_key?(...)

    def validate_provider(provider)
      return if provider.nil?

      tools.assertions.validate_instance_of(
        provider,
        as:       :provider,
        expected: Plumbum::Provider
      )
    end
  end
end
