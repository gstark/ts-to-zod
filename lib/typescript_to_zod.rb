# frozen_string_literal: true

# TypeScriptToZod converts TypeScript type definitions into Zod validation schemas.
#
# This gem parses TypeScript interfaces, type aliases, and enums using tree-sitter,
# then generates equivalent Zod schema code that can be used for runtime validation
# in JavaScript/TypeScript applications.
#
# @example Basic usage
#   source = "interface User { name: string; age: number; }"
#   result = TypeScriptToZod.convert(source)
#   puts result.code
#   # => const userSchema = z.object({ name: z.string(), age: z.number() });
#
# @example Converting a file
#   TypeScriptToZod.convert_file("types.ts", output_path: "schemas.ts")
#
# @see https://github.com/colinhacks/zod Zod validation library
# @see https://tree-sitter.github.io/tree-sitter/ Tree-sitter parsing library

require_relative "typescript_to_zod/version"
require_relative "typescript_to_zod/errors"
require_relative "typescript_to_zod/result"

require_relative "typescript_to_zod/ast/types/array_type"
require_relative "typescript_to_zod/ast/types/literal_type"
require_relative "typescript_to_zod/ast/types/object_type"
require_relative "typescript_to_zod/ast/types/primitive_type"
require_relative "typescript_to_zod/ast/types/reference_type"
require_relative "typescript_to_zod/ast/types/union_type"

require_relative "typescript_to_zod/ast/enum_declaration"
require_relative "typescript_to_zod/ast/interface_declaration"
require_relative "typescript_to_zod/ast/property_signature"
require_relative "typescript_to_zod/ast/type_alias_declaration"
require_relative "typescript_to_zod/ast/type_node"

require_relative "typescript_to_zod/generators/base"
require_relative "typescript_to_zod/generators/enum_generator"
require_relative "typescript_to_zod/generators/interface_generator"
require_relative "typescript_to_zod/generators/type_alias_generator"
require_relative "typescript_to_zod/generators/type_generator"

require_relative "typescript_to_zod/generator"
require_relative "typescript_to_zod/parser"

module TypeScriptToZod
  class << self
    # Converts TypeScript source code to Zod schema code.
    #
    # Parses the provided TypeScript source string, extracts type declarations
    # (interfaces, type aliases, enums), and generates corresponding Zod schemas.
    # Declarations are automatically sorted in dependency order.
    #
    # @param source [String] TypeScript source code containing type definitions
    # @param options [Hash] Generation options passed to {Generator#initialize}
    # @option options [Boolean] :include_imports (true) Include zod import statement
    # @option options [Boolean] :export_schemas (true) Export generated schemas
    # @return [Result] The generated Zod code and parsed declarations
    #
    # @example
    #   result = TypeScriptToZod.convert("type Status = 'active' | 'inactive';")
    #   result.code  # => "const statusSchema = z.union([z.literal('active'), z.literal('inactive')]);"
    def convert(source, **options)
      parser = Parser.new
      declarations = parser.parse(source)
      generator = Generator.new(**options)
      generator.generate(declarations)
    end

    # Converts a TypeScript file to Zod schema code.
    #
    # Reads the input file, converts its contents, and optionally writes the
    # result to an output file.
    #
    # @param input_path [String] Path to the TypeScript file to convert
    # @param output_path [String, nil] Path to write the generated code (optional)
    # @param options [Hash] Generation options passed to {#convert}
    # @return [Result] The generated Zod code and parsed declarations
    #
    # @example Write to file
    #   TypeScriptToZod.convert_file("src/types.ts", output_path: "src/schemas.ts")
    #
    # @example Just get the result
    #   result = TypeScriptToZod.convert_file("types.ts")
    #   puts result.code
    def convert_file(input_path, output_path: nil, **options)
      source = File.read(input_path)
      result = convert(source, **options)

      if output_path
        File.write(output_path, result.code)
      end

      result
    end
  end
end
