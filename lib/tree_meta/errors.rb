module TreeMeta
  # Base error class for all TreeMeta errors
  class Error < StandardError
    attr_reader :context

    def initialize(message, context = {})
      @context = context
      super(message)
    end
  end

  # Raised when metadata file is missing or invalid
  class MetadataError < Error; end

  # Raised when metadata file cannot be found
  class MetadataNotFoundError < MetadataError
    def initialize(path)
      super("Metadata file not found: #{path}", path: path)
    end
  end

  # Raised when metadata file has invalid format
  class MetadataParseError < MetadataError
    def initialize(path, reason)
      super("Failed to parse metadata file: #{reason}", path: path, reason: reason)
    end
  end

  # Raised for file system operation errors
  class FileOperationError < Error; end

  # Raised when a command receives invalid arguments
  class CommandError < Error; end

  # Raised when project structure doesn't match expectations
  class StructureError < Error; end

  # Raised when framework detection fails or is ambiguous
  class FrameworkError < Error; end
end
