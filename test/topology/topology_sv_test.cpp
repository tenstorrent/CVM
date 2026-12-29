// SPDX-FileCopyrightText: © 2026 Tenstorrent USA, Inc.
// SPDX-License-Identifier: Apache-2.0

#include "Vtopology_sv_test.h"
#include "verilated.h"
#include <gtest/gtest.h>

TEST(Topology, SvLookups) {
    Vtopology_sv_test top;
    while (!Verilated::gotFinish()) top.eval();
}
