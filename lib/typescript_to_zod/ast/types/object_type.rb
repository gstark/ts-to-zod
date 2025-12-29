# frozen_string_literal: true

module TypeScriptToZod
  module AST
    module Types
      class ObjectType
        attr_reader :properties

        def initialize(properties:)
          @properties = properties
        end
      end
    end
  end
end
