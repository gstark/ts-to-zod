# frozen_string_literal: true

# Result object returned by the conversion process.
#
# Contains both the generated Zod code and the parsed declarations,
# allowing inspection of what was converted.

module TypeScriptToZod
  # Immutable result from TypeScript to Zod conversion.
  #
  # @example
  #   result = TypeScriptToZod.convert("interface User { name: string; }")
  #   result.code         # => "const userSchema = z.object({...});"
  #   result.declarations # => [InterfaceDeclaration]
  #   puts result         # Uses to_s to print the code
  #
  # @!attribute [r] code
  #   @return [String] The generated Zod schema code
  #
  # @!attribute [r] declarations
  #   @return [Array] The parsed AST declarations
  Result = Data.define(:code, :declarations) do
    def initialize(code:, declarations: [])
      super
    end

    # Returns the generated code for string interpolation.
    #
    # @return [String] The generated Zod schema code
    def to_s
      code
    end
  end
end
