# frozen_string_literal: true

# Factory for parsing tree-sitter nodes into type AST nodes.
#
# TypeNode provides a class-level factory method that takes raw tree-sitter
# nodes and converts them into the appropriate type representation
# (PrimitiveType, ArrayType, UnionType, etc.).

module TypeScriptToZod
  module AST
    # Factory class for converting tree-sitter nodes to type AST nodes.
    #
    # This class is not instantiated directly. Use the {.from_node} class
    # method to parse type nodes from the tree-sitter AST.
    #
    # @example
    #   # Given a tree-sitter node for "string[]"
    #   type = TypeNode.from_node(node, source)
    #   type.class  # => Types::ArrayType
    class TypeNode
      class << self
        # Converts a tree-sitter node to the appropriate type AST node.
        #
        # This is the main entry point for type parsing. It handles unwrapping
        # type annotations and dispatching to the appropriate parser method.
        #
        # @param node [TreeStand::Node] The tree-sitter node to parse
        # @param source [String] Original source code
        # @return [Object, nil] The parsed type node, or nil if unparseable
        def from_node(node, source)
          return nil unless node

          type_node = unwrap_type_annotation(node)
          return nil unless type_node

          parse_type_node(type_node, source)
        end

        private

        # Unwraps a type_annotation node to get the actual type.
        #
        # Type annotations in TypeScript are `: Type`. This method extracts
        # the Type part, skipping the colon.
        #
        # @param node [TreeStand::Node] The node to unwrap
        # @return [TreeStand::Node, nil] The inner type node
        def unwrap_type_annotation(node)
          if node.type == :type_annotation
            node.each { |child| return child unless child.type == :":" }
            nil
          else
            node
          end
        end

        # Parses a type node into the appropriate AST type.
        #
        # Dispatches to specialized parsing methods based on the node type.
        #
        # @param node [TreeStand::Node] The type node to parse
        # @param source [String] Original source code
        # @return [Object, nil] The parsed type, or nil if unsupported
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

        # Parses a TypeScript array type (T[]).
        #
        # @param node [TreeStand::Node] The array_type node
        # @param source [String] Original source code
        # @return [Types::ArrayType] The parsed array type
        def parse_array_type(node, source)
          element_type = nil
          node.each do |child|
            next if child.type == :"[" || child.type == :"]"

            element_type = from_node(child, source)
            break if element_type
          end
          Types::ArrayType.new(element_type: element_type)
        end

        # Parses a TypeScript generic type (e.g., Array<T>, Map<K, V>).
        #
        # Special handling for Array<T> to convert it to ArrayType.
        # Other generic types become ReferenceType (type args are ignored).
        #
        # @param node [TreeStand::Node] The generic_type node
        # @param source [String] Original source code
        # @return [Types::ArrayType, Types::ReferenceType] The parsed type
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

        # Parses a TypeScript union type (A | B | C).
        #
        # @param node [TreeStand::Node] The union_type node
        # @param source [String] Original source code
        # @return [Types::UnionType] The parsed union type
        def parse_union_type(node, source)
          types = []
          node.each do |child|
            next if child.type == :|

            type = from_node(child, source)
            types << type if type
          end
          Types::UnionType.new(types: types)
        end

        # Parses a TypeScript inline object type ({ prop: Type }).
        #
        # @param node [TreeStand::Node] The object_type node
        # @param source [String] Original source code
        # @return [Types::ObjectType] The parsed object type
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

        # Parses a property signature within an object type.
        #
        # @param node [TreeStand::Node] The property_signature node
        # @param source [String] Original source code
        # @return [PropertySignature, nil] The parsed property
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

        # Parses a TypeScript literal type ("value", 42, true).
        #
        # Handles string, number, and boolean literals. Also handles
        # null and undefined which appear as literal types in some contexts.
        #
        # @param node [TreeStand::Node] The literal_type node
        # @param source [String] Original source code
        # @return [Types::LiteralType, Types::PrimitiveType, nil] The parsed type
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
