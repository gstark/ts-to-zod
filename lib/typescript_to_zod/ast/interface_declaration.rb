# frozen_string_literal: true

module TypeScriptToZod
  module AST
    InterfaceDeclaration = Data.define(:name, :properties, :exported) do
      def initialize(name:, properties:, exported: false)
        super
      end

      def exported?
        exported
      end
    end
  end
end
