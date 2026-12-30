# frozen_string_literal: true

module Trysac
  module RailsRoutesApiDocs
    # The schemas declared with `@schema Name {property: Type}` in any comment of the controller files.
    class Schemas
      # A declaration that has the right form.
      Declaration = Data.define(:name, :properties, :file, :line)

      # The form of the text after `@schema`.
      FORM = /\A(\w+)\s*\{(.*)\}\z/
      # The form of each property.
      PROPERTY = /\A([\w-]+):\s*(\S.*)\z/

      # @param files [Array<SourceComments>] the files to read
      # @param warnings [Warnings] where the problems go
      def initialize(files, warnings)
        @warnings = warnings
        @declarations = {}
        files.each do |file|
          ActionComment.new(file.file, file.all).tagged("schema").each { |tag| declare(file, tag) }
        end
      end

      # @return [Types] the built-in types and these schemas
      def types
        @types ||= Types.new(@declarations.keys)
      end

      # @return [Hash{String => Hash}] the `components/schemas` of the document
      def to_h
        @declarations.transform_values { |declaration| object(declaration) }
      end

      private

      def declare(file, tag)
        name, properties = tag.text.match(FORM)&.captures
        return warn(file.file, tag.line, "@schema needs the form Name {property: Type}") unless name
        return warn(file.file, tag.line, "#{name} is a built-in type") if Types::BUILT_IN.key?(name)

        properties = properties.split(",").map(&:strip)
        add(Declaration.new(name: name, properties: properties, file: file.file, line: tag.line))
      end

      def add(declaration)
        first = (@declarations[declaration.name] ||= declaration)
        return if first.properties == declaration.properties

        warn(declaration.file, declaration.line, "#{declaration.name} is already declared with other properties")
      end

      def object(declaration)
        types = declaration.properties.to_h { |text| property(declaration, text) }.compact
        required = types.reject { |_, type| type.end_with?("?") }.keys
        properties = types.to_h { |name, type| [name, resolve(declaration, type)] }
        { "type" => "object", "properties" => properties, "required" => required.presence }.compact
      end

      def property(declaration, text)
        name, type = text.match(PROPERTY)&.captures
        warn(declaration.file, declaration.line, "#{text.inspect} needs the form property: Type") unless name
        [name, type]
      end

      def resolve(declaration, type)
        types.resolve(type) || warn(declaration.file, declaration.line, "unknown type #{type}") || {}
      end

      def warn(file, line, message)
        @warnings.add(file, line, message)
        nil
      end
    end
  end
end
