# frozen_string_literal: true

module Trysac
  module RailsRoutesApiDocs
    # The comments of a Ruby file that have a line of their own. A `#` inside a string or a heredoc is not a comment.
    class SourceComments
      # One line of a comment, without the `#` and one space.
      Line = Data.define(:number, :text)

      # @return [String] the file
      attr_reader :file

      # @param file [String] a Ruby file in UTF-8
      def initialize(file)
        @file = file
        comments = Prism.parse_comments(File.read(file, encoding: Encoding::UTF_8))
        @lines = comments.grep(Prism::InlineComment).reject(&:trailing?).to_h { |comment| line(comment) }
      end

      # @return [Array<Line>] every line, from top to bottom
      def all
        @lines.values
      end

      # @param number [Integer] the line of a definition, from 1
      # @return [Array<Line>] the comment that ends on the line before it, from top to bottom
      def above(number)
        (number - 1).downto(1).lazy.map { |above| @lines[above] }.take_while(&:itself).to_a.reverse
      end

      private

      def line(comment)
        number = comment.location.start_line
        [number, Line.new(number: number, text: comment.slice.sub(/\A#+ ?/, "").rstrip)]
      end
    end
  end
end
