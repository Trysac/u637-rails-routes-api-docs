# frozen_string_literal: true

require "tmpdir"

# Builds a reference for a controller written in the example.
module Reference
  # The reference of the application in `spec/support/app`, with the default configuration.
  def shop
    Trysac::RailsRoutesApiDocs.generate(config: Trysac::RailsRoutesApiDocs::Config.new)
  end

  # The reference of `GET /things/:id`, answered by an action with this comment.
  def reference(comment, **)
    source = "class ThingsController < ActionController::Base\n#{comment.gsub(/^/, "  ")}\n  def show\n  end\nend\n"
    with_controller(source) { Trysac::RailsRoutesApiDocs.generate(routes: things, **) }
  end

  # The operation of that route.
  def operation(comment)
    reference(comment).openapi.dig("paths", "/things/{id}", "get")
  end

  private

  def things
    ActionDispatch::Routing::RouteSet.new.tap { |set| set.draw { get "things/:id", to: "things#show" } }
  end

  # `source_location` needs a real file.
  def with_controller(source)
    Dir.mktmpdir do |folder|
      file = File.join(folder, "things_controller.rb")
      File.write(file, source)
      stub_const("ThingsController", Class.new(ActionController::Base))
      load file
      yield
    end
  end
end
