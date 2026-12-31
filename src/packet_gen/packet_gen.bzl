load("@rules_hdl//verilog:providers.bzl", "verilog_library")

def _packet_gen_impl(ctx):

    name = ctx.attr.name
    package = ctx.attr.package

    hpp = ctx.outputs.hpp
    cpp = ctx.outputs.cpp
    sv  = ctx.outputs.sv
    merged = ctx.outputs.merged

    incdir = "/".join([
        hpp.root.path,
        hpp.owner.workspace_root,
    ])

    args = ctx.actions.args()
    args.add_all("--definitions", ctx.files.srcs)
    args.add("--hpp"       , hpp)
    args.add("--cpp"       , cpp)
    args.add("--sv"        , sv )
    args.add("--merged"    , merged)
    args.add("--incdir"    , incdir)

    if not package:
      args.add("--name"      , name)
    else:
      args.add("--name"      , package)

    args.add("--topology"  , ctx.file.topology)

    inputs = ctx.files.srcs + [ctx.file.topology]
    outputs = [hpp, cpp, sv, merged]

    if ctx.files.attrs:
      args.add_all("--attrs", ctx.files.attrs)
      inputs.extend(ctx.files.attrs)

    ctx.actions.run(
        arguments = [args],
        executable = ctx.executable._gen,
        inputs  = inputs,
        outputs = outputs,
        mnemonic = "CVMPacketGen"
    )

    return [
        DefaultInfo(
            files = depset(outputs,)
        ),
    ]

_packet_gen = rule(
    _packet_gen_impl,
    attrs = {
        "srcs": attr.label_list(
            mandatory = True,
            allow_files = True,
        ),
        "topology": attr.label(
            mandatory = True,
            allow_single_file = [".json"],
        ),
        "attrs": attr.label_list(
            allow_files = True,
        ),
        "package": attr.string(
        ),
        "hpp": attr.output(
        ),
        "cpp": attr.output(
        ),
        "sv": attr.output(
        ),
        "merged": attr.output(
        ),
        "_gen": attr.label(
            default = "//src/packet_gen:packet_gen",
            executable = True,
            cfg = "exec",
        ),
    },
    provides = [
        DefaultInfo,
    ],
)

def packet_gen(name, topology, attrs = [], package = "", visibility = None, cc_attrs = {}, **kwargs):
    """Generates the packets of `srcs` as SystemVerilog and C++.

    A definition takes its sizes from `topology` (as ${TOP.<path>.<attr>}),
    from `attrs`, or from both. `attrs` are plain yml files, merged in the
    order given so that one may use the anchors of another; each top-level key
    of the result is a variable of the definitions. Packets sized from `attrs`
    alone generate the same code under any topology.
    """

    hpp = name + ".hpp"
    cpp = name + ".cpp"
    sv  = name + ".sv"
    merged = name + "_merged.yml"

    if package:
      hpp = name + "/" + package + ".hpp"
      cpp = name + "/" + package + ".cpp"
      sv  = name + "/" + package + ".sv"
      merged = name + "/" + package + "_merged.yml"

    _packet_gen(
        name = name,
        hpp  = hpp,
        cpp  = cpp,
        sv   = sv,
        merged = merged,
        topology = topology + "_json",
        attrs = attrs,
        package = package,
        visibility = visibility,
        **kwargs,
    )

    native.cc_library(
        name = name + '_cc',
        srcs = [cpp],
        hdrs = [hpp],
        deps = [
            "@cvm//:bitmanip",
            topology,
        ],
        visibility = visibility,
        strip_include_prefix = name if package else ".",
        **cc_attrs,
    )

    verilog_library(
        name = name + '_sv',
        srcs  = [sv],
    )
