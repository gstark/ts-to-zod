# frozen_string_literal: true

module TypeScriptToZod
  module AST
    module Types
      class PrimitiveType
        attr_reader :name

        PRIMITIVES = %w[string number boolean null undefined any unknown void never bigint].freeze

        def initialize(name:)
          @name = name
        end

        def self.primitive?(name)
          PRIMITIVES.include?(name)
        end
      end
    end
  end
end
