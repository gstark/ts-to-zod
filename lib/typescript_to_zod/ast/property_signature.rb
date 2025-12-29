# frozen_string_literal: true

module TypeScriptToZod
  module AST
    class PropertySignature
      attr_reader :name, :type, :optional

      def initialize(name:, type:, optional: false)
        @name = name
        @type = type
        @optional = optional
      end

      def optional?
        @optional
      end
    end
  end
end
