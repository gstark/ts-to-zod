# frozen_string_literal: true

module TypeScriptToZod
  module Generators
    class TypeAliasGenerator < Base
      def generate
        schema_name = to_schema_name(@declaration.name)
        type_code = TypeGenerator.generate(@declaration.type, @type_registry, indent: 0)

        "#{export_prefix}const #{schema_name} = #{type_code};"
      end
    end
  end
end
