//! Main run file for the AOC 2026

const std = @import("std");
const builtin = @import("builtin");

const solution_1 = @import("solution-1");
const solution_2 = @import("solution-2");
const solution_3 = @import("solution-3");

const assert = std.debug.assert;
const testing = std.testing;

const SolutionConfig = struct {
    input_path: []const u8,
    day_number: u8,
};

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.gpa;

    var iter = init.minimal.args.iterate();
    _ = iter.skip();

    var solution: SolutionConfig = .{ .input_path = "", .day_number = 0 };
    if (iter.next()) |v| {
        const day_number = try std.fmt.parseInt(u8, v, 10);
        switch (day_number) {
            0...9 => {
                const path_str = try std.fmt.allocPrint(allocator, "inputs/day0{d}.txt", .{day_number});
                solution.day_number = day_number;
                solution.input_path = path_str;
            },
            10...12 => {
                const path_str = try std.fmt.allocPrint(allocator, "inputs/day{d}.txt", .{day_number});
                solution.day_number = day_number;
                solution.input_path = path_str;
            },
            else => {
                solution.day_number = 0;
                solution.input_path = "";
            },
        }
    }
    defer allocator.free(solution.input_path);

    switch (solution.day_number) {
        1 => {
            const content = try std.Io.Dir.cwd().readFileAlloc(io, solution.input_path, allocator, .unlimited);
            defer allocator.free(content);
            _ = try solution_1.runDay01(allocator, content, .both);
        },
        2 => {
            const content = try std.Io.Dir.cwd().readFileAlloc(io, solution.input_path, allocator, .unlimited);
            defer allocator.free(content);
            _ = try solution_2.runDay02(content, .part1);
        },
        3 => {
            const content = try std.Io.Dir.cwd().readFileAlloc(io, solution.input_path, allocator, .unlimited);
            defer allocator.free(content);
            _ = try solution_3.runDay03(allocator, content);
        },
        else => {
            std.debug.print("nothing to run or not valid number\n", .{});
        },
    }
}
