# frozen_string_literal: true

module TypeScriptToZod
  module AST
    class TypeAliasDeclaration
      attr_reader :name, :type, :exported

      def initialize(name:, type:, exported: false)
        @name = name
        @type = type
        @exported = exported
      end

      def exported?
        @exported
      end
    end
  end
end
