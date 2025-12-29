# frozen_string_literal: true

module TypeScriptToZod
  module AST
    class InterfaceDeclaration
      attr_reader :name, :properties, :exported

      def initialize(name:, properties:, exported: false)
        @name = name
        @properties = properties
        @exported = exported
      end

      def exported?
        @exported
      end
    end
  end
end
