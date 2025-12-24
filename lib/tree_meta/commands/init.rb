module TreeMeta
  module Commands
    # Init command - Initialize file-set metadata for a project
    #
    # Usage:
    #   tree_meta init
    #   tree_meta init --framework rails
    #   tree_meta init --template minimal
    class Init < Base
      DEFAULT_TEMPLATE = {
        "project" => {
          "name" => nil,
          "framework" => nil,
          "version" => "1.0"
        },
        "structure" => {}
      }.freeze

      def call(path = nil)
        path ||= Dir.pwd

        if metadata_reader.exists?(path)
          error("Metadata file already exists: #{metadata_reader.metadata_path(path)}")
          return false unless options[:force]
          say_status(:overwrite, "Forcing overwrite of existing metadata", :yellow)
        end

        metadata = build_metadata(path)
        write_metadata(path, metadata)

        say_status(:create, ".file-set.yml", :green)
        say("")
        say("Initialized tree_meta in #{path}")
        say("Edit .file-set.yml to configure your project structure.")
        true
      end

      private

      def build_metadata(path)
        template = deep_dup(DEFAULT_TEMPLATE)

        # Set project name from directory
        template["project"]["name"] = File.basename(path)

        # Set framework if provided or detected
        template["project"]["framework"] = determine_framework(path)

        # Build structure based on framework
        if template["project"]["framework"]
          template["structure"] = framework_structure(template["project"]["framework"])
        end

        template
      end

      def determine_framework(path)
        return options[:framework] if options[:framework]

        detected = file_analyzer.detect_framework(path)
        if detected
          say_status(:detect, "Detected framework: #{detected}", :cyan)
        end
        detected
      end

      def framework_structure(framework)
        case framework
        when "rails"
          rails_structure
        when "node", "react"
          node_structure
        when "python", "django"
          python_structure
        else
          {}
        end
      end

      def rails_structure
        {
          "models" => {
            "location" => "app/models",
            "pattern" => "*.rb",
            "conventions" => ["singular_class_name", "snake_case_filename"]
          },
          "controllers" => {
            "location" => "app/controllers",
            "pattern" => "*_controller.rb",
            "conventions" => ["plural_class_name", "restful_actions"]
          },
          "views" => {
            "location" => "app/views",
            "pattern" => "**/*.erb"
          },
          "migrations" => {
            "location" => "db/migrate",
            "pattern" => "*.rb"
          }
        }
      end

      def node_structure
        {
          "src" => {
            "location" => "src",
            "pattern" => "**/*.{js,ts,jsx,tsx}"
          },
          "tests" => {
            "location" => "test",
            "pattern" => "**/*.{test,spec}.{js,ts}"
          }
        }
      end

      def python_structure
        {
          "src" => {
            "location" => "src",
            "pattern" => "**/*.py"
          },
          "tests" => {
            "location" => "tests",
            "pattern" => "test_*.py"
          }
        }
      end

      def write_metadata(path, metadata)
        return if dry_run?

        file_path = File.join(path, ".file-set.yml")
        File.write(file_path, YAML.dump(metadata))
      end

      def deep_dup(hash)
        hash.transform_values do |value|
          case value
          when Hash then deep_dup(value)
          when Array then value.map { |v| v.is_a?(Hash) ? deep_dup(v) : v.dup }
          else value.dup rescue value
          end
        end
      end
    end
  end
end
