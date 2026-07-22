# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

{
  lib,
  fragments,
  footnotes,
}:

let
  inherit (fragments) isFragment getText wrapBlock;
  inherit (footnotes) isFootnote markers;

  withPrefix =
    prefix: text:
    let
      lines = lib.splitString "\n" text;
      # Continuation lines must be indented to align under the first line's prefix.
      prefixWidth = lib.stringLength prefix;
      pad = lib.concatStrings (lib.replicate prefixWidth " ");
    in
    lib.concatStringsSep "\n" (
      [ (prefix + lib.head lines) ] ++ map (line: if line == "" then "" else pad + line) (lib.tail lines)
    );

  quotePrefix =
    text:
    lib.concatMapStringsSep "\n" (line: if line == "" then ">" else "> " + line) (
      lib.splitString "\n" text
    );

  isNestingConstruct = block: block.type == "list" || block.type == "blockquote";
  isTight = block: block.tight or (isNestingConstruct block);
  separatorFor = block: if isTight block then "\n" else "\n\n";

  onlyStructural = lib.filter (child: !isFootnote child && !isFragment child);
  childrenOf = block: onlyStructural (block.children or [ ]);

  # A literal "|" inside cell text would read as a column boundary.
  escapeCell = cell: lib.replaceStrings [ "|" ] [ "\\|" ] (getText cell);
  rawTableRow = cells: "| " + lib.concatStringsSep " | " cells + " |";
  renderTableRow = cells: rawTableRow (map escapeCell cells);
  alignMarker =
    align:
    if align == "left" then
      ":---"
    else if align == "center" then
      ":---:"
    else if align == "right" then
      "---:"
    else
      "---";

  renderSelf =
    cfg: width: block:
    let
      effectiveWidth = if cfg.lineLength == null then null else cfg.lineLength - width;
      renderers = {
        # ATX headings are single-line per markdown syntax, so they don't get wrapped.
        heading =
          { level, ... }:
          lib.concatStrings (lib.replicate level "#") + " " + getText block + markers block;
        paragraph = _: wrapBlock effectiveWidth block + markers block;
        code =
          {
            text,
            lang ? "",
            ...
          }:
          ''
            ```${lang}
            ${text}
            ```'';
        footnote =
          { id, ... }:
          let
            prefix = "[^${id}]: ";
          in
          withPrefix prefix (
            wrapBlock (if effectiveWidth == null then null else effectiveWidth - lib.stringLength prefix) block
          );
        table =
          { header, rows, ... }:
          let
            aligns = map (c: c.align or null) header;
            separatorRow = rawTableRow (map alignMarker aligns);
          in
          lib.concatStringsSep "\n" (
            [
              (renderTableRow header)
              separatorRow
            ]
            ++ map renderTableRow rows
          );
      };
    in
    renderers.${block.type} block;

  renderListItem =
    cfg: width: marker: item:
    withPrefix marker (renderNode cfg (width + lib.stringLength marker) item);

  renderList =
    cfg: width: block:
    let
      ordered = block.ordered or false;
      items = childrenOf block;
      markerFor = index: if ordered then "${lib.toString index}. " else "- ";
      itemSeparator = if isTight block then "\n" else "\n\n";
    in
    lib.concatStringsSep itemSeparator (
      lib.imap1 (index: item: renderListItem cfg width (markerFor index) item) items
    );

  renderBlockquote =
    cfg: width: block:
    quotePrefix (renderSiblings cfg (width + 2) (block.children or [ ]));

  renderNode =
    cfg: width: block:
    if block.type == "list" then
      renderList cfg width block
    else if block.type == "blockquote" then
      renderBlockquote cfg width block
    else
      let
        own = renderSelf cfg width block;
        childBlocks = childrenOf block;
      in
      own
      + lib.optionalString (childBlocks != [ ]) (
        separatorFor (lib.head childBlocks) + renderSiblings cfg width childBlocks
      );

  renderSiblings =
    cfg: width: blocks:
    let
      structural = onlyStructural blocks;
      rendered = map (renderNode cfg width) structural;
    in
    if structural == [ ] then
      ""
    else
      lib.concatStrings (
        [ (lib.head rendered) ]
        ++ lib.zipListsWith (block: text: separatorFor block + text) (lib.tail structural) (
          lib.tail rendered
        )
      );
in
{
  inherit
    renderSiblings
    renderSelf
    ;
}
