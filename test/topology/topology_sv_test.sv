// SPDX-FileCopyrightText: © 2026 Tenstorrent USA, Inc.
// SPDX-License-Identifier: Apache-2.0

module topology_sv_test();

    import cvm_topology_gen::mods;

    localparam int unsigned CLUSTERS = mods.TOP.CLUSTER.TOTAL;
    localparam int unsigned CORES    = mods.TOP.CLUSTER.CORE.TOTAL;

    initial begin

        for (int unsigned i = 0; i < CORES; i++) begin
            assert(cvm_topology::get_from_hierarchy("TOP.CLUSTER.CORE", i) == mods.TOP.CLUSTER.CORE.ID + i)
                else $fatal(1, "hierarchy lookup of core %0d", i);
            assert(cvm_topology::get_from_type("CORE", i) == mods.TOP.CLUSTER.CORE.ID + i)
                else $fatal(1, "type lookup of core %0d", i);
        end

        assert(cvm_topology::get_from_hierarchy("TOP.CLUSTER.CORE", CORES) == cvm_topology::nil)
            else $fatal(1, "hierarchy lookup past the last core");
        assert(cvm_topology::get_from_type("CORE", CORES) == cvm_topology::nil)
            else $fatal(1, "type lookup past the last core");

        // FABRIC is the second type of a cluster
        for (int unsigned i = 0; i < CLUSTERS; i++) begin
            assert(cvm_topology::get_from_type("FABRIC", i) == mods.TOP.CLUSTER.ID + i)
                else $fatal(1, "type lookup of fabric %0d", i);
        end

        assert(cvm_topology::get_from_hierarchy("TOP.IO.PORT[1]", 1) == mods.TOP.IO.PORT[1].ID + 1)
            else $fatal(1, "hierarchy lookup of a group");

        assert(cvm_topology::get_from_hierarchy("CORE", 0) == cvm_topology::nil)
            else $fatal(1, "a type is not a hierarchy");
        assert(cvm_topology::get_from_hierarchy("TOP.NOT_A_NODE", 0) == cvm_topology::nil)
            else $fatal(1, "hierarchy lookup of an absent node");
        assert(cvm_topology::get_from_type("NOT_A_TYPE", 0) == cvm_topology::nil)
            else $fatal(1, "type lookup of an absent type");

        $finish;

    end

endmodule
