# frozen_string_literal: true

require 'plumbum'

module Plumbum
  # Namespaces for scoped providers with temporary scope and Fiber isolation.
  module Scoped
    autoload :OneProvider, 'plumbum/scoped/one_provider'
  end
end
