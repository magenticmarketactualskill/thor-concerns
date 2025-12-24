module TreeMeta
  class CLI < Thor
    package_name "tree_meta"

    class_option :verbose, type: :boolean, default: false, desc: "Show verbose output"
    class_option :debug, type: :boolean, default: false, desc: "Show debug information"

    desc "version", "Show tree_meta version"
    def version
      puts "tree_meta #{TreeMeta::VERSION}"
    end

    desc "init", "Initialize file-set metadata for a project"
    option :framework, type: :string, desc: "Framework to use (rails, node, python, etc.)"
    option :force, type: :boolean, default: false, desc: "Overwrite existing metadata"
    option :dry_run, type: :boolean, default: false, desc: "Show what would be done without making changes"
    def init
      command = Commands::Init.new(options.to_h.transform_keys(&:to_sym))
      command.call
    end

    desc "status", "Show project health and metadata status"
    option :format, type: :string, default: "detailed", desc: "Output format (detailed, summary, json)"
    option :detailed, type: :boolean, default: false, desc: "Show detailed information"
    def status
      command = Commands::Status.new(options.to_h.transform_keys(&:to_sym))
      command.call
    end

    desc "analyze", "Analyze project structure and provide insights"
    option :format, type: :string, default: "detailed", desc: "Output format (detailed, summary, json)"
    def analyze
      analyzer = Services::FileAnalyzer.new(options.to_h.transform_keys(&:to_sym))
      analysis = analyzer.analyze

      case options[:format]
      when "json"
        require "json"
        puts JSON.pretty_generate(analysis)
      else
        puts ""
        puts "Project Analysis"
        puts "=" * 40
        puts "Path: #{analysis[:path]}"
        puts "Has metadata: #{analysis[:has_metadata]}"
        puts "Framework: #{analysis[:detected_framework] || 'Not detected'}"
        puts "Files: #{analysis[:file_count]}"
        puts "Directories: #{analysis[:directory_count]}"
        puts "=" * 40
      end
    end

    def self.exit_on_failure?
      true
    end
  end
end
