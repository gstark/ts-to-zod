# frozen_string_literal: true

module TypeScriptToZod
  Result = Data.define(:code, :declarations) do
    def initialize(code:, declarations: [])
      super
    end

    def to_s
      code
    end
  end
end
