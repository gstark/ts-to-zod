# frozen_string_literal: true

# Custom error classes for TypeScript to Zod conversion.
#
# Provides specific error types for different failure scenarios
# during parsing and code generation.

module TypeScriptToZod
  # Base error class for all TypeScriptToZod errors.
  #
  # All custom errors in this gem inherit from this class, making it
  # easy to rescue all TypeScriptToZod-related errors at once.
  #
  # @example Catching all errors
  #   begin
  #     TypeScriptToZod.convert(source)
  #   rescue TypeScriptToZod::Error => e
  #     puts "Conversion failed: #{e.message}"
  #   end
  class Error < StandardError; end

  # Raised when the parser encounters invalid or malformed TypeScript.
  #
  # Includes optional line and column information to help locate the error.
  #
  # @!attribute [r] line
  #   @return [Integer, nil] The line number where the error occurred
  #
  # @!attribute [r] column
  #   @return [Integer, nil] The column number where the error occurred
  class ParseError < Error
    attr_reader :line, :column

    # Creates a new parse error.
    #
    # @param message [String] Description of the parse error
    # @param line [Integer, nil] Line number (1-based)
    # @param column [Integer, nil] Column number (1-based)
    def initialize(message, line: nil, column: nil)
      @line = line
      @column = column
      super("Parse error#{location}: #{message}")
    end

    private

    # Formats the location string for the error message.
    #
    # @return [String] Formatted location or empty string if unknown
    def location
      return "" unless line

      " at line #{line}#{", column #{column}" if column}"
    end
  end

  # Raised when encountering an unsupported TypeScript construct.
  #
  # Some TypeScript features may not have direct Zod equivalents or
  # are not yet implemented in this gem.
  #
  # @!attribute [r] type_name
  #   @return [String] The name of the unsupported construct
  class UnsupportedTypeError < Error
    attr_reader :type_name

    # Creates a new unsupported type error.
    #
    # @param type_name [String] The name of the unsupported construct
    def initialize(type_name)
      @type_name = type_name
      super("Unsupported TypeScript construct: #{type_name}")
    end
  end

  # Raised when the tree-sitter TypeScript parser cannot be found.
  #
  # This typically means the native parser library is not installed
  # or not in the expected location.
  class ParserNotFoundError < Error
    # Creates a new parser not found error with installation instructions.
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
