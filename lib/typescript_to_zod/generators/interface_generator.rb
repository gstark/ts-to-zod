# frozen_string_literal: true

# Generator for TypeScript interface declarations.
#
# Converts TypeScript interfaces into Zod object schemas with
# the appropriate property types and optional modifiers.

module TypeScriptToZod
  module Generators
    # Generates Zod object schemas from TypeScript interfaces.
    #
    # @example TypeScript input
    #   interface User {
    #     name: string;
    #     age?: number;
    #   }
    #
    # @example Generated output
    #   const userSchema = z.object({
    #     name: z.string(),
    #     age: z.number().optional()
    #   });
    class InterfaceGenerator < Base
      # Generates a Zod object schema from the interface.
      #
      # @return [String] The generated z.object() schema code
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

      # Generates the property definitions for the object schema.
      #
      # Each property is converted to its Zod equivalent with proper
      # indentation. Optional properties get the .optional() modifier.
      #
      # @return [String] Comma-separated property definitions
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
