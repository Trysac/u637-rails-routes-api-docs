# frozen_string_literal: true

module Trysac
  module RailsRoutesApiDocs
    # What the application can change. See `RailsRoutesApiDocs.configure`.
    class Config
      # @return [Boolean] whether an action with no description is an error; `false` by default
      attr_accessor :strict

      # @return [String] where the Rake task writes, relative to the root of the application; `doc` by default
      attr_accessor :output_dir

      # @return [String, nil] the address of the API; without it the document has no `servers`
      attr_accessor :server_url

      # @return [String] the title of the document
      attr_accessor :info_title

      # @return [String] the version of the API, not of OpenAPI
      attr_accessor :info_version

      # @return [String, nil] the text under the title
      attr_accessor :info_description

      # Sets the default values.
      def initialize
        @strict = false
        @output_dir = "doc"
        @info_title = "API reference"
        @info_version = "1.0"
      end
    end
  end
end
