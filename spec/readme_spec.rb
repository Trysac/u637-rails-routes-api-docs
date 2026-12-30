# frozen_string_literal: true

require "spec_helper"
require "json"
require "open3"
require "rbconfig"
require "tmpdir"

# Runs the examples of the README as they are written, in a new Rails application.
RSpec.describe "README examples" do
  around do |example|
    Dir.mktmpdir do |folder|
      write_application(folder)
      Dir.chdir(folder) { example.run }
    end
  end

  let(:readme) { File.read(File.expand_path("../README.md", __dir__), encoding: "UTF-8") }

  # The files of the application that the README does not show.
  let(:application) do
    {
      "app/controllers/application_controller.rb" => "class ApplicationController < ActionController::Base\nend\n",
      "Rakefile" => "require_relative \"config/environment\"\nRails.application.load_tasks\n",
      "config/environment.rb" => <<~RUBY
        require "logger"
        require "rails"
        require "action_controller/railtie"
        require "trysac/rails_routes_api_docs"

        class Shop < Rails::Application
          config.root = File.expand_path("..", __dir__)
          config.eager_load = false
          config.secret_key_base = "only-for-the-specs"
          config.logger = Logger.new(nil)
          routes.append { resources :users, only: [:index, :show, :destroy] }
        end

        Shop.initialize!
      RUBY
    }
  end

  # The first line of each Ruby example is the path of its file.
  def write_application(folder)
    readme.scan(/^```ruby\n# (\S+)\n(.*?)^```$/m).to_h.merge(application).each do |name, text|
      file = File.join(folder, name)
      FileUtils.mkdir_p(File.dirname(file))
      File.write(file, text)
    end
  end

  def ruby(*)
    Open3.capture3(RbConfig.ruby, "-I", File.expand_path("../lib", __dir__), *)
  end

  # The text that the README shows after an example.
  def shown(number)
    readme.scan(/^```text\n(.*?)^```$/m).flatten.fetch(number)
  end

  it "runs the task and shows what is missing" do
    command = readme[/^bundle exec rake (\S+)$/, 1]
    _, errors, status = ruby("-rrake", "-e", "Rake.application.run", command)
    document = JSON.parse(File.read("doc/openapi.json"))

    expect([errors, status.exitstatus]).to eq([shown(0), 0])
    expect(document["info"]).to eq("title" => "Shop API", "version" => "2.1")
    expect(File.read("doc/API.md")).to include("Lists users.")
  end

  it "prints the paths and the undocumented actions from Ruby" do
    output, = ruby("-r", "./config/environment", "reference.rb")

    expect(output).to eq(shown(1))
    expect(File.read("reference.json")).to include('"openapi": "3.1.0"')
    expect(File.size("reference.md")).to be_positive
  end
end
