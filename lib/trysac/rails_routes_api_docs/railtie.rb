# frozen_string_literal: true

require "rails/railtie"

module Trysac
  module RailsRoutesApiDocs
    # Adds the task `api_docs:generate` to the application.
    class Railtie < Rails::Railtie
      rake_tasks do
        namespace :api_docs do
          desc "Write the OpenAPI and Markdown reference of the routes"
          task generate: :environment do
            RailsRoutesApiDocs::Railtie.write_reference
          end
        end
      end

      # Writes the two files and shows the problems in the error output. In strict mode, when an action has no
      # description, it writes nothing and ends the process with code 1.
      #
      # @return [void]
      def self.write_reference
        config = RailsRoutesApiDocs.config
        document = RailsRoutesApiDocs.generate(strict: false)
        document.problems.each { |problem| Kernel.warn(problem) }
        exit(1) if config.strict && document.undocumented.any?

        document.write(Rails.root.join(config.output_dir)).each { |file| puts "wrote #{file}" }
      end
    end
  end
end
