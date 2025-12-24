# TreeMeta - Context-sensitive CLI for intelligent code generation
#
# This is the main entry point that loads all components

require "thor"
require "yaml"
require "json"
require "fileutils"

# Core
require_relative "tree_meta/version"
require_relative "tree_meta/errors"

# Services
require_relative "tree_meta/services/base"
require_relative "tree_meta/services/metadata_reader"
require_relative "tree_meta/services/file_analyzer"

# Commands
require_relative "tree_meta/commands/base"
require_relative "tree_meta/commands/init"
require_relative "tree_meta/commands/status"

# CLI
require_relative "tree_meta/cli"

module TreeMeta
end
