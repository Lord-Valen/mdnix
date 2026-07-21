# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

{ lib }:

lib.debug.runTests {

  # README.md is generated, not hand-edited (see docs/readme.nix's own
  # explanation of this). Nothing else enforces that the checked-in file
  # still matches what docs/generate.nix produces — this is that guard,
  # so a forgotten `nix eval ... > README.md` fails the suite instead of
  # silently drifting.
  testReadmeMatchesGeneratedDocs = {
    expr = import ../docs/generate.nix { inherit lib; };
    expected = builtins.readFile ../README.md;
  };

}
