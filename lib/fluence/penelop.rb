# frozen_string_literal: true

require_relative 'penelop/version'
require_relative 'penelop/errors'
require_relative 'penelop/models'
require_relative 'penelop/schema'
require_relative 'penelop/serializer'
require_relative 'penelop/parser'

module Fluence
  # Penelop XML parser and serializer for French financial data exchange format.
  module Penelop
    class << self
      # Import a Penelop file or XML string and return a Document object
      # @param input [String, IO] File path, XML string, or IO object
      # @param options [Hash] Import options
      # @return [Document] Parsed document
      def import(input, **options)
        parser = Parser.new(**options)

        case input
        when IO, StringIO
          parser.parse_io(input)
        when String
          if File.exist?(input)
            parser.parse_file(input)
          else
            parser.parse(input)
          end
        else
          raise ArgumentError, "Expected String, IO, or file path, got #{input.class}"
        end
      end

      # Import from a file path
      # @param path [String] File path
      # @param options [Hash] Import options
      # @return [Document] Parsed document
      def import_file(path, **options)
        Parser.new(**options).parse_file(path)
      end

      # Export a Document object to Penelop XML format
      # @param document [Document] Document to export
      # @param options [Hash] Export options
      # @return [String] XML string
      def export(document, **options)
        Serializer.new(**options).serialize(document)
      end

      # Export a Document to a file
      # @param document [Document] Document to export
      # @param path [String] File path
      # @param options [Hash] Export options
      def export_to_file(document, path, **options)
        Serializer.new(**options).serialize_to_file(document, path)
      end

      # Penelop format version (only v1 exists)
      PENELOP_FORMAT_VERSION = 1
    end
  end
end
