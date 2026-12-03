//! Utility functions used for the AOC 2026

const std = @import("std");
const builtin = @import("builtin");

const assert = std.debug.assert;
const testing = std.testing;
const Allocator = std.mem.Allocator;
const Io = std.Io;

const Entry = struct {
    id: u32,
    count: usize,
};

pub const Order = enum { most, least };
pub const Part = enum { part1, part2, both };

pub fn runDay01(allocator: Allocator, content: []u8, part: Part) !void {
    var tokens = std.mem.tokenizeAny(u8, content, " \t\n\n,");

    var numbers_input: std.ArrayList(u32) = .empty;
    defer numbers_input.deinit(allocator);

    while (tokens.next()) |token| {
        const value = try std.fmt.parseInt(u32, token, 10);
        try numbers_input.append(allocator, value);
    }

    switch (part) {
        .both => {
            const part1 = try multiplyByFrequency(allocator, numbers_input.items, 3, .most);
            const part2 = try multiplyByFrequency(allocator, numbers_input.items, 3, .least);
            std.debug.print("Both ran - max: {d}, min: {d}\n", .{ part1, part2 });
        },
        .part1 => {
            const part1 = try multiplyByFrequency(allocator, numbers_input.items, 3, .most);
            std.debug.print("part 1 only - max: {d}\n", .{part1});
        },
        .part2 => {
            const part2 = try multiplyByFrequency(allocator, numbers_input.items, 3, .least);
            std.debug.print("part 2 only - min: {d}\n", .{part2});
        },
    }
}

fn multiplyByFrequency(allocator: Allocator, ids: []const u32, comptime n: usize, order: Order) !u64 {
    var counts: std.AutoArrayHashMapUnmanaged(u32, usize) = .empty;
    defer counts.deinit(allocator);

    for (ids) |id| {
        const gop = try counts.getOrPut(allocator, id);
        gop.value_ptr.* = if (gop.found_existing) gop.value_ptr.* + 1 else 1;
    }
    if (counts.count() < n) return error.NotEnoughIds;

    const entries = try allocator.alloc(Entry, counts.count());
    defer allocator.free(entries);
    for (counts.keys(), counts.values(), entries) |id, count, *e| e.* = .{ .id = id, .count = count };

    std.mem.sort(Entry, entries, order, struct {
        fn lessThan(o: Order, a: Entry, b: Entry) bool {
            return switch (o) {
                .most => a.count > b.count,
                .least => a.count < b.count,
            };
        }
    }.lessThan);

    var product: u64 = 1;
    for (entries[0..n]) |entry| product *= entry.id;
    return product;
}

test multiplyByFrequency {
    const test_ids = [_]u32{ 57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76 };
    const most = try multiplyByFrequency(testing.allocator, &test_ids, 3, Order.most);
    const least = try multiplyByFrequency(testing.allocator, &test_ids, 3, Order.least);
    try testing.expectEqual(186276, most);
    try testing.expectEqual(193050, least);
}
