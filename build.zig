const std = @import("std");

const utils = [_][]const u8{"numbers"};

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const aoc_mod = b.addModule("aoc", .{
        .root_source_file = b.path("src/main.zig"),
        .target = target,
        .optimize = optimize,
    });

    const aoc_test = b.addTest(.{
        .name = "aoc",
        .root_module = aoc_mod,
    });

    const test_step = b.step("test", "Run the tests");
    const check_step = b.step("check", "Check compiles");

    for (utils) |name| {
        const utils_mod = b.addModule(name, .{
            .root_source_file = b.path(b.fmt("src/{s}.zig", .{name})),
            .target = target,
            .optimize = optimize,
        });

        aoc_mod.addImport(name, utils_mod);

        const tests = b.addTest(.{
            .name = name,
            .root_module = utils_mod,
        });

        check_step.dependOn(&tests.step);

        const run_tests = b.addRunArtifact(tests);
        run_tests.has_side_effects = true;
        test_step.dependOn(&run_tests.step);

        const utils_step = b.step(b.fmt("test-{s}", .{name}), b.fmt("test-{s}", .{name}));
        utils_step.dependOn(&run_tests.step);
    }

    const aoc_exe = b.addExecutable(.{
        .name = "aoc",
        .root_module = aoc_mod,
    });

    const run_aoc_test = b.addRunArtifact(aoc_test);

    test_step.dependOn(&run_aoc_test.step);

    check_step.dependOn(&aoc_exe.step);

    b.installArtifact(aoc_exe);

    const run_aoc = b.addRunArtifact(aoc_exe);
    run_aoc.addPassthruArgs();

    const run_step = b.step("run", "Run the aoc");
    run_step.dependOn(&run_aoc.step);
}
