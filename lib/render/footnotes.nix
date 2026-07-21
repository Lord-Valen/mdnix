# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

{ lib }:

let
  isFootnote = block: block.type == "footnote";

  collect =
    blocks:
    let
      step =
        acc: block:
        let
          declaredHere = isFootnote block && !(lib.elem block.id acc.seenIds);
          afterSelf =
            if declaredHere then
              acc
              // {
                seenIds = acc.seenIds ++ [ block.id ];
                declared = acc.declared ++ [ block ];
              }
            else
              acc;
          afterRefs = afterSelf // {
            referenced =
              afterSelf.referenced
              ++ (block.footnote or [ ])
              ++ lib.optional (block.type == "footnoteRef") block.id;
          };
        in
        lib.foldl' step afterRefs (block.children or [ ]);
    in
    lib.foldl' step {
      seenIds = [ ];
      declared = [ ];
      referenced = [ ];
    } blocks;

  orderByFirstReference =
    { declared, referenced, ... }:
    let
      declaredById = lib.listToAttrs (map (f: lib.nameValuePair f.id f) declared);
      declaredIdsInOrder = map (f: f.id) declared;
      referencedIdsInOrder = lib.unique referenced;
      unreferencedIdsInOrder = lib.subtractLists referencedIdsInOrder declaredIdsInOrder;
      idsInOrder = lib.filter (id: declaredById ? ${id}) (referencedIdsInOrder ++ unreferencedIdsInOrder);
    in
    map (id: declaredById.${id}) idsInOrder;

  markers = block: lib.concatMapStrings (id: "[^${id}]") (block.footnote or [ ]);
in
{
  inherit
    isFootnote
    collect
    orderByFirstReference
    markers
    ;
}
