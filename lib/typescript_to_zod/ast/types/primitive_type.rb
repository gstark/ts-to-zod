# frozen_string_literal: true

# Represents a TypeScript primitive (built-in) type in the AST.
#
# Primitive types are the fundamental types provided by TypeScript itself,
# such as string, number, boolean, null, undefined, etc.
#
# @example TypeScript: string
#   PrimitiveType.new(name: "string")
#
# @example TypeScript: null
#   PrimitiveType.new(name: "null")
#
# @!attribute [r] name
#   @return [String] The name of the primitive type

module TypeScriptToZod
  module AST
    module Types
      # List of all recognized TypeScript primitive type names.
      PRIMITIVES = %w[string number boolean null undefined any unknown void never bigint].freeze

      PrimitiveType = Data.define(:name) do
        # Checks if a given name is a recognized primitive type.
        #
        # @param name [String] The type name to check
        # @return [Boolean] true if the name is a primitive type
        #
        # @example
        #   PrimitiveType.primitive?("string")  # => true
        #   PrimitiveType.primitive?("User")    # => false
        def self.primitive?(name)
          PRIMITIVES.include?(name)
        end
      end
    end
  end
end
