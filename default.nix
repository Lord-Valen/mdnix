# SPDX-FileCopyrightText: 2026 Lord-Valen
#
# SPDX-License-Identifier: MIT-0

{
  with-inputs ? import ./with-inputs.nix,
  follows ? ./follows.nix,
  outputs ? ./outputs.nix,
  ...
}:
with-inputs follows outputs
