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

  testTableRendersHeaderSeparatorAndRows = {
    expr = render [
      {
        type = "table";
        header = [
          { text = "Name"; }
          { text = "Age"; }
        ];
        rows = [
          [
            { text = "Alice"; }
            { text = "30"; }
          ]
          [
            { text = "Bob"; }
            { text = "25"; }
          ]
        ];
      }
    ];
    expected = ''
      | Name | Age |
      | --- | --- |
      | Alice | 30 |
      | Bob | 25 |'';
  };

  # Alignment lives on the header cell itself — verified against pandoc,
  # not guessed.
  testTableColumnAlignment = {
    expr = render [
      {
        type = "table";
        header = [
          {
            text = "Name";
            align = "left";
          }
          {
            text = "Age";
            align = "right";
          }
          {
            text = "City";
            align = "center";
          }
        ];
        rows = [
          [
            { text = "Alice"; }
            { text = "30"; }
            { text = "NYC"; }
          ]
        ];
      }
    ];
    expected = ''
      | Name | Age | City |
      | :--- | ---: | :---: |
      | Alice | 30 | NYC |'';
  };

  # A header cell with no `align` gets no alignment marker.
  testTableHeaderCellWithNoAlignIsUnaligned = {
    expr = render [
      {
        type = "table";
        header = [
          {
            text = "A";
            align = "right";
          }
          { text = "B"; }
        ];
        rows = [ ];
      }
    ];
    expected = ''
      | A | B |
      | ---: | --- |'';
  };

  # A literal "|" inside cell text would be read as a column boundary.
  testTablePipeInCellTextIsEscaped = {
    expr = render [
      {
        type = "table";
        header = [ { text = "Name"; } ];
        rows = [
          [ { text = "B|ob"; } ]
        ];
      }
    ];
    expected = ''
      | Name |
      | --- |
      | B\|ob |'';
  };

  # Cells are text-or-fragments like any other block content, so a link
  # or footnote reference can land inside a table cell.
  testTableCellRendersFromFragments = {
    expr = render [
      {
        type = "table";
        header = [ { text = "Link"; } ];
        rows = [
          [
            {
              children = [
                {
                  type = "text";
                  text = "See ";
                }
                {
                  type = "link";
                  text = "here";
                  url = "https://example.com";
                }
              ];
            }
          ]
        ];
      }
    ];
    expected = ''
      | Link |
      | --- |
      | See [here](https://example.com) |'';
  };

  # A table with no body rows is still a valid header + separator —
  # GFM's own syntax has no headerless form at all (verified via
  # pandoc: without a header+separator, a pipe-delimited block doesn't
  # parse as a table, just a paragraph), so `header` isn't optional.
  testTableWithNoRows = {
    expr = render [
      {
        type = "table";
        header = [ { text = "Empty"; } ];
        rows = [ ];
      }
    ];
    expected = ''
      | Empty |
      | --- |'';
  };

  # `align` attaches alignment to one header cell at the point it's
  # declared, instead of a parallel list matched up by position.
  testAlignAttachesAlignToACell = {
    expr = [
      (md.align "left" "Name")
      (md.align "right" "Age")
    ];
    expected = [
      {
        text = "Name";
        align = "left";
      }
      {
        text = "Age";
        align = "right";
      }
    ];
  };

  # Alignment can also be written directly as a hand-built cell attrset
  # instead of going through `align` — `table` passes an already-built
  # cell (an attrset) through unchanged.
  testHandWrittenCellAttachesAlignDirectly = {
    expr = md.table
      [
        {
          text = "Name";
          align = "left";
        }
        {
          text = "Age";
          align = "right";
        }
      ]
      [ ];
    expected = {
      type = "table";
      header = [
        {
          text = "Name";
          align = "left";
        }
        {
          text = "Age";
          align = "right";
        }
      ];
      rows = [ ];
    };
  };

  testTableConstructsFromDsl = {
    expr = md.table
      [
        "Name"
        "Age"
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
      ];
    expected = {
      type = "table";
      header = [
        { text = "Name"; }
        { text = "Age"; }
      ];
      rows = [
        [
          { text = "Alice"; }
          { text = "30"; }
        ]
        [
          { text = "Bob"; }
          { text = "25"; }
        ]
      ];
    };
  };

  # Full round trip through the DSL, including alignment on the header
  # via both the `align` combinator and a hand-written attrset.
  testTableWithAlignmentConstructsAndRenders = {
    expr = render [
      (md.table
        [
          (md.align "left" "Name")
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
        ]
      )
    ];
    expected = ''
      | Name | Age |
      | :--- | ---: |
      | Alice | 30 |'';
  };

}
