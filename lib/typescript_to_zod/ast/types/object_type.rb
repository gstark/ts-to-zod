# frozen_string_literal: true

# Represents a TypeScript inline object type in the AST.
#
# Object types define a shape with named properties. This is used for
# anonymous object types that appear inline rather than as named interfaces.
#
# @example TypeScript: { name: string; age: number }
#   ObjectType.new(properties: [
#     PropertySignature.new(name: "name", type: PrimitiveType.new(name: "string")),
#     PropertySignature.new(name: "age", type: PrimitiveType.new(name: "number"))
#   ])
#
# @!attribute [r] properties
#   @return [Array<PropertySignature>] The properties defined in this object type

module TypeScriptToZod
  module AST
    module Types
      ObjectType = Data.define(:properties)
    end
  end
end
