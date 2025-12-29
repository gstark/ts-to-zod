# frozen_string_literal: true

# Represents a property within a TypeScript interface or object type.
#
# Property signatures define the name, type, and optionality of object
# properties. They appear in interfaces and inline object types.
#
# @example TypeScript: name: string
#   PropertySignature.new(
#     name: "name",
#     type: PrimitiveType.new(name: "string"),
#     optional: false
#   )
#
# @example TypeScript: age?: number (optional property)
#   PropertySignature.new(
#     name: "age",
#     type: PrimitiveType.new(name: "number"),
#     optional: true
#   )
#
# @!attribute [r] name
#   @return [String] The property's identifier name
#
# @!attribute [r] type
#   @return [Object] The property's type node
#
# @!attribute [r] optional
#   @return [Boolean] Whether the property is marked optional with `?`

module TypeScriptToZod
  module AST
    PropertySignature = Data.define(:name, :type, :optional) do
      def initialize(name:, type:, optional: false)
        super
      end

      # Returns whether this property is optional.
      #
      # Optional properties in TypeScript use the `?` syntax (e.g., `age?: number`).
      # In Zod, this is represented with `.optional()`.
      #
      # @return [Boolean] true if the property is optional
      def optional?
        optional
      end
    end
  end
end
