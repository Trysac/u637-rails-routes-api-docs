# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::RailsRoutesApiDocs::Document do
  let(:openapi) { JSON.parse(shop.to_json) }

  # The rules that the README lists.
  describe "the rules of OpenAPI" do
    it "has openapi 3.1.0, a title and a version" do
      expect(openapi["openapi"]).to eq("3.1.0")
      expect(openapi["info"]).to eq("title" => "API reference", "version" => "1.0")
    end

    it "has only paths that start with / and whose parameters are all declared" do
      openapi["paths"].each do |path, methods|
        expect(path).to start_with("/")
        declared = methods.values.map { |operation| in_path(operation) }
        expect(declared).to all(eq(path.scan(/\{(\w+)\}/).flatten))
      end
    end

    it "has a target for each $ref" do
      references = shop.to_json.scan(%r{"\$ref": "#/components/schemas/(\w+)"}).flatten

      expect(references.uniq).to eq(["User"])
      expect(openapi.dig("components", "schemas")).to include(*references)
    end

    it "has a unique operationId for each operation" do
      ids = openapi["paths"].values.flat_map(&:values).map { |operation| operation["operationId"] }

      expect(ids).to eq(ids.uniq)
      expect(ids).to include("users_index", "users_update", "users_update_put", "admin_users_index")
    end

    it "has a description for each response" do
      responses = openapi["paths"].values.flat_map(&:values).flat_map { |operation| operation["responses"].to_h.values }

      expect(responses.map { |response| response["description"] }).to all(match(/\S/))
    end
  end

  it "lists each action with no description once, as undocumented: users#show" do
    expect(shop.undocumented).to eq(["users#show", "pages#about", "missing#index"])
    expect(shop.problems).to include("undocumented: users#show")
  end

  it "keeps an action with no description in the document" do
    expect(openapi.dig("paths", "/missing", "get")).to eq("operationId" => "missing_index")
  end

  it "numbers the third route to an action with the same method" do
    routes = ActionDispatch::Routing::RouteSet.new
    routes.draw { %w[a b c d].each { |path| get path, to: "missing#index" } }
    paths = Trysac::RailsRoutesApiDocs.generate(routes: routes).openapi["paths"]

    expect(paths.values.map { |methods| methods["get"]["operationId"] })
      .to eq(%w[missing_index missing_index_get missing_index_get_2 missing_index_get_3])
  end

  it "writes the same bytes twice, without carriage returns" do
    bytes = Array.new(2) { Dir.mktmpdir { |folder| shop.write(folder).map { |file| File.binread(file) } } }

    expect(bytes.first).to eq(bytes.last)
    expect(bytes.first.join).not_to include("\r")
  end

  def in_path(operation)
    operation["parameters"].to_a.select { |parameter| parameter["in"] == "path" && parameter["required"] == true }
                           .map { |parameter| parameter["name"] }
  end
end
