#!/usr/bin/env ruby
# frozen_string_literal: true

require "fileutils"
require "rbconfig"

# Determine library extension based on platform
lib_ext = case RbConfig::CONFIG["host_os"]
when /darwin/
  "dylib"
when /linux/
  "so"
when /mingw|mswin/
  "dll"
else
  "so"
end

lib_name = "libtree-sitter-typescript.#{lib_ext}"
ext_dir = File.expand_path(__dir__)
lib_dir = File.expand_path("../../lib/typescript_to_zod/parsers", __dir__)
lib_path = File.join(lib_dir, lib_name)

FileUtils.mkdir_p(lib_dir)

if File.exist?(lib_path)
  puts "Parser already exists: #{lib_path}"
else
  tmp_dir = File.join(ext_dir, "tree-sitter-typescript")

  # Clone repository
  puts "Cloning tree-sitter-typescript..."
  unless File.directory?(tmp_dir)
    system("git", "clone", "--depth", "1",
      "https://github.com/tree-sitter/tree-sitter-typescript.git",
      tmp_dir) || abort("Failed to clone tree-sitter-typescript")
  end

  # Build the parser
  puts "Building TypeScript parser..."
  src_dir = File.join(tmp_dir, "typescript", "src")

  cc = ENV["CC"] || "cc"
  cflags = "-shared -fPIC -I#{src_dir}"
  sources = "#{src_dir}/parser.c #{src_dir}/scanner.c"
  output = File.join(ext_dir, lib_name)

  cmd = "#{cc} #{cflags} #{sources} -o #{output}"
  system(cmd) || abort("Failed to build parser: #{cmd}")

  # Copy to lib directory
  FileUtils.cp(output, lib_path)
  puts "Installed parser: #{lib_path}"

  # Cleanup
  FileUtils.rm_rf(tmp_dir)
  FileUtils.rm_f(output)
end

# Create dummy Makefile (required by gem build process)
File.write("Makefile", <<~MAKEFILE)
  all:
  \t@echo "Parser already built"
  install:
  \t@echo "Parser already installed"
  clean:
  \t@echo "Nothing to clean"
MAKEFILE

puts "Done!"
