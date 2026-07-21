# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

{
  lib,
  render,
  renderWith,
}:

lib.debug.runTests {

  testHeading = {
    expr = render [
      {
        type = "heading";
        level = 2;
        text = "Hosts";
      }
    ];
    expected = "## Hosts";
  };

  testParagraph = {
    expr = render [
      {
        type = "paragraph";
        text = "The set of NixOS hosts is fixed.";
      }
    ];
    expected = "The set of NixOS hosts is fixed.";
  };

  testCode = {
    expr = render [
      {
        type = "code";
        lang = "bash";
        text = "nh os switch -f ./system.nix";
      }
    ];
    expected = ''
      ```bash
      nh os switch -f ./system.nix
      ```'';
  };

  testCodeNoLang = {
    expr = render [
      {
        type = "code";
        text = "plain text";
      }
    ];
    expected = ''
      ```
      plain text
      ```'';
  };

  testBlocksSeparatedByBlankLine = {
    expr = render [
      {
        type = "heading";
        level = 1;
        text = "Title";
      }
      {
        type = "paragraph";
        text = "Body.";
      }
    ];
    expected = ''
      # Title

      Body.'';
  };

  testFootnoteCollectedAtEnd = {
    expr = render [
      {
        type = "paragraph";
        text = "See note.[^a]";
      }
      {
        type = "footnote";
        id = "a";
        text = "Written at midnight.";
      }
    ];
    expected = ''
      See note.[^a]

      [^a]: Written at midnight.'';
  };

  testFootnotesDedupedById = {
    expr = render [
      {
        type = "footnote";
        id = "a";
        text = "First.";
      }
      {
        type = "paragraph";
        text = "Body.";
      }
      {
        type = "footnote";
        id = "a";
        text = "First.";
      }
    ];
    expected = ''
      Body.

      [^a]: First.'';
  };

  # children is a grouping mechanism in the Nix source, not a visual
  # nesting one: 1-3 spaces of leading indentation carry no meaning in
  # CommonMark outside list items and blockquotes, so a heading's or
  # paragraph's children render flat — blank-line separated, same as
  # any other sibling block, with no indentation added.
  testNestedChildIsFlat = {
    expr = render [
      {
        type = "heading";
        level = 2;
        text = "Hosts";
        children = [
          {
            type = "paragraph";
            text = "One per machine.";
          }
        ];
      }
    ];
    expected = ''
      ## Hosts

      One per machine.'';
  };

  testNestingIsRecursive = {
    expr = render [
      {
        type = "paragraph";
        text = "Top.";
        children = [
          {
            type = "paragraph";
            text = "Mid.";
            children = [
              {
                type = "paragraph";
                text = "Bottom.";
              }
            ];
          }
        ];
      }
    ];
    expected = ''
      Top.

      Mid.

      Bottom.'';
  };

  # A literal "[^id]" typed into text isn't a structural reference (the
  # footnote field and footnoteRef fragment are), so neither footnote
  # here has one. With no reference order to place them by, they fall
  # back to declaration order — not alphabetical, not the substring's
  # visual order in the hand-typed text.
  testUnreferencedFootnotesFallBackToDeclarationOrder = {
    expr = render [
      {
        type = "footnote";
        id = "b";
        text = "Second.";
      }
      {
        type = "paragraph";
        text = "Body.[^b][^a]";
      }
      {
        type = "footnote";
        id = "a";
        text = "First.";
      }
    ];
    expected = ''
      Body.[^b][^a]

      [^b]: Second.

      [^a]: First.'';
  };

  # The real feature: footnotes render in the order they're first
  # referenced — via the footnote field or a footnoteRef fragment — not
  # declaration order and not alphabetical by id. Here "b" is declared
  # first but referenced second, so it must render second.
  testFootnotesOrderedByFirstReference = {
    expr = render [
      {
        type = "footnote";
        id = "b";
        text = "Second.";
      }
      {
        type = "footnote";
        id = "a";
        text = "First.";
      }
      {
        type = "paragraph";
        text = "Body.";
        footnote = [
          "a"
          "b"
        ];
      }
    ];
    expected = ''
      Body.[^a][^b]

      [^a]: First.

      [^b]: Second.'';
  };

  # A footnote declared but never referenced anywhere still renders —
  # appended after every referenced one, since there's no reference
  # order to place it by.
  testUnreferencedDeclaredFootnoteStillRendersAfterReferencedOnes = {
    expr = render [
      {
        type = "footnote";
        id = "orphan";
        text = "Never referenced.";
      }
      {
        type = "paragraph";
        text = "Body.";
        footnote = [ "used" ];
      }
      {
        type = "footnote";
        id = "used";
        text = "Referenced.";
      }
    ];
    expected = ''
      Body.[^used]

      [^used]: Referenced.

      [^orphan]: Never referenced.'';
  };

  testFootnoteFromNestedChildIsCollectedAtEnd = {
    expr = render [
      {
        type = "paragraph";
        text = "Top.[^a]";
        children = [
          {
            type = "footnote";
            id = "a";
            text = "Deep note.";
          }
        ];
      }
    ];
    expected = ''
      Top.[^a]

      [^a]: Deep note.'';
  };

  # A footnote's own content is text-or-fragments, same as heading/
  # paragraph: a link can sit at an exact point inside a footnote body.
  testFootnoteContentRendersFromFragments = {
    expr = render [
      {
        type = "paragraph";
        text = "Body.";
        footnote = [ "a" ];
      }
      {
        type = "footnote";
        id = "a";
        children = [
          {
            type = "text";
            text = "See ";
          }
          {
            type = "link";
            text = "nixtamal";
            url = "https://nixtamal.toast.al/";
          }
          {
            type = "text";
            text = ".";
          }
        ];
      }
    ];
    expected = ''
      Body.[^a]

      [^a]: See [nixtamal](https://nixtamal.toast.al/).'';
  };

  testParagraphWordWrap = {
    expr = renderWith { lineLength = 10; } [
      {
        type = "paragraph";
        text = "one two three four";
      }
    ];
    expected = ''
      one two
      three four'';
  };

  # ATX headings are single-line by markdown syntax; wrapping them would
  # produce invalid markdown, so lineLength must not touch heading text.
  testHeadingIsNeverWrapped = {
    expr = renderWith { lineLength = 10; } [
      {
        type = "heading";
        level = 1;
        text = "one two three four";
      }
    ];
    expected = "# one two three four";
  };

  # Authors may already hard-break text at semantic (sembr-style)
  # boundaries. lineLength must never merge or reflow those lines,
  # regardless of how long any one of them is.
  testExistingLineBreaksArePreserved = {
    expr = renderWith { lineLength = 40; } [
      {
        type = "paragraph";
        text = "First sentence here.\nSecond sentence, broken at the comma,\nfollows after.";
      }
    ];
    expected = ''
      First sentence here.
      Second sentence, broken at the comma,
      follows after.'';
  };

  # sembr breaks at clause boundaries, not at a length limit — reflowing
  # an overlong authored line would still pick an unintended break point.
  # Any paragraph with an existing line break is left fully alone.
  testOverlongExistingLineIsNotWrapped = {
    expr = renderWith { lineLength = 10; } [
      {
        type = "paragraph";
        text = "short\nthis one is much too long to fit";
      }
    ];
    expected = ''
      short
      this one is much too long to fit'';
  };

  # `footnote = [ id ]` is the structural reference: the marker is
  # generated, not hand-typed, so ids are transformable data instead of
  # a substring embedded in prose.
  testFootnoteFieldAppendsMarker = {
    expr = render [
      {
        type = "paragraph";
        text = "See note.";
        footnote = [ "a" ];
      }
      {
        type = "footnote";
        id = "a";
        text = "Written at midnight.";
      }
    ];
    expected = ''
      See note.[^a]

      [^a]: Written at midnight.'';
  };

  # A footnote's content wraps like a paragraph, with "[^id]: " eating
  # into the available width the same way a list marker does — and
  # continuation lines indent to align under the prefix, same as a
  # list item's continuation lines align under its marker.
  testFootnoteContentWrapsAndIndentsContinuationLines = {
    expr = renderWith { lineLength = 20; } [
      {
        type = "paragraph";
        text = "Body.";
        footnote = [ "a" ];
      }
      {
        type = "footnote";
        id = "a";
        text = "one two three four five six";
      }
    ];
    expected = ''
      Body.[^a]

      [^a]: one two three
            four five six'';
  };

  testFootnoteFieldMultipleIds = {
    expr = render [
      {
        type = "paragraph";
        text = "See note.";
        footnote = [
          "a"
          "b"
        ];
      }
      {
        type = "footnote";
        id = "a";
        text = "First.";
      }
      {
        type = "footnote";
        id = "b";
        text = "Second.";
      }
    ];
    expected = ''
      See note.[^a][^b]

      [^a]: First.

      [^b]: Second.'';
  };

  testFootnoteFieldOnHeading = {
    expr = render [
      {
        type = "heading";
        level = 1;
        text = "Hosts";
        footnote = [ "a" ];
      }
      {
        type = "footnote";
        id = "a";
        text = "Note.";
      }
    ];
    expected = ''
      # Hosts[^a]

      [^a]: Note.'';
  };

  # Appending a marker inside a fenced code block would corrupt the code,
  # so the footnote field is a no-op there.
  testFootnoteFieldIgnoredOnCode = {
    expr = render [
      {
        type = "code";
        text = "echo hi";
        footnote = [ "a" ];
      }
      {
        type = "footnote";
        id = "a";
        text = "Note.";
      }
    ];
    expected = ''
      ```
      echo hi
      ```

      [^a]: Note.'';
  };

  # Fragments (type = "text" | "footnoteRef") are children like any other
  # block, distinguished purely by type tag: instead of nesting below as
  # a structural sub-block, they're concatenated inline to form the
  # parent's own text. This is how a footnote reference lands after a
  # specific word instead of only at the end of a block.
  testFragmentChildrenRenderInline = {
    expr = render [
      {
        type = "paragraph";
        children = [
          {
            type = "text";
            text = "One per machine.";
          }
          {
            type = "footnoteRef";
            id = "naming";
          }
          {
            type = "text";
            text = " See below.";
          }
        ];
      }
      {
        type = "footnote";
        id = "naming";
        text = "Hostnames match room labels.";
      }
    ];
    expected = ''
      One per machine.[^naming] See below.

      [^naming]: Hostnames match room labels.'';
  };

  # footnoteRef fragments count as references too, ordered by where
  # they appear inline — "b" is declared first but referenced second.
  testFootnoteRefFragmentsOrderByAppearance = {
    expr = render [
      {
        type = "footnote";
        id = "b";
        text = "Second.";
      }
      {
        type = "footnote";
        id = "a";
        text = "First.";
      }
      {
        type = "paragraph";
        children = [
          {
            type = "text";
            text = "Body.";
          }
          {
            type = "footnoteRef";
            id = "a";
          }
          {
            type = "footnoteRef";
            id = "b";
          }
        ];
      }
    ];
    expected = ''
      Body.[^a][^b]

      [^a]: First.

      [^b]: Second.'';
  };

  testFragmentChildrenOnHeading = {
    expr = render [
      {
        type = "heading";
        level = 1;
        children = [
          {
            type = "text";
            text = "Hosts";
          }
          {
            type = "footnoteRef";
            id = "a";
          }
        ];
      }
      {
        type = "footnote";
        id = "a";
        text = "Note.";
      }
    ];
    expected = ''
      # Hosts[^a]

      [^a]: Note.'';
  };

  # Fragment children and structural children coexist in the same
  # `children` list, told apart only by type: fragments feed the
  # parent's own text; everything else still nests below as usual.
  testFragmentAndStructuralChildrenCoexist = {
    expr = render [
      {
        type = "heading";
        level = 2;
        children = [
          {
            type = "text";
            text = "Ho";
          }
          {
            type = "text";
            text = "sts";
          }
          {
            type = "paragraph";
            text = "One per machine.";
          }
        ];
      }
    ];
    expected = ''
      ## Hosts

      One per machine.'';
  };

  # A link is inline like a footnote reference — it needs to sit at an
  # exact point inside prose, so it's a fragment, not its own block or a
  # literal "[text](url)" substring typed by hand.
  testLinkFragmentRendersInline = {
    expr = render [
      {
        type = "paragraph";
        children = [
          {
            type = "text";
            text = "See ";
          }
          {
            type = "link";
            text = "the nixtamal manpage";
            url = "https://nixtamal.toast.al/manpage/nixtamal-manifest.5/";
          }
          {
            type = "text";
            text = " for details.";
          }
        ];
      }
    ];
    expected = "See [the nixtamal manpage](https://nixtamal.toast.al/manpage/nixtamal-manifest.5/) for details.";
  };

  # A link fragment's rendered form ("[text](url)") contains spaces of
  # its own (in the link text) that must never become a wrap point —
  # wrapping only ever splits at spaces that were real word boundaries
  # in the original fragment list, not at spaces baked into one
  # fragment's own rendered syntax.
  testWrappingNeverSplitsInsideALinkFragment = {
    expr = renderWith { lineLength = 20; } [
      {
        type = "paragraph";
        children = [
          {
            type = "text";
            text = "See the ";
          }
          {
            type = "link";
            text = "nixtamal manpage";
            url = "https://nixtamal.toast.al/manpage/nixtamal-manifest.5/";
          }
          {
            type = "text";
            text = " for details.";
          }
        ];
      }
    ];
    expected = ''
      See the
      [nixtamal manpage](https://nixtamal.toast.al/manpage/nixtamal-manifest.5/)
      for details.'';
  };

  testUnboundedWordDoesNotSplit = {
    expr = renderWith { lineLength = 4; } [
      {
        type = "paragraph";
        text = "short reallylongword hi";
      }
    ];
    expected = ''
      short
      reallylongword
      hi'';
  };

}
