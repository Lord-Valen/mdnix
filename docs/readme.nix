# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

{ lib }:

let
  md = (import ../. { }).lib;
  inherit (md)
    h
    p
    code
    lang
    fn
    text
    fnref
    ln
    kids
    refs
    flow
    ul
    ol
    quote
    table
    align
    render
    renderWith
    ;

  # Reused twice (Constructors and Nesting sections), unlike the other
  # examples below which each appear only once and are inlined instead.
  nestingExample = [ (kids [ (p "One per machine.") ] (h 2 "Hosts")) ];

  # Doc-local sugar for the repeated "show the markdown output of these
  # blocks" demo pattern. Not exported from mdnix.lib — this is about
  # cutting repetition in this file, not part of the library's API.
  mdOut = blocks: lang "markdown" (code (render blocks));
  mdOutWith = config: blocks: lang "markdown" (code (renderWith config blocks));

in
[
  (h 1 "mdnix")

  (p ''
    Markdown as typed Nix data.
    A document is a list of tagged block attrsets;
    `render` turns that list into markdown text.
  '')

  (p ''
    No hand-built strings, no heredoc surgery for things like footnote placement.
    The block *is* the data,
    and the renderer is the only place that knows markdown syntax.
  '')

  (h 2 "Usage")

  (lang "nix" (code ''
    let
      mdnix = import ./.;
    in
    mdnix.lib.render [
      { type = "heading"; level = 2; text = "Hosts"; }
      { type = "paragraph"; text = "One per machine."; }
    ]
  ''))

  (mdOut [
    (h 2 "Hosts")
    (p "One per machine.")
  ])

  (h 2 "Constructors")

  (p ''
    Raw block attrsets are the actual data shape, but typing them out in full gets heavy fast.
    `mdnix.lib` also exports a constructor per block type — same data, terser to write:
  '')

  (p ''
    - `h level text` — heading
    - `p content` — paragraph; a string is `text` as-is (a multiline string literal works directly, sembr line breaks intact); a list containing fragments becomes `children` instead (see [Fragments](#fragments))
    - `code text` — code block, no language by default (see `lang` below)
    - `fn id text` — footnote content, `text` a plain string like `p`
    - `ul items` / `ol items` — unordered/ordered list (see [Lists](#lists))
    - `quote children` — blockquote (see [Blockquotes](#blockquotes))
    - `text text` / `fnref id` / `ln text url` — three fragment types, for use inside `p` or `children` (see [Fragments](#fragments), [Links](#links))
  '')

  (p "Optional extras (`children`, `footnote`) attach through `kids`/`refs` — verbs applied to a block, not a raw attrset merge:")

  (p ''
    - `kids children block` — attaches `children` to `block`
    - `refs ids block` — attaches `footnote = ids` to `block`
  '')

  (lang "nix" (code ''
    mdnix.lib.render [
      (mdnix.lib.kids [ (mdnix.lib.p "One per machine.") ] (mdnix.lib.h 2 "Hosts"))
    ]
  ''))

  (mdOut nestingExample)

  (h 2 "Config")

  (p ''
    `render` uses defaults.
    For non-default formatting, use `renderWith config blocks` instead —
    `render = renderWith { }`.
  '')

  (p "- `lineLength` (default `null`) — word-wrap paragraph text to this width. `null` disables wrapping.")

  (lang "nix" (code ''
    mdnix.lib.renderWith { lineLength = 10; } [
      { type = "paragraph"; text = "one two three four"; }
    ]
  ''))

  (mdOutWith { lineLength = 10; } [ (p "one two three four") ])

  (p ''
    Wrapping only ever splits on word boundaries.
    A word longer than `lineLength` gets its own overlong line rather than being cut mid-word.
    It also accounts for real ancestor prefixes:
    a paragraph nested inside a list item or blockquote has its effective width reduced
    by however many characters that marker or `> ` actually consumes,
    so the wrapped *and* prefixed result still fits within `lineLength`
    (see [Lists](#lists) and [Blockquotes](#blockquotes)).
  '')

  (p ''
    If `text` already contains a line break,
    `lineLength` does nothing to it —
    not even reflowing an overlong line,
    since there's no length limit that would recover the author's intended break point.
    This is what makes `lineLength` compatible with [Semantic Line Breaks](https://sembr.org/):
    author `text` with one clause per line and those breaks are never touched,
    no matter how long a line runs.
    `lineLength` only ever applies to a paragraph with no breaks in it at all.
  '')

  (lang "nix" (code ''
    mdnix.lib.renderWith { lineLength = 40; } [
      {
        type = "paragraph";
        text = "First sentence here.\nSecond sentence, broken at the comma,\nfollows after.";
      }
    ]
  ''))

  (mdOutWith { lineLength = 40; } [
    (p ''
      First sentence here.
      Second sentence, broken at the comma,
      follows after.
    '')
  ])

  (p ''
    Sometimes a multiline string literal is just convenient authoring, not sembr —
    say, prose wrapped in an editor at some arbitrary width, with no intended meaning to the breaks.
    `flow text` collapses embedded line breaks into spaces before anything else sees the string,
    so nothing is left for `lineLength` to treat as an authored break;
    the result reflows normally, as if it had been written on one line to begin with.
  '')

  (lang "nix" (code ''
    mdnix.lib.renderWith { lineLength = 7; } [
      {
        type = "paragraph";
        text = mdnix.lib.flow '''
          one
          two
          three
          four
        ''';
      }
    ]
  ''))

  (mdOutWith { lineLength = 7; } [
    (p (flow ''
      one
      two
      three
      four
    ''))
  ])

  (p ''
    ATX headings (`## text`) are single-line by markdown syntax.
    `lineLength` never touches heading text,
    since wrapping it would produce invalid markdown.
  '')

  (h 2 "Block types")

  (p ''
    - `heading` — `{ type = "heading"; level; text; footnote ? [ ]; }`
    - `paragraph` — `{ type = "paragraph"; text; footnote ? [ ]; }`
    - `code` — `{ type = "code"; lang ? ""; text; }`
    - `footnote` — `{ type = "footnote"; id; text; }`
    - `list` — `{ type = "list"; ordered ? false; children; }` (see [Lists](#lists))
    - `blockquote` — `{ type = "blockquote"; children; }` (see [Blockquotes](#blockquotes))
    - `table` — `{ type = "table"; header; rows; }`, `header` a list of cells, `rows` a list of cell lists, one per row (see [Tables](#tables))
    - table cell — `{ text; }` or `{ children; }` like any other text-or-fragments content, plus optional `align ? null`
    - `text` (fragment) — `{ type = "text"; text; }`
    - `footnoteRef` (fragment) — `{ type = "footnoteRef"; id; }`
    - `link` (fragment) — `{ type = "link"; text; url; }`
  '')

  (h 2 "Nesting")

  (p ''
    Every block accepts an optional `children` list of blocks.
    But 1-3 spaces of leading indentation carry no meaning in CommonMark outside list items and blockquotes —
    so by default, children render *flat* underneath their parent: blank-line separated, no indentation added,
    exactly like top-level siblings.
    `children` is a grouping mechanism in the Nix source, not a visual one.
  '')

  (lang "nix" (code ''
    mdnix.lib.render [
      {
        type = "heading";
        level = 2;
        text = "Hosts";
        children = [ { type = "paragraph"; text = "One per machine."; } ];
      }
    ]
  ''))

  (mdOut nestingExample)

  (p ''
    `list` and `blockquote` (below) are the two constructs where nesting is real:
    their children do get indented or quoted, because that's what those constructs actually mean in markdown.
  '')

  (h 2 "Lists")

  (p ''
    Items are ordinary blocks — typically `p` — given to `ul` (unordered) or `ol` (ordered).
    A nested sub-list attaches to an item with the same `kids` combinator used everywhere else;
    no special item wrapper is needed.
  '')

  (lang "nix" (code ''
    mdnix.lib.render [
      {
        type = "list";
        children = [
          { type = "paragraph"; text = "desktop"; }
          { type = "paragraph"; text = "laptop"; }
        ];
      }
    ]
  ''))

  (mdOut [
    (ul [
      (p "desktop")
      (p "laptop")
    ])
  ])

  (p ''
    A list is the one place `children` actually nests visually:
    the marker width (`"- "` or `"1. "`, wider for higher numbers) is real indentation CommonMark respects,
    unlike the flat default above.
    It also eats into `lineLength`, same as any other prefix that consumes width.
  '')

  (lang "nix" (code ''
    mdnix.lib.render [
      (mdnix.lib.ul [
        (mdnix.lib.kids [
          (mdnix.lib.ul [
            (mdnix.lib.p "desktop")
            (mdnix.lib.p "laptop")
          ])
        ] (mdnix.lib.p "Hosts"))
      ])
    ]
  ''))

  (mdOut [
    (ul [
      (kids [
        (ul [
          (p "desktop")
          (p "laptop")
        ])
      ] (p "Hosts"))
    ])
  ])

  (p ''
    `ol` numbers items in order;
    wider markers (`"10. "` vs `"1. "`) indent nested content further to match.
  '')

  (lang "nix" (code ''
    mdnix.lib.render [
      {
        type = "list";
        ordered = true;
        children = [
          { type = "paragraph"; text = "first"; }
          { type = "paragraph"; text = "second"; }
          { type = "paragraph"; text = "third"; }
        ];
      }
    ]
  ''))

  (mdOut [
    (ol [
      (p "first")
      (p "second")
      (p "third")
    ])
  ])

  (lang "nix" (code ''
    mdnix.lib.render [
      (mdnix.lib.ol [
        (mdnix.lib.kids [
          (mdnix.lib.ol [
            (mdnix.lib.p "one")
            (mdnix.lib.p "two")
          ])
        ] (mdnix.lib.p "one"))
        (mdnix.lib.kids [
          (mdnix.lib.ol [
            (mdnix.lib.p "one")
            (mdnix.lib.p "two")
          ])
        ] (mdnix.lib.p "two"))
        (mdnix.lib.p "three")
      ])
    ]
  ''))

  (mdOut [
    (ol [
      (kids [
        (ol [
          (p "one")
          (p "two")
        ])
      ] (p "one"))
      (kids [
        (ol [
          (p "one")
          (p "two")
        ])
      ] (p "two"))
      (p "three")
    ])
  ])

  (h 2 "Blockquotes")

  (p ''
    `quote children` wraps a list of blocks in a blockquote.
    Every line gets a `>` — blockquotes work line-by-line in markdown, not block-by-block —
    and nested blockquotes compound: an inner one's own `> ` lands inside the outer one's.
  '')

  (lang "nix" (code ''
    mdnix.lib.render [
      {
        type = "blockquote";
        children = [
          { type = "paragraph"; text = "First."; }
          { type = "paragraph"; text = "Second."; }
        ];
      }
    ]
  ''))

  (mdOut [
    (quote [
      (p "First.")
      (p "Second.")
    ])
  ])

  (p "Nesting one blockquote's children inside another compounds the prefix:")

  (lang "nix" (code ''
    mdnix.lib.render [
      {
        type = "blockquote";
        children = [
          { type = "paragraph"; text = "Outer."; }
          {
            type = "blockquote";
            children = [ { type = "paragraph"; text = "Inner."; } ];
          }
        ];
      }
    ]
  ''))

  (mdOut [
    (quote [
      (p "Outer.")
      (quote [ (p "Inner.") ])
    ])
  ])

  (h 2 "Tables")

  (p ''
    `table header rows` builds a GFM pipe table.
    `header` is a list of cells.
    `rows` is a list of cell lists, one per row.
    Cells are text-or-fragments like any other block content, so a link or footnote reference can land inside one.
    `align "left"/"center"/"right" content` attaches column alignment to a header cell;
    a cell can also be written directly as `{ text; align ? null; }`.
  '')

  (lang "nix" (code ''
    mdnix.lib.table
      [ (mdnix.lib.align "left" "Name") { text = "Age"; align = "right"; } ]
      [
        [ "Alice" "30" ]
        [ "Bob" "25" ]
      ]
  ''))

  (mdOut [
    (table
      [
        (align "left" "Name")
        {
          text = "Age";
          align = "right";
        }
      ]
      [
        [
          "Alice"
          "30"
        ]
        [
          "Bob"
          "25"
        ]
      ]
    )
  ])

  (h 2 "Fragments")

  (p ''
    `children` isn't only for nesting a block *below* its parent.
    A child tagged `text` or `footnoteRef` is a **fragment**:
    instead of stacking underneath as its own indented block,
    it's concatenated inline to build its parent's own text.
    Fragment and structural children coexist freely in the same `children` list,
    told apart purely by type tag —
    the same way a `footnote` block living in `children` is content, not a nested sub-block.
  '')

  (p ''
    A block with an explicit `text` uses it as-is (the common case);
    a block with no `text` derives it from its fragment children instead.
    This is what lets a footnote reference land after one specific word,
    rather than only at the end of a block.
  '')

  (p ''
    The `p` constructor auto-detects which shape you mean:
    a string builds `text`;
    a list containing fragments builds `children` instead.
  '')

  (lang "nix" (code ''
    mdnix.lib.render [
      {
        type = "paragraph";
        children = [
          { type = "text"; text = "One per machine."; }
          { type = "footnoteRef"; id = "naming"; }
          { type = "text"; text = " See below."; }
        ];
      }
      { type = "footnote"; id = "naming"; text = "Hostnames match room labels."; }
    ]
  ''))

  (mdOut [
    (p [
      (text "One per machine.")
      (fnref "naming")
      (text " See below.")
    ])
    (fn "naming" "Hostnames match room labels.")
  ])

  (h 2 "Links")

  (p ''
    A markdown link is inline for the same reason a footnote reference is:
    it needs to sit at an exact point inside prose, not attach to the end of a block.
    So `link` is a fragment too, not its own block type and not a literal `[text](url)` typed by hand.
  '')

  (lang "nix" (code ''
    mdnix.lib.render [
      {
        type = "paragraph";
        children = [
          { type = "text"; text = "See "; }
          {
            type = "link";
            text = "the nixtamal manpage";
            url = "https://nixtamal.toast.al/manpage/nixtamal-manifest.5/";
          }
          { type = "text"; text = " for details."; }
        ];
      }
    ]
  ''))

  (mdOut [
    (p [
      (text "See ")
      (ln "the nixtamal manpage" "https://nixtamal.toast.al/manpage/nixtamal-manifest.5/")
      (text " for details.")
    ])
  ])

  (h 2 "Footnotes")

  (p ''
    A footnote has two parts:
    its *content*, declared once as a `footnote` block,
    and its *references* —
    the `[^id]` markers pointing at that content from wherever it's discussed.
    Both are structural, not hand-typed text,
    so a reference is always data you can transform (map over it, rename ids, check a document for orphans)
    instead of a substring buried in prose:
  '')

  (p ''
    - `footnote = [ id ... ]` on a `heading` or `paragraph` appends the marker(s) after that block's whole text — the common case, no fragments needed.
    - a `footnoteRef` fragment (see [Fragments](#fragments)) places a single marker at an exact point inside a block's text.
  '')

  (p ''
    `footnote` *blocks* (the content) can appear anywhere in the tree,
    at any depth.
    They never render in place —
    instead they're collected, deduped by `id` (first occurrence wins),
    and appended at the end of the document
    in the order they're first *referenced* — not declaration order, not alphabetical by id.
    A footnote declared but never referenced still renders,
    appended after every referenced one in declaration order,
    since there's no reference order to place it by.
  '')

  (lang "nix" (code ''
    mdnix.lib.render [
      {
        type = "heading";
        level = 2;
        text = "Hosts";
        footnote = [ "naming" ];
        children = [ { type = "paragraph"; text = "One per machine."; } ];
      }
      { type = "footnote"; id = "naming"; text = "Hostnames match room labels."; }
    ]
  ''))

  (mdOut [
    (kids [ (p "One per machine.") ] (refs [ "naming" ] (h 2 "Hosts")))
    (fn "naming" "Hostnames match room labels.")
  ])

  (p "\"b\" is declared first here, but referenced second — it renders second:")

  (lang "nix" (code ''
    mdnix.lib.render [
      { type = "footnote"; id = "b"; text = "Second."; }
      { type = "footnote"; id = "a"; text = "First."; }
      { type = "paragraph"; text = "Body."; footnote = [ "a" "b" ]; }
    ]
  ''))

  (mdOut [
    (fn "b" "Second.")
    (fn "a" "First.")
    (refs [ "a" "b" ] (p "Body."))
  ])

  (h 2 "Project layout")

  (p ''
    No flakes.
    Inputs are pinned with [nixtamal](https://nixtamal.toast.al/) (`nix/tamal/`)
    and resolved with [with-inputs](https://github.com/denful/with-inputs) (`with-inputs.nix`, `follows.nix`),
    giving flake-style `inputs.foo.lib` ergonomics without a flake lock.
    `outputs.nix` builds the actual library;
    `default.nix` ties inputs to outputs.
  '')

  (p ''
    This file is generated, not hand-edited:
    `docs/readme.nix` is its actual source, as mdnix's own typed blocks built with mdnix's own constructors,
    and `docs/generate.nix` renders it through mdnix's own `render` — dogfooding the library to document itself.
    Regenerate after editing `docs/readme.nix` with:
  '')

  (code "nix eval --impure --raw -f docs/run.nix > README.md")

  (h 2 "Testing")

  (code "nix eval --impure --json -f tests/run.nix")

  (p ''
    Tests use `lib.debug.runTests` —
    pure eval-time `expr`/`expected` pairs, no build required.
    An empty list back means every test passed.
  '')
]
