# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

{ lib }:

let
  renderMod = import ./render { inherit lib; };
  dsl = import ./dsl.nix { inherit lib; };
in
dsl // renderMod
