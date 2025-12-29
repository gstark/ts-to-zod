# frozen_string_literal: true

module TypeScriptToZod
  module AST
    module Types
      class ReferenceType
        attr_reader :name

        def initialize(name:)
          @name = name
        end
      end
    end
  end
end
