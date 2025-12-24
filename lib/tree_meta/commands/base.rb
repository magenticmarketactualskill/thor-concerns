module TreeMeta
  module Commands
    # Base class for all commands
    # Provides common functionality for command implementations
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

      def dry_run?
        options[:dry_run]
      end

      def say(message, color = nil)
        if color
          puts colorize(message, color)
        else
          puts message
        end
      end

      def say_status(status, message, color = :green)
        status_str = status.to_s.rjust(12)
        puts "#{colorize(status_str, color)}  #{message}"
      end

      def error(message)
        say_status(:error, message, :red)
      end

      def warning(message)
        say_status(:warning, message, :yellow)
      end

      def metadata_reader
        @metadata_reader ||= Services::MetadataReader.new(options)
      end

      def file_analyzer
        @file_analyzer ||= Services::FileAnalyzer.new(options)
      end

      private

      def colorize(text, color)
        colors = {
          red: "\e[31m",
          green: "\e[32m",
          yellow: "\e[33m",
          blue: "\e[34m",
          cyan: "\e[36m",
          reset: "\e[0m"
        }

        "#{colors[color]}#{text}#{colors[:reset]}"
      end
    end
  end
end
