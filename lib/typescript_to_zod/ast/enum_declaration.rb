# frozen_string_literal: true

module TypeScriptToZod
  module AST
    class EnumDeclaration
      attr_reader :name, :members, :exported

      def initialize(name:, members:, exported: false)
        @name = name
        @members = members
        @exported = exported
      end

      def exported?
        @exported
      end
    end

    class EnumMember
      attr_reader :name, :value

      def initialize(name:, value: nil)
        @name = name
        @value = value
      end
    end
  end
end
