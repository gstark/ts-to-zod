# frozen_string_literal: true

module TypeScriptToZod
  PARSERS_DIR = File.expand_path("parsers", __dir__)

  # Configure parser path before loading tree_sitter
  unless ENV["TREE_SITTER_PARSERS"]&.include?(PARSERS_DIR)
    existing = ENV["TREE_SITTER_PARSERS"]
    ENV["TREE_SITTER_PARSERS"] = [PARSERS_DIR, existing].compact.join(":")
  end
end

require "tree_sitter"
require "tree_stand"

module TypeScriptToZod
  class Parser
    def initialize
      @parser = TreeStand::Parser.new("typescript")
    end

    def parse(source)
      tree = @parser.parse_string(source)
      extract_declarations(tree.root_node, source)
    end

    private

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
