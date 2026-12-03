//! Utility functions used for the AOC 2026

const std = @import("std");
const builtin = @import("builtin");

const assert = std.debug.assert;
const testing = std.testing;
const Allocator = std.mem.Allocator;

// ids: u32
// n: usize - size
// order: Order enum - most to least

// init counts as hash map of u32 usize
// for each id -get or put the id
// if the value exists value plus 1 or is 1

// if hm counts are less then the size -error not enough ids
// sort the

const Entry = struct {
    id: u32,
    count: usize,
};

pub const Order = enum { most, least };

pub fn multiplyByFrequency(allocator: Allocator, ids: []const u32, comptime n: usize, order: Order) !u64 {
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
