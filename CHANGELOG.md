# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- `Trysac::RailsRoutesApiDocs.generate`: a `Document` from the routes and the comments above the actions.
- The Rake task `api_docs:generate`, which writes `openapi.json` and `API.md`.
- The tags `@param`, `@response` and `@schema`, with warnings that name the file and the line.
- The strict mode, which fails when an action has no description.
