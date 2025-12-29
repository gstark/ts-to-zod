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

      def self.generate(type_node, registry = {})
        new(registry).generate(type_node)
      end

      def initialize(registry = {})
        @registry = registry
      end

      def generate(type_node)
        return "z.unknown()" unless type_node

        case type_node
        when AST::Types::PrimitiveType
          PRIMITIVE_MAP[type_node.name] || "z.unknown()"
        when AST::Types::ArrayType
          "z.array(#{generate(type_node.element_type)})"
        when AST::Types::UnionType
          generate_union(type_node)
        when AST::Types::ObjectType
          generate_object(type_node)
        when AST::Types::LiteralType
          generate_literal(type_node)
        when AST::Types::ReferenceType
          to_schema_name(type_node.name)
        else
          "z.unknown()"
        end
      end

      private

      def generate_union(type_node)
        if type_node.nullable? || type_node.optional?
          generate_nullable_union(type_node)
        else
          types = type_node.types.map { |t| generate(t) }
          "z.union([#{types.join(", ")}])"
        end
      end

      def generate_nullable_union(type_node)
        non_null = type_node.non_null_types

        base = if non_null.length == 1
          generate(non_null.first)
        else
          "z.union([#{non_null.map { |t| generate(t) }.join(", ")}])"
        end

        base = "#{base}.nullable()" if type_node.nullable?
        base = "#{base}.optional()" if type_node.optional?
        base
      end

      def generate_object(type_node)
        if type_node.properties.empty?
          "z.object({})"
        else
          props = type_node.properties.map do |prop|
            code = generate(prop.type)
            code = "#{code}.optional()" if prop.optional?
            "#{prop.name}: #{code}"
          end
          "z.object({ #{props.join(", ")} })"
        end
      end

      def generate_literal(type_node)
        case type_node.value_type
        when :string
          "z.literal(\"#{type_node.value}\")"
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
