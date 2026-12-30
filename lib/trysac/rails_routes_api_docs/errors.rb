# frozen_string_literal: true

module Trysac
  module RailsRoutesApiDocs
    # The base of the errors of this gem.
    class Error < StandardError
    end

    # Raised in strict mode when at least one action has no description.
    class UndocumentedActionError < Error
      # @return [Array<String>] every such action, as `users#show`
      attr_reader :actions

      # @param actions [Array<String>] the actions, as `users#show`
      def initialize(actions)
        @actions = actions
        super(actions.map { |action| "undocumented: #{action}" }.join("\n"))
      end
    end
  end
end
