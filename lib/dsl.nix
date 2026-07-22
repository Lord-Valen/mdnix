# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

{ lib }:

let
  # Trimmed so it doesn't matter whether the author glues the closing
  # '' to the last line or puts it on its own line.
  joinLines = text: lib.trim (if lib.isList text then lib.concatStringsSep "\n" text else text);

  # A list of fragments becomes `children` instead of `text`,
  # so a footnote reference or link can land inline.
  textOrFragments =
    extra: content:
    extra
    // (
      if lib.isList content && lib.any lib.isAttrs content then
        { children = content; }
      else
        { text = joinLines content; }
    );

  # A table cell is text-or-fragments like any other block content, just
  # without a `type` tag. An already-built cell (a hand-written attrset,
  # e.g. `{ text = "Age"; align = "right"; }`) passes through unchanged;
  # anything else is raw content that still needs wrapping.
  toCell = content: if lib.isAttrs content then content else textOrFragments { } content;

  # A nesting construct (list or blockquote — the two block types that
  # actually indent, per lib/render/blocks.nix's isNestingConstruct)
  # right after an item is that item's nested content, not a new
  # sibling item — nesting in the Nix source mirrors nesting in the
  # rendered markdown. A leading one has no preceding item to attach
  # to, so it falls back to being its own item.
  isNestingConstruct = item: item.type or null == "list" || item.type or null == "blockquote";
  attachNestedConstructs =
    items:
    lib.foldl' (
      acc: item:
      if isNestingConstruct item && acc != [ ] then
        let
          init = lib.init acc;
          last = lib.last acc;
        in
        init ++ [ (last // { children = (last.children or [ ]) ++ [ item ]; }) ]
      else
        acc ++ [ item ]
    ) [ ] items;
in
rec {
  # Escape hatch to stop preserving newlines in a multiline string.
  flow =
    text:
    lib.concatStringsSep " " (
      lib.filter (line: line != "") (map lib.trim (lib.splitString "\n" (lib.trim text)))
    );

  text = text: {
    type = "text";
    inherit text;
  };

  h =
    level: content:
    textOrFragments {
      type = "heading";
      inherit level;
    } content;
  p = content: textOrFragments { type = "paragraph"; } content;
  fn =
    id: content:
    (p content)
    // {
      type = "footnote";
      inherit id;
    };

  ln = text: url: {
    type = "link";
    inherit text url;
  };
  fnref = id: {
    type = "footnoteRef";
    inherit id;
  };

  code = text: {
    type = "code";
    text = joinLines text;
  };
  quote = children: {
    type = "blockquote";
    inherit children;
  };
  ul = items: {
    type = "list";
    children = attachNestedConstructs items;
  };
  ol = items: {
    type = "list";
    ordered = true;
    children = attachNestedConstructs items;
  };
  table = header: rows: {
    type = "table";
    header = map toCell header;
    rows = map (row: map toCell row) rows;
  };

  # Attach optional extras by name instead of exposing `//` at the call site.
  # Extras come first, block last: pipe-friendly (`block |> kids [...]`).
  kids = children: block: block // { inherit children; };
  refs = ids: block: block // { footnote = ids; };
  lang = language: block: block // { lang = language; };
  loose = block: block // { tight = false; };
  align = alignment: content: (toCell content) // { align = alignment; };
}
