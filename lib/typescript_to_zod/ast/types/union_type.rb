# frozen_string_literal: true

# Represents a TypeScript union type in the AST.
#
# Union types combine multiple types with the `|` operator. A value of a union
# type can be any one of the constituent types. This class provides helper
# methods to detect nullable and optional patterns commonly used in TypeScript.
#
# @example TypeScript: string | number
#   UnionType.new(types: [
#     PrimitiveType.new(name: "string"),
#     PrimitiveType.new(name: "number")
#   ])
#
# @example TypeScript: User | null (nullable pattern)
#   union = UnionType.new(types: [ReferenceType.new(name: "User"), PrimitiveType.new(name: "null")])
#   union.nullable?  # => true
#
# @!attribute [r] types
#   @return [Array<Object>] The constituent types of this union

module TypeScriptToZod
  module AST
    module Types
      UnionType = Data.define(:types) do
        # Checks if this union includes null, indicating a nullable type.
        #
        # In TypeScript, `T | null` is a common pattern for nullable values.
        # This is converted to `.nullable()` in Zod.
        #
        # @return [Boolean] true if null is one of the union types
        def nullable?
          types.any? { |type| type.is_a?(PrimitiveType) && type.name == "null" }
        end

        # Checks if this union includes undefined, indicating an optional type.
        #
        # In TypeScript, `T | undefined` indicates a value may be missing.
        # This is converted to `.optional()` in Zod.
        #
        # @return [Boolean] true if undefined is one of the union types
        def optional?
          types.any? { |type| type.is_a?(PrimitiveType) && type.name == "undefined" }
        end

        # Returns the types in this union excluding null and undefined.
        #
        # Used during code generation to extract the "real" types from a
        # nullable or optional union, so they can be wrapped with
        # `.nullable()` or `.optional()` modifiers.
        #
        # @return [Array<Object>] Types excluding null and undefined
        def non_null_types
          types.reject { |type| type.is_a?(PrimitiveType) && %w[null undefined].include?(type.name) }
        end
      end
    end
  end
end
