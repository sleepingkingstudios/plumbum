# frozen_string_literal: true

require 'plumbum'

module Plumbum
  # Namespace for Provider implementations.
  module Providers
    autoload :Delegate, 'plumbum/providers/delegate'
    autoload :Lazy,     'plumbum/providers/lazy'
    autoload :Plural,   'plumbum/providers/plural'
    autoload :Scoped,   'plumbum/providers/scoped'
    autoload :Singular, 'plumbum/providers/singular'
  end
end
