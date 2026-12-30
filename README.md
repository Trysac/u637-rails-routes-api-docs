# rails-routes-api-docs

Writes an OpenAPI 3.1 document and a Markdown page from the routes of a Rails application and the comments above
its controller actions. The routes say which paths exist, so the reference cannot list one that does not, and it
names every action that nobody has described.

It reads the application in memory and writes two files. It opens no network connection.

## Installation

The gem is not on RubyGems. Add it to the `Gemfile` from the repository, with Ruby 4.0 or later:

```ruby
# Gemfile
gem "u637-rails-routes-api-docs",
    git: "https://github.com/Trysac/u637-rails-routes-api-docs",
    require: "trysac/rails_routes_api_docs"
```

Then run `bundle install`.

## Usage

Write a comment above each action:

```ruby
# app/controllers/users_controller.rb
class UsersController < ApplicationController
  # @schema User {id: Integer, name: String?}

  # Lists users.
  #
  # The newest user comes first.
  #
  # @param page [Integer] page number
  # @response 200 [Array<User>] one page of users
  def index
    render json: []
  end

  # Returns one user.
  # @response 200 [User] the user
  # @response 404 not found
  def show
    head :not_found
  end

  def destroy
    head :no_content
  end
end
```

Change the defaults if you need to:

```ruby
# config/initializers/api_docs.rb
Trysac::RailsRoutesApiDocs.configure do |config|
  config.info_title = "Shop API"
  config.info_version = "2.1"
  config.server_url = "https://api.example.com"
end
```

Run the task:

```bash
bundle exec rake api_docs:generate
```

With `resources :users, only: [:index, :show, :destroy]` in the routes, it writes `doc/openapi.json` and
`doc/API.md`, and it shows in the error output what is missing:

```text
undocumented: users#destroy
```

The same document is available in Ruby:

```ruby
# reference.rb
document = Trysac::RailsRoutesApiDocs.generate

puts document.openapi["paths"].keys
puts document.undocumented
puts document.warnings
File.write("reference.json", document.to_json)
File.write("reference.md", document.to_markdown)
```

It prints:

```text
/users
/users/{id}
users#destroy
```

## Comments

| Comment | Result |
|---|---|
| Text | The first paragraph is the `summary`, the others are the `description` |
| `@param page [Integer] page number` | A query parameter, or the details of a path parameter with that name |
| `@response 200 [User] the user` | A response with a JSON body |
| `@response 404 not found` | A response without a body |
| `@schema User {id: Integer, name: String?}` | A schema that any controller can name; `?` marks a property that may be absent |

- A tag continues on the next line when that line has two more spaces.
- The types are `Integer`, `Number`, `Float`, `String`, `Boolean`, `Object`, `Date`, `DateTime`, `Array<...>` and the
  names declared with `@schema`.
- `@schema` can be anywhere in the file of a controller that has a route.
- An unknown type, an unknown tag or a tag that is not well written gives a warning with its file and line. The rest
  of the document is still written, and nothing is guessed.
- A comment is also found when the action is inherited or comes from a concern.

## Routes

- Path parameters are always `required`, and `(.:format)` is left out.
- An optional segment gives two paths: `reports(/:year)` becomes `/reports` and `/reports/{year}`.
- Redirects, mounted engines, other Rack applications and the routes of Rails itself are left out.

## Rules of the document

- `openapi` is `3.1.0`.
- Every path starts with `/`.
- Every `$ref` names a schema that exists.
- Every `operationId` is unique.
- Two runs over the same application write the same bytes.

## Configuration

| Setting | Default | Use |
|---|---|---|
| `strict` | `false` | With `true`, an action with no description ends the task with code `1` and nothing is written |
| `output_dir` | `"doc"` | The folder of the two files, relative to the root of the application |
| `info_title` | `"API reference"` | The title of the document |
| `info_version` | `"1.0"` | The version of your API |
| `info_description` | none | The text under the title |
| `server_url` | none | The address of the API |

In Ruby, `generate(strict: true)` raises `Trysac::RailsRoutesApiDocs::UndocumentedActionError`, which lists every
undocumented action.

## Limits

It does not read serializers, guess types from the code, serve a web page or describe authentication.

## How to verify

```bash
bundle install
bundle exec rspec
ruby scripts/check.rb
```

The specs load a real Rails application, and one of them runs the examples of this page as they are written. The last
command also runs the style, security and documentation checks.

## License

[MIT](LICENSE).
