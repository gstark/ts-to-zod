# frozen_string_literal: true

module TypeScriptToZod
  module AST
    EnumMember = Data.define(:name, :value) do
      def initialize(name:, value: nil)
        super
      end
    end

    EnumDeclaration = Data.define(:name, :members, :exported) do
      def initialize(name:, members:, exported: false)
        super
      end

      def exported?
        exported
      end
    end
  end
end
