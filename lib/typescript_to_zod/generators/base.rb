# frozen_string_literal: true

# Base class for all Zod schema generators.
#
# Provides common functionality for generating Zod schema code from
# TypeScript AST declarations. Subclasses implement the specific
# generation logic for each declaration type.

module TypeScriptToZod
  module Generators
    # Abstract base class for declaration generators.
    #
    # Provides shared utilities for schema naming and export handling.
    # Each subclass generates Zod code for a specific TypeScript construct.
    #
    # @abstract Subclass and implement {#generate} to create a generator
    class Base
      # Creates a new generator for the given declaration.
      #
      # @param declaration [Object] The AST declaration to generate code for
      # @param type_registry [Hash] Registry of known types (currently unused)
      def initialize(declaration, type_registry = {})
        @declaration = declaration
        @type_registry = type_registry
      end

      # Generates Zod schema code for the declaration.
      #
      # @abstract
      # @return [String] The generated Zod schema code
      # @raise [NotImplementedError] if not overridden by subclass
      def generate
        raise NotImplementedError, "Subclasses must implement #generate"
      end

      protected

      # Converts a TypeScript type name to a Zod schema variable name.
      #
      # Follows the convention of camelCase with "Schema" suffix.
      #
      # @param name [String] The TypeScript type name (e.g., "UserProfile")
      # @return [String] The schema name (e.g., "userProfileSchema")
      #
      # @example
      #   to_schema_name("User")        # => "userSchema"
      #   to_schema_name("APIResponse") # => "aPIResponseSchema"
      def to_schema_name(name)
        name[0].downcase + name[1..] + "Schema"
      end

      # Returns the export prefix based on whether the declaration is exported.
      #
      # @return [String] "export " if exported, empty string otherwise
      def export_prefix
        @declaration.exported? ? "export " : ""
      end
    end
  end
end
