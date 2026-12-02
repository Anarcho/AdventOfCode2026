//! Main run file for the AOC 2026

const std = @import("std");
const builtin = @import("builtin");

const numbers = @import("numbers");

const assert = std.debug.assert;
const testing = std.testing;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const allocator = init.gpa;

    const file = try std.Io.Dir.cwd().openFile(io, "numbers.txt", .{});
    defer file.close(io);

    const stat = try file.stat(io);
    const content = try allocator.alloc(u8, stat.size);
    defer allocator.free(content);

    _ = try file.readPositionalAll(io, content, 0);

    var numbers_input: std.ArrayList(u32) = .empty;
    defer numbers_input.deinit(allocator);

    var tokens = std.mem.tokenizeAny(u8, content, " \t\r\n,");
    while (tokens.next()) |token| {
        const value = try std.fmt.parseInt(u32, token, 10);
        try numbers_input.append(allocator, value);
    }

    const crate_ids: []u32 = try numbers_input.toOwnedSlice(allocator);
    defer allocator.free(crate_ids);

    const max_count = try numbers.multiplyMostCommonIds(crate_ids);
    const min_count = try numbers.multiplyLeastCommonIds(crate_ids);
    std.debug.print("max: {d}, min: {d}\n", .{
        max_count,
        min_count,
    });
}
