      def safe_file_operation
        begin
          yield
        rescue Errno::EACCES => e
          raise StatusCommandError.new("Permission denied: #{e.message}")
        rescue Errno::ENOENT => e
          raise StatusCommandError.new("File or directory not found: #{e.message}")
        rescue Errno::ENOSPC => e
          raise StatusCommandError.new("No space left on device: #{e.message}")
        rescue => e
          raise StatusCommandError.new("File operation failed: #{e.message}")
        end
      end