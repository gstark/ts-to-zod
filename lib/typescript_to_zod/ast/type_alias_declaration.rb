# frozen_string_literal: true

module TypeScriptToZod
  module AST
    TypeAliasDeclaration = Data.define(:name, :type, :exported) do
      def initialize(name:, type:, exported: false)
        super
      end

      def exported?
        exported
      end
    end
  end
end
