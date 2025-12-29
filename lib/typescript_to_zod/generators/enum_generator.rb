# frozen_string_literal: true

module TypeScriptToZod
  module Generators
    class EnumGenerator < Base
      def generate
        schema_name = to_schema_name(@declaration.name)

        if string_enum?
          generate_string_enum(schema_name)
        else
          generate_native_enum(schema_name)
        end
      end

      private

      def string_enum?
        @declaration.members.all? { |member| member.value.is_a?(String) }
      end

      def generate_string_enum(schema_name)
        values = @declaration.members.map { |member| "\"#{member.value || member.name}\"" }
        "#{export_prefix}const #{schema_name} = z.enum([#{values.join(", ")}]);"
      end

      def generate_native_enum(schema_name)
        "#{export_prefix}const #{schema_name} = z.nativeEnum(#{@declaration.name});"
      end
    end
  end
end
