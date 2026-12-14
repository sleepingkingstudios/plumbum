# frozen_string_literal: true

require 'plumbum/errors/scope_already_initialized_error'
require 'plumbum/errors/scope_not_initialized_error'
require 'plumbum/scoped'

module Plumbum::Scoped
  # Singular provider with temporary scope and Fiber isolation.
  #
  # A Scoped provider is not initialized with a value, nor can you set a value
  # directly (the provider is read-only). Instead, use the `#with_value` method
  # to set the value for the scope of the block.
  #
  # The value is automatically deleted after the block, even if the block raises
  # an exception or throws a Symbol. If you try to use another `#with_values`
  # block inside the first, an exception will be raised.
  #
  # Internally, the value is stored using the `Fiber.[]` method. This means that
  # sibling Fibers and Threads each store their own version of the value (for
  # example, the current request in a multi-threaded or multi-fiber web server).
  #
  # Any child Fibers and Threads will inherit the provider value (if any). For
  # example, a process that spawns a number of Fibers or Threads to process data
  # in parallel will share any Scoped provider values defined in the parent
  # thread; however, Scoped provider values defined in the child threads will
  # not propagate to the parent or siblings.
  #
  # @example
  #   session = Session.new(username: 'Alan Bradley')
  #
  #   session_provider.with_value(session) do
  #     process_request
  #   end
  class OneProvider
    include Plumbum::Provider

    # @param key [String, Symbol] the key used to identify the provided value.
    def initialize(key)
      tools
        .assertions
        .validate_name(key, as: :key)

      @key      = key.to_s
      @data_key = :"plumbum_provider_#{object_id}"
    end

    # @return [String] the key matched by the provider.
    attr_reader :key

    # @return [true] the provider is read only, and an exception will be raised
    #   when attempting to set or change its value.
    def read_only? = true

    # @!method set(key, value)
    #   Raises an exception.
    #
    #   Use the #with_value method instead to set a value.
    #
    #   @raise Plumbum::Errors::ImmutableError

    # @return [Object] the provided value.
    #
    # @raise [Plumbum::Errors::ScopeNotInitializedError] if the provider does
    #   not have a scoped value.
    #
    # @see #with_value.
    def value
      if Fiber[data_key].nil?
        raise Plumbum::Errors::ScopeNotInitializedError,
          "unable to read value for key #{key.inspect} - not in scoped block"
      end

      Fiber[data_key].fetch(:value)
    end

    # Sets the value of the provider within the block scope.
    def with_value(value, &block)
      unless Fiber[data_key].nil?
        raise Plumbum::Errors::ScopeAlreadyInitializedError,
          "unable to write value #{value.inspect} for key #{key.inspect} - " \
          'key already exists with value ' \
          "#{Fiber[data_key].fetch(:value).inspect}"
      end

      Fiber[data_key] = { value: }

      block.call
    ensure
      Fiber[data_key] = nil
    end

    # @return [false] the provider is read only, and an exception will be raised
    #   when attempting to set or change its value.
    def write_once? = false

    private

    attr_reader :data_key

    # rubocop:disable-next Naming/PredicatePrefix
    def has_value?(key, **)
      return false unless key == self.key

      !Fiber[data_key].nil?
    end

    def raw_value(key) = key == self.key ? value : nil

    def valid_key?(key) = key == self.key
  end
end
