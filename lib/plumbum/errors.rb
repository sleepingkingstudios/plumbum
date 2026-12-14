# frozen_string_literal: true

require 'plumbum'

module Plumbum
  # Namespace for exceptions raised when handling Plumbum errors.
  module Errors
    autoload :ImmutableError,
      'plumbum/errors/immutable_error'
    autoload :InvalidDependencyError,
      'plumbum/errors/invalid_dependency_error'
    autoload :InvalidKeyError,
      'plumbum/errors/invalid_key_error'
    autoload :MissingDependencyError,
      'plumbum/errors/missing_dependency_error'
    autoload :ShellCommandFailure,
      'plumbum/errors/shell_command_failure'
    autoload :ScopeAlreadyInitializedError,
      'plumbum/errors/scope_already_initialized_error'
    autoload :ScopeNotInitializedError,
      'plumbum/errors/scope_not_initialized_error'
  end
end
