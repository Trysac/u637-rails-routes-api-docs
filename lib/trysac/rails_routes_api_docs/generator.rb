# frozen_string_literal: true

module Trysac
  module RailsRoutesApiDocs
    # Joins the routes, the comments and the configuration in one document.
    class Generator
      # The version of OpenAPI that the document follows.
      OPENAPI = "3.1.0"

      # @param routes [ActionDispatch::Routing::RouteSet] the routes to read
      # @param config [Config] the title, the version and the server of the document
      def initialize(routes:, config:)
        @config = config
        @warnings = Warnings.new(Rails.root)
        sources = ControllerSources.new
        @comments = RouteTable.new(routes).endpoints.to_h { |endpoint| [endpoint, sources.comment(endpoint)] }
        @schemas = Schemas.new(sources.files, @warnings)
      end

      # @return [Document] the document, with its warnings and the actions with no description
      def document
        openapi = {
          "openapi" => OPENAPI, "info" => info, "servers" => servers,
          "paths" => paths, "components" => components
        }.compact
        Document.new(openapi, warnings: @warnings.to_a, undocumented: undocumented)
      end

      private

      def info
        {
          "title" => @config.info_title, "version" => @config.info_version, "description" => @config.info_description
        }.compact
      end

      def servers
        [{ "url" => @config.server_url }] if @config.server_url
      end

      def components
        schemas = @schemas.to_h
        { "schemas" => schemas } if schemas.any?
      end

      def paths
        ids = []
        @comments.each_with_object({}) do |(endpoint, comment), paths|
          ids << operation_id(endpoint, ids)
          operation = Operation.new(endpoint, comment || ActionComment.new("", []), @schemas.types, @warnings)
          (paths[endpoint.path] ||= {})[endpoint.verb] = operation.to_h(ids.last)
        end
      end

      # `users_update`; the next routes to the same action get `users_update_put`, `users_update_put_2` and so on.
      def operation_id(endpoint, taken)
        id = endpoint.name.gsub(/\W+/, "_")
        return id unless taken.include?(id)

        id = "#{id}_#{endpoint.verb}"
        return id unless taken.include?(id)

        (2..).lazy.map { |number| "#{id}_#{number}" }.find { |numbered| !taken.include?(numbered) }
      end

      def undocumented
        @comments.reject { |_, comment| comment&.summary }.keys.map(&:name).uniq
      end
    end
  end
end
