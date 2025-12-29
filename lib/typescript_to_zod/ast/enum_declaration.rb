# frozen_string_literal: true

# AST nodes for TypeScript enum declarations.
#
# Enums in TypeScript provide a way to define named constants. This file
# contains both the EnumMember (individual enum values) and EnumDeclaration
# (the complete enum) representations.

module TypeScriptToZod
  module AST
    # Represents a single member within a TypeScript enum.
    #
    # Enum members can have explicit values (string or numeric) or be
    # auto-assigned by TypeScript.
    #
    # @example TypeScript: Status.Active = "active"
    #   EnumMember.new(name: "Active", value: "active")
    #
    # @example TypeScript: Status.Pending (auto-assigned)
    #   EnumMember.new(name: "Pending")
    #
    # @!attribute [r] name
    #   @return [String] The member's identifier name
    #
    # @!attribute [r] value
    #   @return [String, nil] The explicit value if assigned, nil otherwise
    EnumMember = Data.define(:name, :value) do
      def initialize(name:, value: nil)
        super
      end
    end

    # Represents a TypeScript enum declaration in the AST.
    #
    # Enums are converted to either `z.enum()` for string enums or
    # `z.nativeEnum()` for numeric/mixed enums.
    #
    # @example TypeScript: enum Status { Active = "active", Inactive = "inactive" }
    #   EnumDeclaration.new(
    #     name: "Status",
    #     members: [
    #       EnumMember.new(name: "Active", value: "active"),
    #       EnumMember.new(name: "Inactive", value: "inactive")
    #     ],
    #     exported: true
    #   )
    #
    # @!attribute [r] name
    #   @return [String] The enum's identifier name
    #
    # @!attribute [r] members
    #   @return [Array<EnumMember>] The enum's member definitions
    #
    # @!attribute [r] exported
    #   @return [Boolean] Whether the enum was declared with `export`
    EnumDeclaration = Data.define(:name, :members, :exported) do
      def initialize(name:, members:, exported: false)
        super
      end

      # Returns whether this declaration was exported.
      #
      # @return [Boolean] true if declared with `export` keyword
      def exported?
        exported
      end
    end
  end
end
