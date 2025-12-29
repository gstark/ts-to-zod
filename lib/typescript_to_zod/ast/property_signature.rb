# frozen_string_literal: true

module TypeScriptToZod
  module AST
    PropertySignature = Data.define(:name, :type, :optional) do
      def initialize(name:, type:, optional: false)
        super
      end

      def optional?
        optional
      end
    end
  end
end
