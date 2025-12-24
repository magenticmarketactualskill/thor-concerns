module TreeMeta
  module Services
    # FileAnalyzer Service
    #
    # Responsibilities:
    # - Analyze project file structure
    # - Detect framework type
    # - Identify patterns and conventions
    # - Compare actual vs metadata structure
    class FileAnalyzer < Base
      FRAMEWORK_INDICATORS = {
        "rails" => {
          files: ["Gemfile", "config/routes.rb", "app/controllers", "app/models"],
          weight: 3
        },
        "sinatra" => {
          files: ["Gemfile", "config.ru"],
          patterns: [/require\s+['"]sinatra['"]/],
          weight: 2
        },
        "node" => {
          files: ["package.json", "node_modules"],
          weight: 2
        },
        "react" => {
          files: ["package.json", "src/App.js", "src/App.jsx", "src/App.tsx"],
          weight: 3
        },
        "python" => {
          files: ["requirements.txt", "setup.py", "pyproject.toml"],
          weight: 2
        },
        "django" => {
          files: ["manage.py", "settings.py"],
          patterns: [/django/],
          weight: 3
        }
      }.freeze

      def initialize(options = {})
        super
        @metadata_reader = MetadataReader.new(options)
      end

      # Analyze the project and return a summary
      def analyze(path = nil)
        path ||= project_root

        {
          path: path,
          has_metadata: @metadata_reader.exists?(path),
          detected_framework: detect_framework(path),
          structure: analyze_structure(path),
          file_count: count_files(path),
          directory_count: count_directories(path)
        }
      end

      # Detect the framework used in the project
      def detect_framework(path = nil)
        path ||= project_root

        # First check metadata
        if @metadata_reader.exists?(path)
          framework = @metadata_reader.framework(path)
          return framework if framework
        end

        # Auto-detect based on file structure
        auto_detect_framework(path)
      end

      # Analyze the directory structure
      def analyze_structure(path = nil)
        path ||= project_root
        structure = {}

        Dir.glob(File.join(path, "*")).each do |entry|
          name = File.basename(entry)
          next if name.start_with?(".")

          if File.directory?(entry)
            structure[name] = {
              type: :directory,
              children: count_children(entry)
            }
          else
            structure[name] = {
              type: :file,
              size: File.size(entry)
            }
          end
        end

        structure
      end

      # Compare actual structure with metadata
      def compare_with_metadata(path = nil)
        path ||= project_root
        return nil unless @metadata_reader.exists?(path)

        metadata_structure = @metadata_reader.structure(path)
        actual_structure = analyze_structure(path)

        {
          matches: [],
          missing: [],
          extra: [],
          mismatched: []
        }.tap do |result|
          compare_structures(metadata_structure, actual_structure, result)
        end
      end

      private

      def auto_detect_framework(path)
        scores = Hash.new(0)

        FRAMEWORK_INDICATORS.each do |framework, config|
          config[:files].each do |file|
            if File.exist?(File.join(path, file))
              scores[framework] += config[:weight]
            end
          end
        end

        return nil if scores.empty?

        scores.max_by { |_, v| v }&.first
      end

      def count_files(path)
        Dir.glob(File.join(path, "**", "*"), File::FNM_DOTMATCH)
           .count { |f| File.file?(f) }
      end

      def count_directories(path)
        Dir.glob(File.join(path, "**", "*"), File::FNM_DOTMATCH)
           .count { |f| File.directory?(f) }
      end

      def count_children(path)
        Dir.entries(path).count { |e| !e.start_with?(".") }
      end

      def compare_structures(expected, actual, result)
        expected.each do |key, config|
          location = config["location"] || key
          if actual.key?(location)
            result[:matches] << location
          else
            result[:missing] << location
          end
        end

        actual.each_key do |key|
          unless expected.key?(key) || expected.values.any? { |c| c["location"] == key }
            result[:extra] << key
          end
        end
      end
    end
  end
end
