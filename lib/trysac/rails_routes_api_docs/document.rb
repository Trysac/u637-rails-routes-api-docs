# frozen_string_literal: true

require "fileutils"
require "json"

module Trysac
  module RailsRoutesApiDocs
    # A generated reference: the OpenAPI document and what was missing or wrong in the comments.
    class Document
      # @return [Hash] the OpenAPI document, with string keys
      attr_reader :openapi
      # @return [Array<String>] the problems in the comments, as `file:line: message`
      attr_reader :warnings
      # @return [Array<String>] the actions with no description, as `users#show`
      attr_reader :undocumented

      # @param openapi [Hash] the OpenAPI document, with string keys
      # @param warnings [Array<String>] the problems in the comments
      # @param undocumented [Array<String>] the actions with no description
      def initialize(openapi, warnings: [], undocumented: [])
        @openapi = openapi
        @warnings = warnings
        @undocumented = undocumented
      end

      # @return [Array<String>] the warnings, and `undocumented: users#show` for each action with no description
      def problems
        warnings + undocumented.map { |action| "undocumented: #{action}" }
      end

      # @return [String] the OpenAPI document in JSON, indented; the arguments of `to_json` are ignored
      def to_json(*)
        "#{JSON.pretty_generate(openapi)}\n"
      end

      # @return [String] the same document as a Markdown page
      def to_markdown
        Markdown.new(openapi).to_s
      end

      # Writes `openapi.json` and `API.md`, with the same bytes on every system.
      #
      # @param folder [String, Pathname] the folder, created when it does not exist
      # @return [Array<String>] the two files
      def write(folder)
        FileUtils.mkdir_p(folder)
        { "openapi.json" => to_json, "API.md" => to_markdown }.map do |name, text|
          File.join(folder, name).tap { |file| File.binwrite(file, text) }
        end
      end
    end
  end
end
