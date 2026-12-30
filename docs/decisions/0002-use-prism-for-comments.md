# Find comments with Prism

Status: accepted (generated, pending human review)

## Context

The comment above an action holds its documentation. The file has other comments, other methods with the same name, and
strings and heredocs with lines that look like comments.

## Decision

Rails gives the file and line of the method that answers the action. Prism, the parser that comes with Ruby, gives the
comments of that file. The documentation is the block of comments that ends just above the method.

## Consequences

- There is no search by method name, so a method with the same name in another class is never taken.
- A `#` inside a string or a heredoc is not a comment.
- An action without a method, for example one with only a template, has no comment and is reported as undocumented.
- Actions defined at run time from a string have no file to read, and are reported in the same way.
