# frozen_string_literal: true

module TypeScriptToZod
  module AST
    module Types
      class UnionType
        attr_reader :types

        def initialize(types:)
          @types = types
        end

        def nullable?
          types.any? { |t| t.is_a?(PrimitiveType) && t.name == "null" }
        end

        def optional?
          types.any? { |t| t.is_a?(PrimitiveType) && t.name == "undefined" }
        end

        def non_null_types
          types.reject { |t| t.is_a?(PrimitiveType) && %w[null undefined].include?(t.name) }
        end
      end
    end
  end
end
