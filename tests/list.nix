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

  testUnorderedListRendersWithDashMarker = {
    expr = render [
      {
        type = "list";
        children = [
          {
            type = "paragraph";
            text = "desktop";
          }
          {
            type = "paragraph";
            text = "laptop";
          }
        ];
      }
    ];
    expected = "- desktop\n- laptop";
  };

  testOrderedListRendersWithNumberMarkers = {
    expr = render [
      {
        type = "list";
        ordered = true;
        children = [
          {
            type = "paragraph";
            text = "first";
          }
          {
            type = "paragraph";
            text = "second";
          }
          {
            type = "paragraph";
            text = "third";
          }
        ];
      }
    ];
    expected = "1. first\n2. second\n3. third";
  };

  # A list is the one place children actually nests visually: the marker
  # width is real indentation CommonMark respects for continuation
  # lines, unlike the flat default for headings/paragraphs. No blank
  # line is needed before the nested list — a list is unambiguously a
  # new block the moment its marker appears, so inserting one would
  # only make the list unnecessarily "loose".
  testNestedListIndentedByMarkerWidth = {
    expr = render [
      {
        type = "list";
        children = [
          {
            type = "paragraph";
            text = "Hosts";
            children = [
              {
                type = "list";
                children = [
                  {
                    type = "paragraph";
                    text = "desktop";
                  }
                  {
                    type = "paragraph";
                    text = "laptop";
                  }
                ];
              }
            ];
          }
        ];
      }
    ];
    expected = "- Hosts\n  - desktop\n  - laptop";
  };

  # Ordered markers are wider than "- ", so nested content indents
  # further to match.
  testOrderedNestedListIndentedByMarkerWidth = {
    expr = render [
      {
        type = "list";
        ordered = true;
        children = [
          {
            type = "paragraph";
            text = "Hosts";
            children = [
              {
                type = "list";
                children = [
                  {
                    type = "paragraph";
                    text = "desktop";
                  }
                ];
              }
            ];
          }
        ];
      }
    ];
    expected = "1. Hosts\n   - desktop";
  };

  # Outer numbering must keep counting 1, 2, 3 across sibling items
  # regardless of which ones carry a nested sub-list, and each nested
  # ol restarts its own count at 1 independently of the outer list and
  # of any other nested list — nesting must not perturb either counter.
  testNestedOrderedListsEachRestartNumbering = {
    expr = render [
      {
        type = "list";
        ordered = true;
        children = [
          {
            type = "paragraph";
            text = "one";
            children = [
              {
                type = "list";
                ordered = true;
                children = [
                  {
                    type = "paragraph";
                    text = "one";
                  }
                  {
                    type = "paragraph";
                    text = "two";
                  }
                ];
              }
            ];
          }
          {
            type = "paragraph";
            text = "two";
            children = [
              {
                type = "list";
                ordered = true;
                children = [
                  {
                    type = "paragraph";
                    text = "one";
                  }
                  {
                    type = "paragraph";
                    text = "two";
                  }
                ];
              }
            ];
          }
          {
            type = "paragraph";
            text = "three";
          }
        ];
      }
    ];
    expected = ''
      1. one
         1. one
         2. two
      2. two
         1. one
         2. two
      3. three'';
  };

  # An item's marker eats into its available width, same as any other
  # ancestor prefix — verified against real wrapping output, not
  # hand-derived.
  testListItemWrappingAccountsForMarkerWidth = {
    expr = renderWith { lineLength = 10; } [
      {
        type = "list";
        children = [
          {
            type = "paragraph";
            text = "one two three four";
          }
        ];
      }
    ];
    expected = "- one two\n  three\n  four";
  };

  # Per CommonMark, a list is loose if its items are separated by blank
  # lines (tight otherwise) — loose-list paragraphs render wrapped in
  # <p> downstream, tight ones don't. mdnix defaults to tight (existing
  # tests above, since a list is a nesting construct); `tight = false`
  # opts a specific list into blank-line separation between its items.
  testLooseListSeparatesItemsWithBlankLine = {
    expr = render [
      {
        type = "list";
        tight = false;
        children = [
          {
            type = "paragraph";
            text = "desktop";
          }
          {
            type = "paragraph";
            text = "laptop";
          }
        ];
      }
    ];
    expected = ''
      - desktop

      - laptop'';
  };

  # `tight` isn't list-only bookkeeping — it's the same mechanism
  # separatorFor uses to decide the gap before ANY block relative to
  # its preceding sibling. A list defaults tight there too (no blank
  # line needed before its marker), matching the item-separator default
  # above; `tight = false` overrides both at once, from the same field.
  testLooseListAlsoGetsBlankLineBeforeItAsASibling = {
    expr = render [
      {
        type = "paragraph";
        text = "Intro.";
      }
      {
        type = "list";
        tight = false;
        children = [
          {
            type = "paragraph";
            text = "one";
          }
        ];
      }
    ];
    expected = ''
      Intro.

      - one'';
  };

  # A blockquote is a nesting construct too — same default-tight,
  # override-to-loose mechanism applies to the gap before it.
  testLooseBlockquoteGetsBlankLineBeforeItAsASibling = {
    expr = render [
      {
        type = "paragraph";
        text = "Intro.";
      }
      {
        type = "blockquote";
        tight = false;
        children = [
          {
            type = "paragraph";
            text = "Quoted.";
          }
        ];
      }
    ];
    expected = ''
      Intro.

      > Quoted.'';
  };

  testUlConstructsUnorderedList = {
    expr = md.ul [
      (md.p "desktop")
      (md.p "laptop")
    ];
    expected = {
      type = "list";
      children = [
        (md.p "desktop")
        (md.p "laptop")
      ];
    };
  };

  testOlConstructsOrderedList = {
    expr = md.ol [
      (md.p "first")
      (md.p "second")
    ];
    expected = {
      type = "list";
      ordered = true;
      children = [
        (md.p "first")
        (md.p "second")
      ];
    };
  };

  testLooseConstructsLooseList = {
    expr = md.loose (
      md.ul [
        (md.p "desktop")
        (md.p "laptop")
      ]
    );
    expected = {
      type = "list";
      tight = false;
      children = [
        (md.p "desktop")
        (md.p "laptop")
      ];
    };
  };

  # A blockquote is a nesting construct too — same auto-attach applies,
  # not just to lists.
  testUlAutoAttachesTrailingBlockquoteToPrecedingItem = {
    expr = render [
      (md.ul [
        (md.p "Note")
        (md.quote [ (md.p "Quoted.") ])
      ])
    ];
    expected = "- Note\n  > Quoted.";
  };

  # A list appearing right after an item in
  # the items array is that item's nested sub-list, not a new sibling
  # item — nesting in the Nix source mirrors nesting in the rendered
  # markdown, no combinator required.
  testUlAutoAttachesTrailingListToPrecedingItem = {
    expr = md.ul [
      (md.p "Hosts")
      (md.ul [
        (md.p "desktop")
        (md.p "laptop")
      ])
    ];
    expected = {
      type = "list";
      children = [
        ((md.p "Hosts")
        // {
          children = [
            (md.ul [
              (md.p "desktop")
              (md.p "laptop")
            ])
          ];
        })
      ];
    };
  };

  testUlAndAutoAttachComposeForNesting = {
    expr = render [
      (md.ul [
        (md.p "Hosts")
        (md.ul [
          (md.p "desktop")
          (md.p "laptop")
        ])
      ])
    ];
    expected = "- Hosts\n  - desktop\n  - laptop";
  };

  # Matches testNestedOrderedListsEachRestartNumbering above, but
  # written the way an author actually writes it: sub-lists placed
  # directly after the item they belong to, no wrapper call.
  testOlAutoAttachesMultipleNestedLists = {
    expr = render [
      (md.ol [
        (md.p "one")
        (md.ol [
          (md.p "one")
          (md.p "two")
        ])
        (md.p "two")
        (md.ol [
          (md.p "one")
          (md.p "two")
        ])
        (md.p "three")
      ])
    ];
    expected = ''
      1. one
         1. one
         2. two
      2. two
         1. one
         2. two
      3. three'';
  };

  # A list with nothing before it has no item to attach to, so it
  # stays as its own item — same fallback as any other item.
  testUlLeadingListStaysAsOwnItem = {
    expr = md.ul [
      (md.ul [ (md.p "desktop") ])
    ];
    expected = {
      type = "list";
      children = [
        (md.ul [ (md.p "desktop") ])
      ];
    };
  };

}
