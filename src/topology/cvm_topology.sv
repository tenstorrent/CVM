// SPDX-FileCopyrightText: © 2026 Tenstorrent USA, Inc.
// SPDX-License-Identifier: Apache-2.0

package cvm_topology;

  localparam int unsigned nil = '0;

  // VCS doesn't like this
  // let get_location (mod, num) = num < mod.TOTAL ? mod.ID + num : nil;

  // class location #(type T);
  //  static function int unsigned get (T mod, int unsigned num);
  //    return num < mod.TOTAL ? mod.ID + num : nil;
  //  endfunction
  // endclass

  function int unsigned get_location_deprecated (int unsigned path_id, int unsigned num);
    return path_id + num;
  endfunction

  import "DPI-C" cvm_topology_get_from_hierarchy =
    function int unsigned get_from_hierarchy (input string hierarchy, input int unsigned id);
  import "DPI-C" cvm_topology_get_from_type =
    function int unsigned get_from_type (input string typ, input int unsigned id);

`define TOPOLOGY                                     \
    parameter type TOPOLOGY          =     int,      \
    parameter TOPOLOGY topology      =       0

`define TOPOLOGY_CFG                                 \
    .TOPOLOGY(TOPOLOGY),                             \
    .topology(topology)

endpackage
