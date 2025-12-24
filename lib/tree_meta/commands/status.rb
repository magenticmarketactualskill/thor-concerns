module TreeMeta
  module Commands
    # Status command - Show project health and metadata status
    #
    # Usage:
    #   tree_meta status
    #   tree_meta status --detailed
    #   tree_meta status --format json
    class Status < Base
      def call(path = nil)
        path ||= Dir.pwd

        analysis = file_analyzer.analyze(path)

        case options[:format]
        when "json"
          output_json(analysis)
        when "summary"
          output_summary(analysis)
        else
          output_detailed(analysis)
        end

        analysis[:has_metadata]
      end

      private

      def output_json(analysis)
        require "json"
        puts JSON.pretty_generate(analysis)
      end

      def output_summary(analysis)
        status = analysis[:has_metadata] ? "configured" : "not configured"
        framework = analysis[:detected_framework] || "unknown"
        say("Project: #{status}, Framework: #{framework}")
      end

      def output_detailed(analysis)
        say("")
        say("=" * 50)
        say("  TreeMeta Project Status")
        say("=" * 50)
        say("")

        # Metadata status
        if analysis[:has_metadata]
          say_status(:metadata, "Project configured", :green)
          display_metadata_info
        else
          say_status(:metadata, "No .file-set.yml found", :yellow)
          say("         Run 'tree_meta init' to initialize")
        end

        say("")

        # Framework
        if analysis[:detected_framework]
          say_status(:framework, analysis[:detected_framework], :cyan)
        else
          say_status(:framework, "Not detected", :yellow)
        end

        say("")

        # File statistics
        say_status(:files, analysis[:file_count].to_s, :blue)
        say_status(:directories, analysis[:directory_count].to_s, :blue)

        say("")

        # Structure summary
        if options[:detailed]
          display_structure(analysis[:structure])
        end

        # Comparison with metadata
        if analysis[:has_metadata] && options[:detailed]
          display_comparison
        end

        say("=" * 50)
        say("")
      end

      def display_metadata_info
        begin
          metadata = metadata_reader.read
          if metadata["project"]
            project = metadata["project"]
            say("         Name: #{project['name']}") if project["name"]
            say("         Version: #{project['version']}") if project["version"]
          end
        rescue MetadataError => e
          warning("Could not read metadata: #{e.message}")
        end
      end

      def display_structure(structure)
        say("Structure:")
        structure.each do |name, info|
          type_icon = info[:type] == :directory ? "/" : ""
          details = info[:type] == :directory ? "(#{info[:children]} items)" : "(#{format_size(info[:size])})"
          say("  #{name}#{type_icon} #{details}")
        end
        say("")
      end

      def display_comparison
        comparison = file_analyzer.compare_with_metadata
        return unless comparison

        if comparison[:missing].any?
          say_status(:missing, comparison[:missing].join(", "), :red)
        end

        if comparison[:extra].any? && verbose?
          say_status(:extra, comparison[:extra].join(", "), :yellow)
        end
      end

      def format_size(bytes)
        units = ["B", "KB", "MB", "GB"]
        unit = 0
        size = bytes.to_f

        while size >= 1024 && unit < units.length - 1
          size /= 1024
          unit += 1
        end

        "#{size.round(1)} #{units[unit]}"
      end
    end
  end
end
