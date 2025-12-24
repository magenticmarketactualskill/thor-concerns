module TreeMeta
  module Services
    # Base class for all services
    # Provides common functionality like logging, error handling, and configuration access
    class Base
      attr_reader :options

      def initialize(options = {})
        @options = options
      end

      protected

      def verbose?
        options[:verbose]
      end

      def debug?
        options[:debug]
      end

      def log(message)
        puts message if verbose?
      end

      def debug(message)
        puts "[DEBUG] #{message}" if debug?
      end

      def project_root
        @project_root ||= find_project_root
      end

      def find_project_root
        dir = Dir.pwd
        loop do
          return dir if metadata_exists?(dir)
          parent = File.dirname(dir)
          return Dir.pwd if parent == dir # reached filesystem root
          dir = parent
        end
      end

      def metadata_exists?(dir)
        File.exist?(File.join(dir, ".file-set.yml")) ||
          File.exist?(File.join(dir, ".file-set.yaml")) ||
          File.exist?(File.join(dir, ".file-set.json"))
      end
    end
  end
end
