# frozen_string_literal: true

# Represents a TypeScript interface declaration in the AST.
#
# Interfaces define object shapes with named, typed properties. They are
# converted to `z.object()` schemas during code generation.
#
# @example TypeScript: interface User { name: string; age?: number; }
#   InterfaceDeclaration.new(
#     name: "User",
#     properties: [
#       PropertySignature.new(name: "name", type: PrimitiveType.new(name: "string")),
#       PropertySignature.new(name: "age", type: PrimitiveType.new(name: "number"), optional: true)
#     ],
#     exported: false
#   )
#
# @!attribute [r] name
#   @return [String] The interface's identifier name
#
# @!attribute [r] properties
#   @return [Array<PropertySignature>] The interface's property definitions
#
# @!attribute [r] exported
#   @return [Boolean] Whether the interface was declared with `export`

module TypeScriptToZod
  module AST
    InterfaceDeclaration = Data.define(:name, :properties, :exported) do
      def initialize(name:, properties:, exported: false)
        super
      end

      # Returns whether this declaration was exported.
      #
      # @return [Boolean] true if declared with `export` keyword
      def exported?
        exported
      end
    end
  end
end
