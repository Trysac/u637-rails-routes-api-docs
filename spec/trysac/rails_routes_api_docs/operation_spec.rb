# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::RailsRoutesApiDocs::Operation do
  let(:id) { { "name" => "id", "in" => "path", "required" => true, "schema" => { "type" => "string" } } }

  it "turns the comment `# Lists users.` above def index into the summary" do
    index = shop.openapi.dig("paths", "/users", "get")

    expect(index).to include("summary" => "Lists users.", "description" => "The newest user is first.")
  end

  it "reads `# @param page [Integer] page number` as a query parameter with the type integer" do
    expect(operation("# @param page [Integer] page number")["parameters"]).to eq(
      [id, { "name" => "page", "in" => "query", "required" => false,
             "description" => "page number", "schema" => { "type" => "integer" } }]
    )
  end

  it "always marks a path parameter with required: true, documented or not" do
    documented = operation("# @param id [Integer] the number")["parameters"]

    expect(documented).to eq([id.merge("description" => "the number", "schema" => { "type" => "integer" })])
    expect(operation("# Shows.")["parameters"]).to eq([id])
  end

  it "reads `# @response 200 [User] the user` and `# @response 404 not found`" do
    responses = shop.openapi.dig("paths", "/users/{id}", "get", "responses")

    expect(responses["404"]).to eq("description" => "not found")
    expect(responses["200"]).to eq(
      "description" => "the user",
      "content" => { "application/json" => { "schema" => { "$ref" => "#/components/schemas/User" } } }
    )
  end

  it "uses the standard phrase when a response has no text" do
    responses = operation("# @response 204\n# @response 299 [Integer]")["responses"]

    expect(responses.transform_values { |response| response["description"] })
      .to eq("204" => "No Content", "299" => "Status 299")
  end

  it "joins the lines that continue a tag" do
    parameters = operation("# @param page [Integer] the page,\n#   from 1\n# Shows.")["parameters"]

    expect(parameters.last["description"]).to eq("the page, from 1")
  end

  it "warns with the file and the line of an unknown type and goes on: [Foo]" do
    document = reference("# Shows.\n# @response 200 [Foo] a thing\n# @response 404 not found")

    expect(document.warnings).to match([/things_controller\.rb:3: unknown type Foo\z/])
    expect(document.openapi.dig("paths", "/things/{id}", "get", "responses")).to eq(
      "200" => { "description" => "a thing" }, "404" => { "description" => "not found" }
    )
  end

  {
    "@param page Integer" => "@param needs the form name [Type] description",
    "@response 99 [Integer] x" => "@response needs the form status [Type] description, with a status from 100 to 599",
    "@response ok" => "@response needs the form status [Type] description, with a status from 100 to 599",
    "@param page [Foo] x" => "unknown type Foo",
    "@return [Integer]" => "unknown tag @return"
  }.each do |tag, message|
    it "warns about `#{tag}`" do
      warnings = reference("# Shows.\n# #{tag}").warnings

      expect(warnings).to match([/things_controller\.rb:3: #{Regexp.escape(message)}\z/])
    end
  end

  it "keeps the first of two tags with the same name" do
    document = reference("# @response 200 one\n# @response 200 two")

    expect(document.warnings).to match([/:3: @response 200 is repeated\z/])
    expect(document.to_json).to include('"description": "one"')
  end

  it "leaves the lines for other tools out of the text" do
    expect(operation("# steep:ignore\n# Shows.")["summary"]).to eq("Shows.")
  end
end
