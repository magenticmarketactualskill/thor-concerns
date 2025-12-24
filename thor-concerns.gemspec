require_relative "lib/tree_meta/version"

Gem::Specification.new do |spec|
  spec.name          = "tree-meta"
  spec.version       = TreeMeta::VERSION
  spec.authors       = ["Eric Laquer"]
  spec.email         = ["eric@example.com"]

  spec.summary       = "Context-sensitive CLI for intelligent code generation"
  spec.description   = "A Ruby CLI that reads file-set metadata and provides intelligent code generation and project operations based on framework conventions."
  spec.homepage      = "https://github.com/magenticmarketactualskill/thor-concerns"
  spec.license       = "MIT"

  spec.required_ruby_version = ">= 3.0.0"

  # Runtime dependencies
  spec.add_dependency "thor", "~> 1.0"

  # Development dependencies
  spec.add_development_dependency "rspec", "~> 3.12"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    files = []
    files += Dir["lib/**/*"].select { |f| File.file?(f) }
    files += Dir["bin/*"].select { |f| File.file?(f) }
    files += ["README.md", "PLAN.md", "LICENSE"]
    files.select { |f| File.exist?(f) }
  end

  spec.bindir        = "bin"
  spec.executables   = ["tree_meta"]
  spec.require_paths = ["lib"]

  spec.metadata["source_code_uri"] = "https://github.com/magenticmarketactualskill/thor-concerns"
end
