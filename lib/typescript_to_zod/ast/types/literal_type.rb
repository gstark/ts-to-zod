# frozen_string_literal: true

# Represents a TypeScript literal type in the AST.
#
# Literal types represent exact values rather than general types.
# They are commonly used in union types to create discriminated unions.
#
# @example TypeScript: "active"
#   LiteralType.new(value: "active", value_type: :string)
#
# @example TypeScript: 42
#   LiteralType.new(value: "42", value_type: :number)
#
# @example TypeScript: true
#   LiteralType.new(value: "true", value_type: :boolean)
#
# @!attribute [r] value
#   @return [String] The literal value as a string
#
# @!attribute [r] value_type
#   @return [Symbol] The type of the literal (:string, :number, or :boolean)

module TypeScriptToZod
  module AST
    module Types
      LiteralType = Data.define(:value, :value_type)
    end
  end
end
