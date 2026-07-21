# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT-0

inputs:
let
  inherit (inputs.nixpkgs) lib;
in
{
  lib = import ./lib { inherit lib; };
}
