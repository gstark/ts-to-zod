# frozen_string_literal: true

# Parser for TypeScript source code using tree-sitter.
#
# This module configures the tree-sitter parser environment and provides
# the Parser class that converts TypeScript source into AST nodes.

module TypeScriptToZod
  # Path to bundled tree-sitter parser libraries.
  PARSERS_DIR = File.expand_path("parsers", __dir__)

  # Configure parser path before loading tree_sitter.
  # Appends our parsers directory to the search path.
  unless ENV["TREE_SITTER_PARSERS"]&.include?(PARSERS_DIR)
    existing = ENV["TREE_SITTER_PARSERS"]
    ENV["TREE_SITTER_PARSERS"] = [PARSERS_DIR, existing].compact.join(":")
  end
end

require "tree_sitter"
require "tree_stand"

module TypeScriptToZod
  # Parses TypeScript source code into AST declaration nodes.
  #
  # Uses tree-sitter with the TypeScript grammar to parse source code,
  # then extracts interfaces, type aliases, and enums into Ruby AST nodes.
  #
  # @example
  #   parser = Parser.new
  #   declarations = parser.parse("interface User { name: string; }")
  #   declarations.first.class  # => AST::InterfaceDeclaration
  class Parser
    # Creates a new parser instance.
    #
    # Initializes the tree-sitter parser with the TypeScript grammar.
    #
    # @raise [ParserNotFoundError] if TypeScript parser is not installed
    def initialize
      @parser = TreeStand::Parser.new("typescript")
    end

    # Parses TypeScript source code into declaration nodes.
    #
    # @param source [String] TypeScript source code
    # @return [Array<AST::InterfaceDeclaration, AST::TypeAliasDeclaration, AST::EnumDeclaration>]
    #   List of parsed declarations
    def parse(source)
      tree = @parser.parse_string(source)
      extract_declarations(tree.root_node, source)
    end

    private

    # Extracts all top-level declarations from the AST root.
    #
    # Iterates through root children looking for interface, type alias,
    # enum declarations, and export statements.
    #
    # @param root [TreeStand::Node] The root node of the parsed tree
    # @param source [String] Original source code for text extraction
    # @return [Array] List of declaration AST nodes
    def extract_declarations(root, source)
      declarations = []

      root.each do |child|
        case child.type
        when :interface_declaration
          declarations << parse_interface(child, source, exported: false)
        when :type_alias_declaration
          declarations << parse_type_alias(child, source, exported: false)
        when :enum_declaration
          declarations << parse_enum(child, source, exported: false)
        when :export_statement
          declarations.concat(extract_exported(child, source))
        end
      end

      declarations.compact
    end

    # Extracts declarations from an export statement.
    #
    # Export statements wrap other declarations. This method unwraps them
    # and marks the contained declarations as exported.
    #
    # @param export_node [TreeStand::Node] The export statement node
    # @param source [String] Original source code
    # @return [Array] List of exported declaration AST nodes
    def extract_exported(export_node, source)
      declarations = []

      export_node.each do |child|
        case child.type
        when :interface_declaration
          declarations << parse_interface(child, source, exported: true)
        when :type_alias_declaration
          declarations << parse_type_alias(child, source, exported: true)
        when :enum_declaration
          declarations << parse_enum(child, source, exported: true)
        end
      end

      declarations
    end

    # Parses an interface declaration node.
    #
    # Extracts the interface name and its property signatures.
    #
    # @param node [TreeStand::Node] The interface_declaration node
    # @param source [String] Original source code
    # @param exported [Boolean] Whether this interface is exported
    # @return [AST::InterfaceDeclaration, nil] The parsed interface, or nil if invalid
    def parse_interface(node, source, exported:)
      name = nil
      properties = []

      node.each do |child|
        case child.type
        when :type_identifier
          name = child.text
        when :interface_body, :object_type
          properties = parse_interface_body(child, source)
        end
      end

      return nil unless name

      AST::InterfaceDeclaration.new(
        name: name,
        properties: properties,
        exported: exported
      )
    end

    # Parses the body of an interface to extract property signatures.
    #
    # @param body_node [TreeStand::Node] The interface_body node
    # @param source [String] Original source code
    # @return [Array<AST::PropertySignature>] List of property signatures
    def parse_interface_body(body_node, source)
      properties = []

      body_node.each do |child|
        if child.type == :property_signature
          prop = parse_property_signature(child, source)
          properties << prop if prop
        end
      end

      properties
    end

    # Parses a property signature within an interface.
    #
    # Extracts the property name, type annotation, and optionality.
    #
    # @param node [TreeStand::Node] The property_signature node
    # @param source [String] Original source code
    # @return [AST::PropertySignature, nil] The parsed property, or nil if invalid
    def parse_property_signature(node, source)
      name = nil
      type = nil
      optional = false

      node.each do |child|
        case child.type
        when :property_identifier
          name = child.text
        when :type_annotation
          type = AST::TypeNode.from_node(child, source)
        when :"?"
          optional = true
        end
      end

      return nil unless name

      AST::PropertySignature.new(name: name, type: type, optional: optional)
    end

    # Parses a type alias declaration node.
    #
    # Extracts the alias name and the type it refers to.
    #
    # @param node [TreeStand::Node] The type_alias_declaration node
    # @param source [String] Original source code
    # @param exported [Boolean] Whether this type alias is exported
    # @return [AST::TypeAliasDeclaration, nil] The parsed type alias, or nil if invalid
    def parse_type_alias(node, source, exported:)
      name = nil
      type = nil

      node.each do |child|
        case child.type
        when :type_identifier
          name = child.text
        when :type, :"=", :";"
          next
        else
          type ||= AST::TypeNode.from_node(child, source)
        end
      end

      return nil unless name

      AST::TypeAliasDeclaration.new(
        name: name,
        type: type,
        exported: exported
      )
    end

    # Parses an enum declaration node.
    #
    # Extracts the enum name and its members with their values.
    #
    # @param node [TreeStand::Node] The enum_declaration node
    # @param source [String] Original source code
    # @param exported [Boolean] Whether this enum is exported
    # @return [AST::EnumDeclaration, nil] The parsed enum, or nil if invalid
    def parse_enum(node, source, exported:)
      name = nil
      members = []

      node.each do |child|
        case child.type
        when :identifier
          name = child.text
        when :enum_body
          members = parse_enum_body(child, source)
        end
      end

      return nil unless name

      AST::EnumDeclaration.new(
        name: name,
        members: members,
        exported: exported
      )
    end

    # Parses the body of an enum to extract its members.
    #
    # @param body_node [TreeStand::Node] The enum_body node
    # @param source [String] Original source code
    # @return [Array<AST::EnumMember>] List of enum members
    def parse_enum_body(body_node, source)
      members = []

      body_node.each do |child|
        case child.type
        when :enum_assignment
          member = parse_enum_assignment(child, source)
          members << member if member
        when :property_identifier
          members << AST::EnumMember.new(name: child.text)
        end
      end

      members
    end

    # Parses an enum assignment (member with explicit value).
    #
    # @param node [TreeStand::Node] The enum_assignment node
    # @param source [String] Original source code
    # @return [AST::EnumMember, nil] The parsed enum member, or nil if invalid
    def parse_enum_assignment(node, source)
      name = nil
      value = nil

      node.each do |child|
        case child.type
        when :property_identifier
          name = child.text
        when :string
          value = child.text
          value = value[1...-1] if value.start_with?('"', "'")
        when :number
          value = child.text
        end
      end

      return nil unless name

      AST::EnumMember.new(name: name, value: value)
    end
  end
end
