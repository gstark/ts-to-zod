# frozen_string_literal: true

module TypeScriptToZod
  class Result
    attr_reader :code, :declarations

    def initialize(code:, declarations: [])
      @code = code
      @declarations = declarations
    end

    def to_s
      @code
    end
  end
end
