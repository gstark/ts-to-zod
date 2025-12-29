# frozen_string_literal: true

# Generator for TypeScript enum declarations.
#
# Converts TypeScript enums to Zod schemas. String enums use z.enum(),
# while numeric or mixed enums use z.nativeEnum().

module TypeScriptToZod
  module Generators
    # Generates Zod schemas from TypeScript enums.
    #
    # The generator detects whether all enum members have string values
    # and chooses the appropriate Zod construct:
    # - String enums: z.enum(["value1", "value2"])
    # - Numeric/mixed enums: z.nativeEnum(EnumName)
    #
    # @example TypeScript string enum
    #   enum Status {
    #     Active = "active",
    #     Inactive = "inactive"
    #   }
    #
    # @example Generated output (string enum)
    #   const statusSchema = z.enum(["active", "inactive"]);
    #
    # @example TypeScript numeric enum
    #   enum Priority {
    #     Low = 1,
    #     High = 2
    #   }
    #
    # @example Generated output (numeric enum)
    #   const prioritySchema = z.nativeEnum(Priority);
    class EnumGenerator < Base
      # Generates a Zod schema from the enum.
      #
      # @return [String] The generated z.enum() or z.nativeEnum() code
      def generate
        schema_name = to_schema_name(@declaration.name)

        if string_enum?
          generate_string_enum(schema_name)
        else
          generate_native_enum(schema_name)
        end
      end

      private

      # Determines if all enum members have string values.
      #
      # @return [Boolean] true if all members have String values
      def string_enum?
        @declaration.members.all? { |member| member.value.is_a?(String) }
      end

      # Generates z.enum() for string enums.
      #
      # Uses the string values directly in the enum definition.
      #
      # @param schema_name [String] The generated schema variable name
      # @return [String] The z.enum() code
      def generate_string_enum(schema_name)
        values = @declaration.members.map { |member| "\"#{member.value || member.name}\"" }
        "#{export_prefix}const #{schema_name} = z.enum([#{values.join(", ")}]);"
      end

      # Generates z.nativeEnum() for numeric or mixed enums.
      #
      # References the original enum by name, requiring it to be available
      # at runtime.
      #
      # @param schema_name [String] The generated schema variable name
      # @return [String] The z.nativeEnum() code
      def generate_native_enum(schema_name)
        "#{export_prefix}const #{schema_name} = z.nativeEnum(#{@declaration.name});"
      end
    end
  end
end
