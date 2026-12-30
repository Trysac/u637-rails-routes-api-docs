# frozen_string_literal: true

module Trysac
  module RailsRoutesApiDocs
    # The routes of an application that reach one of its actions, as OpenAPI paths.
    class RouteTable
      # One method of one path.
      Endpoint = Data.define(:path, :verb, :controller, :action) do
        # @return [String] the action, as `users#show`
        def name
          "#{controller}##{action}"
        end

        # @return [Array<String>] the names between braces in the path
        def path_parameters
          path.scan(/\{(\w+)\}/).flatten
        end
      end

      # The methods that an OpenAPI 3.1 path can have.
      METHODS = %w[get put post delete options head patch trace].freeze
      # The methods listed for a route that accepts all of them (`via: :all`).
      ANY_METHOD = %w[get put post delete patch].freeze

      # @param routes [ActionDispatch::Routing::RouteSet] the routes of the application
      def initialize(routes)
        @routes = routes
      end

      # @return [Array<Endpoint>] in the order of the routes; when two answer the same request, only the first
      def endpoints
        @routes.routes.select { |route| action?(route) }.flat_map { |route| expand(route) }
               .uniq { |endpoint| [endpoint.path, endpoint.verb] }
      end

      private

      # Redirects, engines and other Rack applications are not dispatchers. `rails/health` and the like belong to Rails.
      def action?(route)
        return false unless route.app.dispatcher? && route.defaults[:controller] && route.defaults[:action]

        !route.path.spec.to_s.start_with?("/rails/") && !route.defaults[:controller].start_with?("rails/")
      end

      def expand(route)
        paths(route.path.spec.to_s.gsub("(.:format)", "")).product(verbs(route)).map do |path, verb|
          Endpoint.new(path: path, verb: verb, controller: route.defaults[:controller], action: route.defaults[:action])
        end
      end

      # A path parameter is always required in OpenAPI, so each optional segment gives one path with it and one without.
      def paths(spec)
        return [template(spec)] unless spec.match?(/\([^()]*\)/)

        paths(spec.sub(/\([^()]*\)/, "")) + paths(spec.sub(/\(([^()]*)\)/, '\1'))
      end

      def template(spec)
        path = spec.gsub(/[:*](\w+)/, '{\1}').squeeze("/")
        path == "/" ? path : path.delete_suffix("/")
      end

      def verbs(route)
        route.verb.empty? ? ANY_METHOD : route.verb.downcase.split("|") & METHODS
      end
    end
  end
end
