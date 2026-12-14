# frozen_string_literal: true

require 'plumbum/errors/scope_not_initialized_error'

RSpec.describe Plumbum::Errors::ScopeNotInitializedError do
  it { expect(described_class).to be < StandardError }
end
