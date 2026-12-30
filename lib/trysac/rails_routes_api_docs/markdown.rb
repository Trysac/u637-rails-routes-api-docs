# frozen_string_literal: true

module Trysac
  module RailsRoutesApiDocs
    # Writes an OpenAPI document made by this gem as a Markdown page.
    class Markdown
      # @param openapi [Hash] the document, with string keys
      def initialize(openapi)
        @openapi = openapi
      end

      # @return [String] the page, which ends with a line break
      def to_s
        blocks = [*header, *operations, *schemas]
        "#{blocks.compact.join("\n\n")}\n"
      end

      private

      def header
        info = @openapi.fetch("info")
        server = @openapi.dig("servers", 0, "url")
        ["# #{info["title"]}", "Version #{info["version"]}", info["description"], server && "Server: <#{server}>"]
      end

      def operations
        @openapi.fetch("paths").flat_map do |path, methods|
          methods.flat_map { |verb, operation| operation("#{verb.upcase} #{path}", operation) }
        end
      end

      def operation(title, operation)
        [
          "## `#{title}`", operation["summary"] || "No description.", operation["description"],
          table(%w[Parameter In Type Required Description], parameters(operation)),
          table(%w[Status Type Description], responses(operation))
        ]
      end

      def parameters(operation)
        operation.fetch("parameters", []).map do |parameter|
          required = parameter["required"] ? "yes" : "no"
          ["`#{parameter["name"]}`", parameter["in"], type(parameter["schema"]), required, parameter["description"]]
        end
      end

      def responses(operation)
        operation.fetch("responses", {}).map do |status, response|
          schema = response.dig("content", "application/json", "schema")
          [status, schema && type(schema), response["description"]]
        end
      end

      def schemas
        @openapi.dig("components", "schemas").to_h.flat_map do |name, schema|
          rows = schema["properties"].map do |property, details|
            ["`#{property}`", type(details), schema["required"].to_a.include?(property) ? "yes" : "no"]
          end
          ["## #{name}", table(%w[Property Type Required], rows)]
        end
      end

      def table(titles, rows)
        return if rows.empty?

        [titles, titles.map { "---" }, *rows].map do |cells|
          "| #{cells.map { |cell| cell.to_s.gsub("|", "\\|") }.join(" | ")} |"
        end.join("\n")
      end

      def type(schema)
        return schema["$ref"].split("/").last.then { |name| "[#{name}](##{name.downcase})" } if schema["$ref"]
        return "array of #{type(schema["items"])}" if schema["items"]

        [schema.fetch("type", "any"), schema["format"]&.then { |format| "(#{format})" }].compact.join(" ")
      end
    end
  end
end
