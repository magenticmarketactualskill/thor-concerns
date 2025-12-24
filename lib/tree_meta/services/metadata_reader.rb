module TreeMeta
  module Services
    # MetadataReader Service
    #
    # Responsibilities:
    # - Read .file-set metadata files (YAML or JSON)
    # - Parse and validate metadata structure
    # - Cache metadata for performance
    # - Provide access to project configuration
    class MetadataReader < Base
      METADATA_FILES = %w[.file-set.yml .file-set.yaml .file-set.json].freeze

      def initialize(options = {})
        super
        @cache = {}
      end

      # Read metadata from the project root
      # Returns parsed metadata hash or raises MetadataError
      def read(path = nil)
        path ||= project_root
        cache_key = File.expand_path(path)

        return @cache[cache_key] if @cache.key?(cache_key)

        metadata_path = find_metadata_file(path)
        raise MetadataNotFoundError, path unless metadata_path

        @cache[cache_key] = parse_metadata(metadata_path)
      end

      # Check if metadata exists in the given path
      def exists?(path = nil)
        path ||= project_root
        !find_metadata_file(path).nil?
      end

      # Get project name from metadata
      def project_name(path = nil)
        metadata = read(path)
        metadata.dig("project", "name")
      end

      # Get framework from metadata
      def framework(path = nil)
        metadata = read(path)
        metadata.dig("project", "framework")
      end

      # Get structure configuration from metadata
      def structure(path = nil)
        metadata = read(path)
        metadata["structure"] || {}
      end

      # Clear the metadata cache
      def clear_cache
        @cache.clear
      end

      # Get the path to the metadata file
      def metadata_path(path = nil)
        find_metadata_file(path || project_root)
      end

      private

      def find_metadata_file(path)
        METADATA_FILES.each do |filename|
          full_path = File.join(path, filename)
          return full_path if File.exist?(full_path)
        end
        nil
      end

      def parse_metadata(path)
        debug("Parsing metadata from: #{path}")
        content = File.read(path)

        if path.end_with?(".json")
          parse_json(path, content)
        else
          parse_yaml(path, content)
        end
      end

      def parse_yaml(path, content)
        YAML.safe_load(content, permitted_classes: [Symbol]) || {}
      rescue Psych::SyntaxError => e
        raise MetadataParseError.new(path, e.message)
      end

      def parse_json(path, content)
        JSON.parse(content)
      rescue JSON::ParserError => e
        raise MetadataParseError.new(path, e.message)
      end
    end
  end
end
