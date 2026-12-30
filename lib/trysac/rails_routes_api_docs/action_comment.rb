# frozen_string_literal: true

module Trysac
  module RailsRoutesApiDocs
    # The comment above an action: its text and its tags.
    class ActionComment
      # A tag such as `@param`, with its text and the line where it starts.
      Tag = Data.define(:name, :text, :line)

      # The tags that this gem reads.
      KNOWN_TAGS = %w[param response schema].freeze
      # Lines for other tools, which are not part of the text.
      DIRECTIVE = /\A(?:rubocop:|steep:|typed:|:nodoc:|@rbs\b)/

      # @return [String] the file of the comment
      attr_reader :file
      # @return [Array<Tag>] the tags, from top to bottom
      attr_reader :tags

      # @param file [String] the file of the comment
      # @param lines [Array<SourceComments::Line>] the lines of the comment
      def initialize(file, lines)
        @file = file
        @tags = []
        @text = []
        lines.each { |line| read(line) unless line.text.match?(DIRECTIVE) }
      end

      # @return [String, nil] the first paragraph, in one line
      def summary
        paragraphs.first
      end

      # @return [String, nil] the other paragraphs
      def description
        paragraphs.drop(1).join("\n\n").presence
      end

      # @param name [String] `param`, `response` or `schema`
      # @return [Array<Tag>] the tags with that name
      def tagged(name)
        tags.select { |tag| tag.name == name }
      end

      # @return [Array<Tag>] the tags that this gem does not read
      def unknown_tags
        tags.reject { |tag| KNOWN_TAGS.include?(tag.name) }
      end

      private

      # A line that starts with two spaces continues the tag above it.
      def read(line)
        name, text = line.text.match(/\A@(\w+)\s*(.*)\z/)&.captures
        return @tags << (@open = Tag.new(name: name, text: text, line: line.number)) if name
        return continue(line.text) if @open && line.text.start_with?("  ")

        @open = nil
        @text << line.text.strip
      end

      def continue(text)
        @open = @open.with(text: "#{@open.text} #{text.strip}")
        @tags[-1] = @open
      end

      def paragraphs
        @text.chunk_while { |before, after| before.empty? == after.empty? }.map { |lines| lines.join(" ").strip }
             .reject(&:empty?)
      end
    end
  end
end
