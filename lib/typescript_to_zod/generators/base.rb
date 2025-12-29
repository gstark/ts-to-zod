# frozen_string_literal: true

module TypeScriptToZod
  module Generators
    class Base
      def initialize(declaration, type_registry = {})
        @declaration = declaration
        @type_registry = type_registry
      end

      def generate
        raise NotImplementedError, "Subclasses must implement #generate"
      end

      protected

      def to_schema_name(name)
        name[0].downcase + name[1..] + "Schema"
      end

      def export_prefix
        @declaration.exported? ? "export " : ""
      end
    end
  end
end
