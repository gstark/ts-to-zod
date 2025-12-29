# frozen_string_literal: true

module TypeScriptToZod
  module AST
    module Types
      UnionType = Data.define(:types) do
        def nullable?
          types.any? { |type| type.is_a?(PrimitiveType) && type.name == "null" }
        end

        def optional?
          types.any? { |type| type.is_a?(PrimitiveType) && type.name == "undefined" }
        end

        def non_null_types
          types.reject { |type| type.is_a?(PrimitiveType) && %w[null undefined].include?(type.name) }
        end
      end
    end
  end
end
