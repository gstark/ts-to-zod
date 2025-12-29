# frozen_string_literal: true

module TypeScriptToZod
  module AST
    module Types
      class LiteralType
        attr_reader :value, :value_type

        def initialize(value:, value_type:)
          @value = value
          @value_type = value_type
        end
      end
    end
  end
end
