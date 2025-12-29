# frozen_string_literal: true

module TypeScriptToZod
  module AST
    module Types
      PRIMITIVES = %w[string number boolean null undefined any unknown void never bigint].freeze

      PrimitiveType = Data.define(:name) do
        def self.primitive?(name)
          PRIMITIVES.include?(name)
        end
      end
    end
  end
end
