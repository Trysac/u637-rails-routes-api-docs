# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::RailsRoutesApiDocs::ControllerSources do
  def summary(path, verb = "get")
    shop.openapi.dig("paths", path, verb, "summary")
  end

  it "reads the action and not another method of the file with the same name" do
    expect(summary("/files/{path}")).to eq("Downloads a file.")
  end

  it "finds an action that comes from a concern" do
    expect(summary("/search")).to eq("Searches by name.")
  end

  it "finds an action inherited from another controller" do
    expect(summary("/admin/users")).to eq("Lists users.")
  end

  it "gives no summary for an action with no method and for a controller that does not exist" do
    expect([summary("/pages/about"), summary("/missing")]).to eq([nil, nil])
  end

  it "does not take a # inside a string for a comment, nor a comment separated by an empty line" do
    expect(reference("# Too far.\n\nTEXT = <<~TEXT\n  # Not a comment.\nTEXT").undocumented).to eq(["things#show"])
  end
end
