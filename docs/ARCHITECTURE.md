# Architecture

## Flow

`Trysac::RailsRoutesApiDocs.generate` reads the route set of the application, finds the comment above the method of
each action, and returns a `Document`. The task `api_docs:generate` writes that document.

## Files

All of them are in `lib/trysac/rails_routes_api_docs/`.

| File | Part |
|---|---|
| `route_table.rb` | `RouteTable`: the routes that reach an action, as OpenAPI paths and methods |
| `controller_sources.rb` | `ControllerSources`: the file and line of the method that answers an action |
| `source_comments.rb` | `SourceComments`: the comments of a file, read with Prism |
| `action_comment.rb` | `ActionComment`: the text and the tags of one comment |
| `types.rb`, `schemas.rb` | `Types` and `Schemas`: JSON Schemas from the types of the tags and from `@schema` |
| `operation.rb` | `Operation`: the OpenAPI operation of one path and method |
| `generator.rb` | `Generator`: joins the parts into a `Document` |
| `document.rb`, `markdown.rb` | `Document` and `Markdown`: the result, as a hash, JSON, Markdown or files |
| `warnings.rb` | `Warnings`: the problems found, with file and line |
| `config.rb`, `errors.rb`, `railtie.rb` | The settings, the error of the strict mode and the Rake task |

## Design decisions

- Rails says which method answers an action (`instance_method(...).source_location`), so inherited actions and concerns
  work. Prism only finds the comments: see [ADR 0002](decisions/0002-use-prism-for-comments.md).
- The document is built once, as a hash with string keys. JSON and Markdown are two views of it.
- Problems never stop the generation. They are collected and shown together; the strict mode looks at them at the end.
- An unknown type gives no schema. A guess would look like documentation that somebody wrote.
- Optional segments become separate paths, because an OpenAPI path parameter is always required.
