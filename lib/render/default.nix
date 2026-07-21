# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

{ lib }:
let
  renderWith = import ./renderWith.nix { inherit lib; };
in
{
  inherit renderWith;
  render = renderWith { };
}