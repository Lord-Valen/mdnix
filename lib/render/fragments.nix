# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

{ lib, wrap }:

let
  isFragment = block: block.type == "text" || block.type == "footnoteRef" || block.type == "link";

  fragmentRenderers = {
    text = { text, ... }: text;
    footnoteRef = { id, ... }: "[^${id}]";
    link = { text, url, ... }: "[${text}](${url})";
  };

  renderFragment = fragment: fragmentRenderers.${fragment.type} fragment;

  # A block with an explicit `text` uses it as-is;
  # otherwise its text is the concatenation of its fragment children.
  getText =
    block:
    if block ? text then
      block.text
    else
      lib.concatMapStrings renderFragment (lib.filter isFragment (block.children or [ ]));

  wordsOfFragments =
    frags:
    let
      step =
        acc: fragment:
        if fragment.type == "text" then
          let
            parts = lib.splitString " " fragment.text;
          in
          if lib.length parts == 1 then
            acc // { cur = acc.cur + fragment.text; }
          else
            {
              words = acc.words ++ [ (acc.cur + lib.head parts) ] ++ lib.sublist 1 (lib.length parts - 2) parts;
              cur = lib.last parts;
            }
        else
          acc // { cur = acc.cur + renderFragment fragment; };
      result = lib.foldl' step {
        words = [ ];
        cur = "";
      } frags;
    in
    result.words ++ lib.optional (result.cur != "") result.cur;

  # A block's own words for wrapping: split from `text` directly,
  # or built from `children` so a link/footnoteRef fragment is never torn apart.
  getWords =
    block:
    if block ? text then
      lib.splitString " " block.text
    else
      wordsOfFragments (lib.filter isFragment (block.children or [ ]));

  wrapBlock =
    width: block:
    let
      flat = getText block;
    in
    if width == null || lib.hasInfix "\n" flat then
      flat
    else
      lib.concatStringsSep "\n" (wrap width (getWords block));
in
{
  inherit
    isFragment
    getText
    getWords
    wrapBlock
    ;
}
