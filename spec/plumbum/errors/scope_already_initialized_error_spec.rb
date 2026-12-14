# frozen_string_literal: true

require 'plumbum/errors/scope_already_initialized_error'

RSpec.describe Plumbum::Errors::ScopeAlreadyInitializedError do
  it { expect(described_class).to be < StandardError }
end
