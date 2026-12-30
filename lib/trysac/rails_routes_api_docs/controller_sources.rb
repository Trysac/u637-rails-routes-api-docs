# frozen_string_literal: true

module Trysac
  module RailsRoutesApiDocs
    # Finds the comment above the method that answers an action, also when it is inherited or comes from a concern.
    class ControllerSources
      # Starts with no file read.
      def initialize
        @files = {}
      end

      # @param endpoint [RouteTable::Endpoint] a route
      # @return [ActionComment, nil] nothing when the action has no method, for example one with only a template
      def comment(endpoint)
        file, line = location(endpoint)
        ActionComment.new(file, source(file).above(line)) if file
      end

      # @return [Array<SourceComments>] the files read until now
      def files
        @files.values
      end

      private

      def location(endpoint)
        controller = "#{endpoint.controller.camelize}Controller".safe_constantize
        return unless controller&.action_methods&.include?(endpoint.action)

        controller.instance_method(endpoint.action).source_location
      end

      def source(file)
        @files[file] ||= SourceComments.new(file)
      end
    end
  end
end
