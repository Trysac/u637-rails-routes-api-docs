# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::RailsRoutesApiDocs do
  after { described_class.instance_variable_set(:@config, nil) }

  it "has a semantic version" do
    expect(described_class::VERSION).to match(/\A\d+\.\d+\.\d+/)
  end

  it "uses the title, the version, the description and the server of the configuration" do
    described_class.configure do |config|
      config.info_title = "Shop"
      config.info_version = "2.1"
      config.info_description = "Orders and users."
      config.server_url = "https://shop.example"
    end

    expect(described_class.generate.openapi).to include(
      "info" => { "title" => "Shop", "version" => "2.1", "description" => "Orders and users." },
      "servers" => [{ "url" => "https://shop.example" }]
    )
  end

  it "raises with every undocumented action when generate gets strict: true" do
    expect { described_class.generate(strict: true) }.to raise_error(described_class::UndocumentedActionError) { |error|
      expect(error.actions).to eq(["users#show", "pages#about", "missing#index"])
      expect(error.message).to start_with("undocumented: users#show\n")
    }
  end

  it "accepts strict: true when every action has a description" do
    expect(reference("# Shows.", strict: true).undocumented).to be_empty
  end
end
