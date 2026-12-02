//! Utility functions used for the AOC 2026

const std = @import("std");
const builtin = @import("builtin");

const assert = std.debug.assert;
const testing = std.testing;

const max_capacity: u32 = 3;

pub fn multiplyMostCommonIds(list: []const u32) error{Empty}!u64 {
    if (list.len == 0) return error.Empty;
    var buf: [max_capacity]u32 = undefined;
    var final: u64 = 0;
    for (0..max_capacity) |n| {
        var index: usize = 0;
        var max_count: u8 = 0;
        var current_value: u32 = 0;
        while (index <= list.len - 1) : (index += 1) {
            if (std.mem.findScalar(u32, &buf, list[index]) != null) continue;
            const count: u8 = @intCast(std.mem.countScalar(u32, list, list[index]));
            if (count > max_count) {
                max_count = count;
                current_value = list[index];
                index = std.mem.findScalarLast(u32, list, list[index]) orelse index;
            }
            buf[n] = current_value;
        }
    }
    for (buf) |b| {
        if (final == 0) {
            final = b;
            continue;
        }
        final *= b;
    }
    return final;
}

pub fn multiplyLeastCommonIds(list: []const u32) error{Empty}!u64 {
    if (list.len == 0) return error.Empty;
    var buf: [max_capacity]u32 = undefined;
    var final: u64 = 0;
    for (0..max_capacity) |n| {
        var index: usize = 0;
        var min_count: u8 = 0;
        var current_value: u32 = 0;
        while (index <= list.len - 1) : (index += 1) {
            if (std.mem.findScalar(u32, &buf, list[index]) != null) continue;
            const count: u8 = @intCast(std.mem.countScalar(u32, list, list[index]));
            if (min_count == 0) {
                min_count = count;
                continue;
            }
            if (count < min_count) {
                min_count = count;
                current_value = list[index];
                index = std.mem.findScalar(u32, list, list[index]) orelse index;
            }
            buf[n] = current_value;
        }
    }
    for (buf) |b| {
        std.debug.print("{d}\n", .{b});
        if (final == 0) {
            final = b;
            continue;
        }
        final *= b;
    }
    return final;
}

test multiplyMostCommonIds {
    const crates_ids = [_]u32{ 57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76 };
    try testing.expectEqual(186276, try multiplyMostCommonIds(
        &crates_ids,
    ));
}

test multiplyLeastCommonIds {
    const crates_ids = [_]u32{ 57, 57, 55, 57, 76, 78, 57, 45, 43, 78, 43, 76, 43, 78, 57, 45, 57, 76, 43, 43, 76 };
    try testing.expectEqual(193050, try multiplyLeastCommonIds(
        &crates_ids,
    ));
}
