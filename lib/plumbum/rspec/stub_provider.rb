# frozen_string_literal: true

require 'sleeping_king_studios/tools/toolbox/mixin'

require 'plumbum/rspec'

module Plumbum::RSpec
  # Helper methods for stubbing the values of Plumbum providers in RSpec tests.
  module StubProvider
    extend SleepingKingStudios::Tools::Toolbox::Mixin

    # Class methods to extend when including StubProvider.
    module ClassMethods
      # @overload stub_provider(provider, key, value = nil, &)
      #
      # (see Plumbum::RSpec::StubProvider#stub_provider)
      def stub_provider(...)
        before(:example) { stub_provider(...) }
      end
    end

    class << self
      # @api private
      def stub_block(example, provider, key, &block)
        presence = lambda do |requested_key|
          block.call(requested_key) != Plumbum::UNDEFINED
        end

        stub_provider_method(example, provider, :get,  key.to_s,   &block)
        stub_provider_method(example, provider, :get,  key.to_sym, &block)
        stub_provider_method(example, provider, :has?, key.to_s,   &presence)
        stub_provider_method(example, provider, :has?, key.to_sym, &presence)
      end

      # @api private
      def stub_value(example, provider, key, value)
        presence = value != Plumbum::UNDEFINED

        stub_provider_method(example, provider, :get,  key.to_s,   value)
        stub_provider_method(example, provider, :get,  key.to_sym, value)
        stub_provider_method(example, provider, :has?, key.to_s,   presence)
        stub_provider_method(example, provider, :has?, key.to_sym, presence)
      end

      # Verifies the provider has the given key.
      #
      # @param provider [Plumbum::Provider] the provider to stub.
      # @param key [String, Symbol] the key to verify.
      #
      # @return void
      #
      # @raise [ArgumentError] if the key is not a valid String or Symbol.
      # @raise [Plumbum::Errors::InvalidKeyError] if the key is not supported
      #   by the provider.
      def validate_key(provider, key)
        SleepingKingStudios::Tools::Toolbelt
          .instance
          .assertions
          .validate_name(key, as: :key)

        return if provider.has?(key)

        return if provider.send(:raw_value, key.to_s) == Plumbum::UNDEFINED

        provider_name =
          provider.respond_to?(:name) ? provider.name : provider.class.name

        raise Plumbum::Errors::InvalidKeyError,
          "invalid key #{key.inspect} for #{provider_name}"
      end

      private

      def stub_provider_method(example, provider, name, key, value = nil, &)
        receive_mocked_method = example.receive(name).then do |mock|
          if block_given?
            mock.with(key, &)
          else
            mock.with(key).and_return(value)
          end
        end

        example.allow(provider).to(receive_mocked_method)
      end
    end

    # Stubs the value of a specific key for a provider for the current spec.
    #
    # @param provider [Plumbum::Provider] the provider to stub.
    # @param key [String, Symbol] the key to stub.
    # @param value [Object] the temporary value to assign for the key.
    #
    # @return [Symbol] the stubbed key.
    #
    # @raise [Plumbum::Errors::InvalidKeyError] if the key is not supported by
    #   the provider.
    def stub_provider(provider, key, value = nil, &)
      StubProvider.validate_key(provider, key)

      unless RSpec::Mocks.space.registered?(provider)
        allow(provider).to receive(:get).and_call_original
        allow(provider).to receive(:has?).and_call_original
      end

      if block_given?
        StubProvider.stub_block(self, provider, key, &)
      else
        StubProvider.stub_value(self, provider, key, value)
      end
    end
  end
end
