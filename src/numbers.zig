//! Utility functions used for the AOC 2026

const std = @import("std");
const builtin = @import("builtin");

const assert = std.debug.assert;
const testing = std.testing;
const Allocator = std.mem.Allocator;

const Entry = struct {
    id: 32,
    count: usize,
};

pub const Order = enum { most, least };

pub fn multiplyByFrequency(allocator: Allocator, ids: []const u32, comptime n: usize, order: Order) !u6 {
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

    var result: u64 = 1;
    for (entries[0..n]) |e| result *= e.id;
    return result;
}
