# frozen_string_literal: true

module TypeScriptToZod
  module AST
    module Types
      class ArrayType
        attr_reader :element_type

        def initialize(element_type:)
          @element_type = element_type
        end
      end
    end
  end
end
