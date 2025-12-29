# frozen_string_literal: true

module TypeScriptToZod
  class Error < StandardError; end

  class ParseError < Error
    attr_reader :line, :column

    def initialize(message, line: nil, column: nil)
      @line = line
      @column = column
      super("Parse error#{location}: #{message}")
    end

    private

    def location
      return "" unless line

      " at line #{line}#{", column #{column}" if column}"
    end
  end

  class UnsupportedTypeError < Error
    attr_reader :type_name

    def initialize(type_name)
      @type_name = type_name
      super("Unsupported TypeScript construct: #{type_name}")
    end
  end

  class ParserNotFoundError < Error
    def initialize
      super(<<~MSG.strip)
        TypeScript tree-sitter parser not found.

        Please install the parser by building from:
          https://github.com/tree-sitter/tree-sitter-typescript

        Place libtree-sitter-typescript.{so,dylib} in a location accessible to ruby_tree_sitter.
      MSG
    end
  end
end
