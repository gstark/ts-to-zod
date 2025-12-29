# frozen_string_literal: true

# Generator for individual type expressions.
#
# Converts TypeScript type nodes into their Zod equivalents. This is the
# core type conversion logic used by all declaration generators.

module TypeScriptToZod
  module Generators
    # Generates Zod type expressions from AST type nodes.
    #
    # Handles all supported type kinds: primitives, arrays, unions, objects,
    # literals, and references to other schemas.
    #
    # @example Primitive type
    #   TypeGenerator.generate(PrimitiveType.new(name: "string"))
    #   # => "z.string()"
    #
    # @example Array type
    #   TypeGenerator.generate(ArrayType.new(element_type: PrimitiveType.new(name: "number")))
    #   # => "z.array(z.number())"
    class TypeGenerator
      # Maps TypeScript primitive type names to their Zod equivalents.
      PRIMITIVE_MAP = {
        "string" => "z.string()",
        "number" => "z.number()",
        "boolean" => "z.boolean()",
        "null" => "z.null()",
        "undefined" => "z.undefined()",
        "any" => "z.any()",
        "unknown" => "z.unknown()",
        "void" => "z.void()",
        "never" => "z.never()",
        "bigint" => "z.bigint()"
      }.freeze

      # Class-level convenience method for generating type code.
      #
      # @param type_node [Object] The AST type node to convert
      # @param registry [Hash] Type registry (currently unused)
      # @param indent [Integer] Current indentation level for formatting
      # @return [String] The generated Zod type expression
      def self.generate(type_node, registry = {}, indent: 0)
        new(registry).generate(type_node, indent: indent)
      end

      # Creates a new type generator.
      #
      # @param registry [Hash] Type registry (currently unused)
      def initialize(registry = {})
        @registry = registry
      end

      # Generates Zod code for a type node.
      #
      # Dispatches to the appropriate generation method based on type kind.
      # Returns z.unknown() for nil or unrecognized types.
      #
      # @param type_node [Object] The AST type node to convert
      # @param indent [Integer] Current indentation level
      # @return [String] The generated Zod type expression
      def generate(type_node, indent: 0)
        return "z.unknown()" unless type_node

        case type_node
        when AST::Types::PrimitiveType
          PRIMITIVE_MAP[type_node.name] || "z.unknown()"
        when AST::Types::ArrayType
          generate_array(type_node, indent)
        when AST::Types::UnionType
          generate_union(type_node, indent)
        when AST::Types::ObjectType
          generate_object(type_node, indent)
        when AST::Types::LiteralType
          generate_literal(type_node)
        when AST::Types::ReferenceType
          to_schema_name(type_node.name)
        else
          "z.unknown()"
        end
      end

      private

      # Generates indentation string for the given level.
      #
      # @param level [Integer] Indentation level (2 spaces per level)
      # @return [String] The indentation string
      def indent_str(level)
        "  " * level
      end

      # Generates Zod array type code.
      #
      # For simple element types, generates inline: z.array(element)
      # For object element types, generates multi-line for readability.
      #
      # @param type_node [AST::Types::ArrayType] The array type
      # @param indent [Integer] Current indentation level
      # @return [String] The z.array() code
      def generate_array(type_node, indent)
        element = type_node.element_type
        if element.is_a?(AST::Types::ObjectType) && !element.properties.empty?
          inner = generate_object(element, indent + 1)
          "z.array(\n#{indent_str(indent + 1)}#{inner}\n#{indent_str(indent)})"
        else
          "z.array(#{generate(element, indent: indent)})"
        end
      end

      # Generates Zod union type code.
      #
      # Detects nullable/optional patterns and uses appropriate modifiers.
      # Otherwise generates z.union([...]) with all constituent types.
      #
      # @param type_node [AST::Types::UnionType] The union type
      # @param indent [Integer] Current indentation level
      # @return [String] The z.union() code or type with modifiers
      def generate_union(type_node, indent)
        if type_node.nullable? || type_node.optional?
          generate_nullable_union(type_node, indent)
        else
          flattened = flatten_union_types(type_node.types)
          types = flattened.map { |type| generate(type, indent: indent + 1) }
          format_union(types, indent)
        end
      end

      # Formats a union based on the number of types.
      #
      # Unions with more than 3 types are formatted across multiple lines
      # for improved readability.
      #
      # @param types [Array<String>] The generated type strings
      # @param indent [Integer] Current indentation level
      # @return [String] The formatted z.union() code
      def format_union(types, indent)
        if types.length > 3
          inner = types.map { |type| "#{indent_str(indent + 1)}#{type}" }.join(",\n")
          "z.union([\n#{inner}\n#{indent_str(indent)}])"
        else
          "z.union([#{types.join(", ")}])"
        end
      end

      # Flattens nested union types for cleaner output.
      #
      # Recursively unwraps non-nullable union types to produce a flat
      # list of constituent types.
      #
      # @param types [Array] The union's constituent types
      # @return [Array] Flattened list of types
      def flatten_union_types(types)
        types.flat_map do |type|
          if type.is_a?(AST::Types::UnionType) && !type.nullable? && !type.optional?
            flatten_union_types(type.types)
          else
            [type]
          end
        end
      end

      # Generates code for nullable/optional unions.
      #
      # Extracts the non-null types, generates their union (or single type),
      # then appends .optional() and/or .nullable() as needed.
      #
      # @param type_node [AST::Types::UnionType] The nullable/optional union
      # @param indent [Integer] Current indentation level
      # @return [String] The type code with modifiers
      def generate_nullable_union(type_node, indent)
        non_null = type_node.non_null_types
        flattened = flatten_union_types(non_null)

        base = if flattened.length == 1
          generate(flattened.first, indent: indent)
        else
          types = flattened.map { |type| generate(type, indent: indent + 1) }
          format_union(types, indent)
        end

        base = "#{base}.optional()" if type_node.optional?
        base = "#{base}.nullable()" if type_node.nullable?
        base
      end

      # Generates Zod object type code.
      #
      # Creates a z.object({...}) with all properties properly formatted.
      # Empty objects produce z.object({}).
      #
      # @param type_node [AST::Types::ObjectType] The object type
      # @param indent [Integer] Current indentation level
      # @return [String] The z.object() code
      def generate_object(type_node, indent)
        if type_node.properties.empty?
          "z.object({})"
        else
          props = type_node.properties.map do |prop|
            code = generate(prop.type, indent: indent + 1)
            code = "#{code}.optional()" if prop.optional?
            "#{indent_str(indent + 1)}#{prop.name}: #{code}"
          end
          "z.object({\n#{props.join(",\n")}\n#{indent_str(indent)}})"
        end
      end

      # Generates Zod literal type code.
      #
      # @param type_node [AST::Types::LiteralType] The literal type
      # @return [String] The z.literal() code
      def generate_literal(type_node)
        case type_node.value_type
        when :string
          "z.literal('#{type_node.value}')"
        when :number, :boolean
          "z.literal(#{type_node.value})"
        else
          "z.unknown()"
        end
      end

      # Converts a TypeScript type name to a schema reference.
      #
      # @param name [String] The type name
      # @return [String] The schema variable name
      def to_schema_name(name)
        name[0].downcase + name[1..] + "Schema"
      end
    end
  end
end
