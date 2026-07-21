# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

{
  lib,
  md,
  render,
  renderWith,
}:

lib.debug.runTests {

  # Every line is quoted, including the blank line between blocks —
  # blockquotes work line-by-line in markdown, not block-by-block.
  testBlockquoteQuotesEveryLine = {
    expr = render [
      {
        type = "blockquote";
        children = [
          {
            type = "paragraph";
            text = "First.";
          }
          {
            type = "paragraph";
            text = "Second.";
          }
        ];
      }
    ];
    expected = "> First.\n>\n> Second.";
  };

  # A blank separator line stays a bare ">" — no trailing space.
  testBlockquoteBlankLineHasNoTrailingSpace = {
    expr = render [
      {
        type = "blockquote";
        children = [
          {
            type = "paragraph";
            text = "First.";
          }
          {
            type = "paragraph";
            text = "Second.";
          }
        ];
      }
    ];
    expected = "> First.\n>\n> Second.";
  };

  # Nested blockquotes compound: an inner blockquote's own "> " lands
  # inside the outer one's, same recursive structure as nested lists.
  testNestedBlockquoteCompoundsPrefix = {
    expr = render [
      {
        type = "blockquote";
        children = [
          {
            type = "paragraph";
            text = "Outer.";
          }
          {
            type = "blockquote";
            children = [
              {
                type = "paragraph";
                text = "Inner.";
              }
            ];
          }
        ];
      }
    ];
    expected = "> Outer.\n> > Inner.";
  };

  # "> " eats 2 characters of width, same as any other ancestor prefix.
  testBlockquoteWrappingAccountsForPrefixWidth = {
    expr = renderWith { lineLength = 10; } [
      {
        type = "blockquote";
        children = [
          {
            type = "paragraph";
            text = "one two three four";
          }
        ];
      }
    ];
    expected = "> one two\n> three\n> four";
  };

  testQuoteConstructsBlockquote = {
    expr = md.quote [
      (md.p "First.")
      (md.p "Second.")
    ];
    expected = {
      type = "blockquote";
      children = [
        (md.p "First.")
        (md.p "Second.")
      ];
    };
  };

}
