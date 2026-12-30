# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::RailsRoutesApiDocs::Schemas do
  def schemas(comment)
    reference(comment).openapi.dig("components", "schemas")
  end

  it "declares `# @schema User {id: Integer, name: String?}`, where ? means not required" do
    expect(schemas("# @schema User {id: Integer, name: String?}")).to eq(
      "User" => { "type" => "object", "required" => ["id"],
                  "properties" => { "id" => { "type" => "integer" }, "name" => { "type" => "string" } } }
    )
  end

  it "reads lists, lists of lists, dates and other schemas" do
    text = "# @schema Tag {}\n# @schema Post {tags: Array<Tag>, grid: Array<Array<Number>>, at: DateTime?}"

    expect(schemas(text)["Post"]["properties"]).to eq(
      "tags" => { "type" => "array", "items" => { "$ref" => "#/components/schemas/Tag" } },
      "grid" => { "type" => "array", "items" => { "type" => "array", "items" => { "type" => "number" } } },
      "at" => { "type" => "string", "format" => "date-time" }
    )
  end

  it "continues in the next lines" do
    expect(schemas("# @schema Tag {id: Integer,\n#   name: String}")["Tag"]["required"]).to eq(%w[id name])
  end

  it "has no components when nothing is declared" do
    expect(reference("# Shows.").openapi).not_to have_key("components")
  end

  {
    "@schema User" => "@schema needs the form Name {property: Type}",
    "@schema String {id: Integer}" => "String is a built-in type",
    "@schema User {id}" => '"id" needs the form property: Type',
    "@schema User {id: Foo}" => "unknown type Foo",
    "@schema User {id: Array<Foo>}" => "unknown type Array<Foo>",
    "@schema User {id: Array<Integer}" => "unknown type Array<Integer"
  }.each do |tag, message|
    it "warns about `#{tag}`" do
      expect(reference("# #{tag}").warnings).to match([/things_controller\.rb:2: #{Regexp.escape(message)}\z/])
    end
  end

  it "keeps the first of two different declarations, and accepts two equal ones" do
    document = reference("# @schema A {id: Integer}\n# @schema A {id: Integer}\n# @schema A {id: String}")

    expect(document.warnings).to match([/:4: A is already declared with other properties\z/])
    expect(document.openapi.dig("components", "schemas", "A", "properties", "id")).to eq("type" => "integer")
  end
end
