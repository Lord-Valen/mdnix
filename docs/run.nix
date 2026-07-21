# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT-0

let
  inputs = (import ../with-inputs.nix) (import ../follows.nix);
  inherit (inputs.nixpkgs) lib;
in
import ./generate.nix { inherit lib; }
