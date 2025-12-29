# frozen_string_literal: true

module TypeScriptToZod
  module Generators
    class InterfaceGenerator < Base
      def generate
        schema_name = to_schema_name(@declaration.name)
        properties = generate_properties

        if properties.empty?
          "#{export_prefix}const #{schema_name} = z.object({});"
        else
          "#{export_prefix}const #{schema_name} = z.object({\n#{properties}\n});"
        end
      end

      private

      def generate_properties
        @declaration.properties.map do |prop|
          type_code = TypeGenerator.generate(prop.type, @type_registry, indent: 1)
          type_code = "#{type_code}.optional()" if prop.optional?
          "  #{prop.name}: #{type_code}"
        end.join(",\n")
      end
    end
  end
end
