# frozen_string_literal: true

require "prism"
require "rails"
require_relative "rails_routes_api_docs/version"
require_relative "rails_routes_api_docs/errors"
require_relative "rails_routes_api_docs/config"
require_relative "rails_routes_api_docs/warnings"
require_relative "rails_routes_api_docs/route_table"
require_relative "rails_routes_api_docs/source_comments"
require_relative "rails_routes_api_docs/action_comment"
require_relative "rails_routes_api_docs/controller_sources"
require_relative "rails_routes_api_docs/types"
require_relative "rails_routes_api_docs/schemas"
require_relative "rails_routes_api_docs/operation"
require_relative "rails_routes_api_docs/markdown"
require_relative "rails_routes_api_docs/document"
require_relative "rails_routes_api_docs/generator"
require_relative "rails_routes_api_docs/railtie"

# Namespace of the Trysac gems.
module Trysac
  # OpenAPI 3.1 and Markdown reference pages from the routes of a Rails application and the comments above its actions.
  module RailsRoutesApiDocs
    class << self
      # Changes the configuration, usually from an initializer.
      #
      # @yieldparam config [Config] the configuration to change
      # @return [Config] the same configuration
      def configure
        yield config
        config
      end

      # @return [Config] the configuration of the process
      def config
        @config ||= Config.new
      end

      # Reads the routes and the comments of the application.
      #
      # @param strict [Boolean] raise when an action has no description
      # @param routes [ActionDispatch::Routing::RouteSet] the routes to read
      # @param config [Config] the title, the version and the server of the document
      # @return [Document]
      # @raise [UndocumentedActionError] when `strict` is true and an action has no description
      def generate(strict: config.strict, routes: Rails.application.routes, config: self.config)
        document = Generator.new(routes: routes, config: config).document
        raise UndocumentedActionError, document.undocumented if strict && document.undocumented.any?

        document
      end
    end
  end
end
