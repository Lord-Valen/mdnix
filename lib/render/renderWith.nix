# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

{ lib }:

let
  wordWrap = import ./word-wrap.nix { inherit lib; };
  fragments = import ./fragments.nix {
    inherit lib;
    inherit (wordWrap) wrap;
  };
  footnotes = import ./footnotes.nix { inherit lib; };
  blocks = import ./blocks.nix { inherit lib fragments footnotes; };
  defaultConfig = {
    lineLength = null;
  };
in
config: document:
let
  cfg = defaultConfig // config;

  footnoteBlocks = footnotes.orderByFirstReference (footnotes.collect document);

  body = blocks.renderSiblings cfg 0 document;
  footer = lib.optionalString (footnoteBlocks != [ ]) (
    "\n\n" + lib.concatStringsSep "\n\n" (map (blocks.renderSelf cfg 0) footnoteBlocks)
  );
in
body + footer
