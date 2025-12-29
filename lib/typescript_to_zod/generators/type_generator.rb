# frozen_string_literal: true

module TypeScriptToZod
  module Generators
    class TypeGenerator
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

      def self.generate(type_node, registry = {}, indent: 0)
        new(registry).generate(type_node, indent: indent)
      end

      def initialize(registry = {})
        @registry = registry
      end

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

      def indent_str(level)
        "  " * level
      end

      def generate_array(type_node, indent)
        element = type_node.element_type
        if element.is_a?(AST::Types::ObjectType) && !element.properties.empty?
          inner = generate_object(element, indent + 1)
          "z.array(\n#{indent_str(indent + 1)}#{inner}\n#{indent_str(indent)})"
        else
          "z.array(#{generate(element, indent: indent)})"
        end
      end

      def generate_union(type_node, indent)
        if type_node.nullable? || type_node.optional?
          generate_nullable_union(type_node, indent)
        else
          flattened = flatten_union_types(type_node.types)
          types = flattened.map { |type| generate(type, indent: indent + 1) }
          format_union(types, indent)
        end
      end

      def format_union(types, indent)
        if types.length > 3
          inner = types.map { |type| "#{indent_str(indent + 1)}#{type}" }.join(",\n")
          "z.union([\n#{inner}\n#{indent_str(indent)}])"
        else
          "z.union([#{types.join(", ")}])"
        end
      end

      def flatten_union_types(types)
        types.flat_map do |type|
          if type.is_a?(AST::Types::UnionType) && !type.nullable? && !type.optional?
            flatten_union_types(type.types)
          else
            [type]
          end
        end
      end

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

      def to_schema_name(name)
        name[0].downcase + name[1..] + "Schema"
      end
    end
  end
end
