# frozen_string_literal: true

require 'plumbum/errors'

module Plumbum::Errors
  # Exception raised when reading an uninitialized scoped provider value.
  class ScopeNotInitializedError < StandardError; end
end
