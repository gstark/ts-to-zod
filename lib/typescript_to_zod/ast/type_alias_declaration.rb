# frozen_string_literal: true

# Represents a TypeScript type alias declaration in the AST.
#
# Type aliases create named references to other types. They can represent
# primitives, unions, object types, or any other valid TypeScript type.
#
# @example TypeScript: type UserId = string;
#   TypeAliasDeclaration.new(
#     name: "UserId",
#     type: PrimitiveType.new(name: "string"),
#     exported: false
#   )
#
# @example TypeScript: export type Status = "active" | "inactive";
#   TypeAliasDeclaration.new(
#     name: "Status",
#     type: UnionType.new(types: [
#       LiteralType.new(value: "active", value_type: :string),
#       LiteralType.new(value: "inactive", value_type: :string)
#     ]),
#     exported: true
#   )
#
# @!attribute [r] name
#   @return [String] The type alias's identifier name
#
# @!attribute [r] type
#   @return [Object] The type that this alias refers to
#
# @!attribute [r] exported
#   @return [Boolean] Whether the type alias was declared with `export`

module TypeScriptToZod
  module AST
    TypeAliasDeclaration = Data.define(:name, :type, :exported) do
      def initialize(name:, type:, exported: false)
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
