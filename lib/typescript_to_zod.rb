# frozen_string_literal: true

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
    def convert(source, **options)
      parser = Parser.new
      declarations = parser.parse(source)
      generator = Generator.new(**options)
      generator.generate(declarations)
    end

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
