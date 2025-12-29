# frozen_string_literal: true

# Generator for TypeScript type alias declarations.
#
# Converts TypeScript type aliases into Zod schema assignments.
# The aliased type is converted using TypeGenerator.

module TypeScriptToZod
  module Generators
    # Generates Zod schemas from TypeScript type aliases.
    #
    # @example TypeScript input
    #   type UserId = string;
    #
    # @example Generated output
    #   const userIdSchema = z.string();
    #
    # @example TypeScript input (union)
    #   type Status = "active" | "inactive";
    #
    # @example Generated output (union)
    #   const statusSchema = z.union([z.literal("active"), z.literal("inactive")]);
    class TypeAliasGenerator < Base
      # Generates a Zod schema from the type alias.
      #
      # @return [String] The generated schema assignment code
      def generate
        schema_name = to_schema_name(@declaration.name)
        type_code = TypeGenerator.generate(@declaration.type, @type_registry, indent: 0)

        "#{export_prefix}const #{schema_name} = #{type_code};"
      end
    end
  end
end
