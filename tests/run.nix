# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

let
  inputs = (import ../with-inputs.nix) (import ../follows.nix);
  inherit (inputs.nixpkgs) lib;
  md = import ../lib { inherit lib; };
  inherit (md) render renderWith;
in
import ./default.nix { inherit lib render renderWith; }
++ import ./dsl.nix {
  inherit
    lib
    md
    render
    renderWith
    ;
}
++ import ./list.nix {
  inherit
    lib
    md
    render
    renderWith
    ;
}
++ import ./blockquote.nix {
  inherit
    lib
    md
    render
    renderWith
    ;
}
++ import ./table.nix {
  inherit
    lib
    md
    render
    renderWith
    ;
}
++ import ./docs.nix { inherit lib; }
