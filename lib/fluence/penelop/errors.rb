# frozen_string_literal: true

module Fluence
  module Penelop
    # Base exception for all Penelop errors
    class Error < StandardError; end

    # Parsing errors
    class ParseError < Error; end

    # Raised when the XML format is invalid
    class InvalidFormatError < ParseError; end

    # Version-related errors
    class VersionError < Error; end

    # Raised when the Penelop format version is not supported
    class UnsupportedVersionError < VersionError
      attr_reader :version

      def initialize(version)
        @version = version
        super("Unsupported Penelop version: #{@version}")
      end
    end

    # File-related errors
    class FileError < Error; end

    # Raised when file is not found
    class FileNotFoundError < FileError
      attr_reader :path

      def initialize(path)
        @path = path
        super("File not found: #{path}")
      end
    end

    # Raised when file permissions prevent read/write
    class PermissionError < FileError
      attr_reader :path, :operation

      def initialize(path, operation: :read)
        @path = path
        @operation = operation
        super("Permission denied: cannot #{operation} file #{path}")
      end
    end
  end
end
