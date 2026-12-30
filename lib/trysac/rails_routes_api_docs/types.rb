# frozen_string_literal: true

module Trysac
  module RailsRoutesApiDocs
    # Turns the type of a tag, such as `Integer`, `Array<User>` or `String?`, into a JSON Schema.
    class Types
      # The types that need no `@schema`.
      BUILT_IN = {
        "Integer" => { "type" => "integer" },
        "Number" => { "type" => "number" },
        "Float" => { "type" => "number" },
        "String" => { "type" => "string" },
        "Boolean" => { "type" => "boolean" },
        "Object" => { "type" => "object" },
        "Date" => { "type" => "string", "format" => "date" },
        "DateTime" => { "type" => "string", "format" => "date-time" }
      }.freeze

      # @param schemas [Array<String>] the names declared with `@schema`
      def initialize(schemas)
        @schemas = schemas
      end

      # @param text [String] the type; a last `?` does not change it
      # @return [Hash, nil] the schema, or nothing when the type is unknown
      def resolve(text)
        name = text.strip.delete_suffix("?")
        return list(name[/\AArray<(.+)>\z/, 1]) if name.start_with?("Array<")
        return { "$ref" => "#/components/schemas/#{name}" } if @schemas.include?(name)

        BUILT_IN[name]
      end

      private

      def list(item)
        items = resolve(item) if item
        { "type" => "array", "items" => items } if items
      end
    end
  end
end
