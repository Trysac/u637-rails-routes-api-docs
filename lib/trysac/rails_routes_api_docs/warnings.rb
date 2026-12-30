# frozen_string_literal: true

module Trysac
  module RailsRoutesApiDocs
    # Collects the problems found in the comments. None of them stops the document.
    class Warnings
      # @param root [String, Pathname] the folder that the file names are relative to
      def initialize(root)
        @prefix = "#{root}/"
        @messages = []
      end

      # @param file [String] the file with the problem
      # @param line [Integer] its line, from 1
      # @param message [String] what is wrong
      # @return [void]
      def add(file, line, message)
        @messages << "#{file.delete_prefix(@prefix)}:#{line}: #{message}"
      end

      # @return [Array<String>] the messages, each one once: two routes can reach the same action
      def to_a
        @messages.uniq
      end
    end
  end
end
