# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

{ lib }:

{
  # Greedy word-wrap.
  # A word that alone exceeds `width` still gets its own line,
  # since splitting inside a word isn't a valid wrap point.
  wrap =
    width: words:
    let
      step =
        acc: word:
        let
          candidate = if acc.cur == "" then word else acc.cur + " " + word;
        in
        if acc.cur == "" || lib.stringLength candidate <= width then
          acc // { cur = candidate; }
        else
          {
            lines = acc.lines ++ [ acc.cur ];
            cur = word;
          };
      result = lib.foldl' step {
        lines = [ ];
        cur = "";
      } words;
    in
    result.lines ++ lib.optional (result.cur != "") result.cur;
}
