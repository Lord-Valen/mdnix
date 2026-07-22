<!--
SPDX-FileCopyrightText: 2026 Lord-Valen

SPDX-License-Identifier: CC0-1.0
-->

# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.2.0] - 2026-07-22

### Added

- `table header rows` and `align alignment content` constructors for GFM pipe tables.
  `header` is a list of cells;
  `rows` is a list of cell lists, one per row.
  A cell can carry `align ? null` for column alignment.

### Changed

- `ul`/`ol` now auto-attach a `list` or `blockquote` placed right after an item to that item's nested content,
  instead of requiring an explicit combinator.
  Nesting in the Nix source more closely mirrors nesting in the rendered markdown.
- README reference sections (Constructors, Block types, footnote mechanisms) now render as real tables instead of bullet lists,
  and Constructors/Block types were merged into one table since they listed the same set of types twice.
- README prose was trimmed to state what each construct does,
  cutting design-rationale asides that belonged in commit messages, not a reference doc.

### Removed

- `kids` combinator.
  Every actual use in this codebase attached a block flat under a top-level sibling,
  which renders identically to just writing them as separate top-level list entries;
  the one case where it would have mattered —
  attaching a non-nesting-construct child to a list item —
  has no real purpose.

## [0.1.0] - 2026-07-22

Initial release: blocks, constructors, lists, blockquotes, fragments, links, footnotes.

[Unreleased]: https://github.com/Lord-Valen/mdnix/compare/0.2.0...HEAD
[0.2.0]: https://github.com/Lord-Valen/mdnix/compare/0.1.0...0.2.0
[0.1.0]: https://github.com/Lord-Valen/mdnix/releases/tag/0.1.0
