# frozen_string_literal: true

require "spec_helper"

RSpec.describe Trysac::RailsRoutesApiDocs::Markdown do
  it "writes the text, the parameters and the responses of an operation" do
    expect(shop.to_markdown).to include(<<~PAGE)
      ## `GET /users`

      Lists users.

      The newest user is first.

      | Parameter | In | Type | Required | Description |
      | --- | --- | --- | --- | --- |
      | `page` | query | integer | no | page number |

      | Status | Type | Description |
      | --- | --- | --- |
      | 200 | array of [User](#user) | one page of users |
    PAGE
  end

  it "ends with the schemas" do
    expect(shop.to_markdown).to end_with(<<~PAGE)
      ## User

      | Property | Type | Required |
      | --- | --- | --- |
      | `id` | integer | yes |
      | `name` | string | no |
    PAGE
  end

  it "says that an operation has no description" do
    expect(shop.to_markdown).to include("## `GET /missing`\n\nNo description.\n")
  end

  it "escapes a | inside a cell and shows formats and unknown types" do
    page = reference("# @param at [Date] one | two\n# @param other [Foo]").to_markdown

    expect(page).to include("| `at` | query | string (date) | no | one \\| two |", "| `other` | query | any | no |  |")
  end
end
