//! Main run file for the AOC 2026

const std = @import("std");
const builtin = @import("builtin");

const solution_1 = @import("solution-1");

const assert = std.debug.assert;
const testing = std.testing;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.gpa;
    const content = try std.Io.Dir.cwd().readFileAlloc(io, "inputs/day01.txt", allocator, .unlimited);
    defer allocator.free(content);

    var tokens = std.mem.tokenizeAny(u8, content, " \t\n\n,");

    var numbers_input: std.ArrayList(u32) = .empty;
    defer numbers_input.deinit(allocator);

    while (tokens.next()) |token| {
        const value = try std.fmt.parseInt(u32, token, 10);
        try numbers_input.append(allocator, value);
    }

    const max_count = try solution_1.multiplyByFrequency(allocator, numbers_input.items, 3, solution_1.Order.most);
    const min_count = try solution_1.multiplyByFrequency(allocator, numbers_input.items, 3, solution_1.Order.least);

    std.debug.print("max: {d}, min: {d}\n", .{
        max_count,
        min_count,
    });
}
