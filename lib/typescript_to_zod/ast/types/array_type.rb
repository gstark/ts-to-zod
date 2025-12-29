# frozen_string_literal: true

# Represents a TypeScript array type in the AST.
#
# Array types in TypeScript can be expressed as `T[]` or `Array<T>`.
# Both forms are normalized to this single representation.
#
# @example TypeScript: string[]
#   ArrayType.new(element_type: PrimitiveType.new(name: "string"))
#
# @example TypeScript: Array<number>
#   ArrayType.new(element_type: PrimitiveType.new(name: "number"))
#
# @!attribute [r] element_type
#   @return [Object] The type of elements in the array

module TypeScriptToZod
  module AST
    module Types
      ArrayType = Data.define(:element_type)
    end
  end
end
