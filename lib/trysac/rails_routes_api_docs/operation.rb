# frozen_string_literal: true

module Trysac
  module RailsRoutesApiDocs
    # The OpenAPI operation of one endpoint, from its path and the comment above its action.
    class Operation
      # The form of the text after `@param`.
      PARAM = /\A(\S+)\s+\[([^\[\]]+)\](?:\s+(.*))?\z/
      # The form of the text after `@response`.
      RESPONSE = /\A([1-5]\d\d)(?:\s+\[([^\[\]]+)\])?(?:\s+(.*))?\z/

      # @param endpoint [RouteTable::Endpoint] the path and the method
      # @param comment [ActionComment] the comment above the action
      # @param types [Types] the types that the tags can name
      # @param warnings [Warnings] where the problems go
      def initialize(endpoint, comment, types, warnings)
        @endpoint = endpoint
        @comment = comment
        @types = types
        @warnings = warnings
      end

      # @param id [String] the `operationId`
      # @return [Hash] the operation, without the keys that have no value
      def to_h(id)
        @comment.unknown_tags.each { |tag| warn(tag, "unknown tag @#{tag.name}") }
        {
          "operationId" => id, "summary" => @comment.summary, "description" => @comment.description,
          "parameters" => parameters.presence, "responses" => responses.presence
        }.compact
      end

      private

      def parameters
        documented = read("param", PARAM, "name [Type] description") do |tag, type, text|
          { "description" => text, "schema" => schema(tag, type) || {} }
        end
        in_path = @endpoint.path_parameters.map { |name| parameter(name, "path", documented.delete(name)) }
        in_path + documented.map { |name, details| parameter(name, "query", details) }
      end

      def parameter(name, place, details)
        details ||= { "schema" => { "type" => "string" } }
        { "name" => name, "in" => place, "required" => place == "path", **details }.compact
      end

      def responses
        form = "status [Type] description, with a status from 100 to 599"
        documented = read("response", RESPONSE, form) do |tag, type, text|
          schema = schema(tag, type) if type
          { "description" => text, "content" => schema && { "application/json" => { "schema" => schema } } }
        end
        documented.to_h { |status, details| [status, response(status, details)] }
      end

      # The description of a response is mandatory in OpenAPI.
      def response(status, details)
        { **details, "description" => details["description"] || phrase(status) }.compact
      end

      def phrase(status)
        Rack::Utils::HTTP_STATUS_CODES.fetch(status.to_i, "Status #{status}")
      end

      # Reads the tags with one name into a hash whose key is the first word of the tag.
      def read(name, form, expected)
        @comment.tagged(name).each_with_object({}) do |tag, found|
          key, type, text = tag.text.match(form)&.captures
          next warn(tag, "@#{name} needs the form #{expected}") unless key
          next warn(tag, "@#{name} #{key} is repeated") if found.key?(key)

          found[key] = yield(tag, type, text.presence)
        end
      end

      def schema(tag, type)
        @types.resolve(type) || warn(tag, "unknown type #{type}")
      end

      def warn(tag, message)
        @warnings.add(@comment.file, tag.line, message)
        nil
      end
    end
  end
end
