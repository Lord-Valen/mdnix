# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT

{ lib }:

let
  mdnix = import ../. { };
  document = import ./readme.nix { inherit lib; };
in
mdnix.lib.render document + "\n"
