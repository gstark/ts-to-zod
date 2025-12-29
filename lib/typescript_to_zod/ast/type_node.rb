# frozen_string_literal: true

module TypeScriptToZod
  module AST
    class TypeNode
      class << self
        def from_node(node, source)
          return nil unless node

          type_node = unwrap_type_annotation(node)
          return nil unless type_node

          parse_type_node(type_node, source)
        end

        private

        def unwrap_type_annotation(node)
          if node.type == :type_annotation
            node.each { |child| return child unless child.type == :":" }
            nil
          else
            node
          end
        end

        def parse_type_node(node, source)
          case node.type
          when :predefined_type
            Types::PrimitiveType.new(name: node.text)
          when :type_identifier
            Types::ReferenceType.new(name: node.text)
          when :array_type
            parse_array_type(node, source)
          when :generic_type
            parse_generic_type(node, source)
          when :union_type
            parse_union_type(node, source)
          when :object_type
            parse_object_type(node, source)
          when :literal_type
            parse_literal_type(node, source)
          when :parenthesized_type
            node.each { |child| return from_node(child, source) unless child.type == :"(" || child.type == :")" }
            nil
          end
        end

        def parse_array_type(node, source)
          element_type = nil
          node.each do |child|
            next if child.type == :"[" || child.type == :"]"

            element_type = from_node(child, source)
            break if element_type
          end
          Types::ArrayType.new(element_type: element_type)
        end

        def parse_generic_type(node, source)
          name_node = nil
          type_args_node = nil

          node.each do |child|
            case child.type
            when :type_identifier
              name_node = child
            when :type_arguments
              type_args_node = child
            end
          end

          return nil unless name_node

          name = name_node.text

          if name == "Array" && type_args_node
            type_args_node.each do |arg|
              next if arg.type == :< || arg.type == :> || arg.type == :","

              return Types::ArrayType.new(element_type: from_node(arg, source))
            end
          end

          Types::ReferenceType.new(name: name)
        end

        def parse_union_type(node, source)
          types = []
          node.each do |child|
            next if child.type == :|

            type = from_node(child, source)
            types << type if type
          end
          Types::UnionType.new(types: types)
        end

        def parse_object_type(node, source)
          properties = []
          node.each do |child|
            if child.type == :property_signature
              prop = parse_property_signature(child, source)
              properties << prop if prop
            end
          end
          Types::ObjectType.new(properties: properties)
        end

        def parse_property_signature(node, source)
          name = nil
          type = nil
          optional = false

          node.each do |child|
            case child.type
            when :property_identifier
              name = child.text
            when :type_annotation
              type = from_node(child, source)
            when :"?"
              optional = true
            end
          end

          return nil unless name

          PropertySignature.new(name: name, type: type, optional: optional)
        end

        def parse_literal_type(node, source)
          node.each do |child|
            case child.type
            when :string
              value = child.text
              value = value[1...-1] if value.start_with?('"', "'")
              return Types::LiteralType.new(value: value, value_type: :string)
            when :number
              return Types::LiteralType.new(value: child.text, value_type: :number)
            when :null
              return Types::PrimitiveType.new(name: "null")
            when :undefined
              return Types::PrimitiveType.new(name: "undefined")
            else
              type_str = child.type.to_s
              if type_str == "true" || type_str == "false"
                return Types::LiteralType.new(value: child.text, value_type: :boolean)
              end
            end
          end
          nil
        end
      end
    end
  end
end
