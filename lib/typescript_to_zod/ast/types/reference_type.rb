# frozen_string_literal: true

# Represents a TypeScript type reference in the AST.
#
# Reference types point to named types defined elsewhere, such as interfaces,
# type aliases, or enums. During code generation, these are converted to
# references to the corresponding Zod schemas.
#
# @example TypeScript: User
#   ReferenceType.new(name: "User")
#   # Generates: userSchema
#
# @example TypeScript: Response<T> (generic types become simple references)
#   ReferenceType.new(name: "Response")
#
# @!attribute [r] name
#   @return [String] The name of the referenced type

module TypeScriptToZod
  module AST
    module Types
      ReferenceType = Data.define(:name)
    end
  end
end
