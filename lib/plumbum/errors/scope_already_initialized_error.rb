# frozen_string_literal: true

require 'plumbum/errors'

module Plumbum::Errors
  # Exception raised when writiing an already initialized scoped provider value.
  class ScopeAlreadyInitializedError < StandardError; end
end
