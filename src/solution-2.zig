//! Day 2: Fulminating Farmland

const std = @import("std");
const builtin = @import("builtin");
const Allocator = std.mem.Allocator;

const assert = std.debug.assert;
const testing = std.testing;

const waypoint_pattern = "roygbv";

pub const Part = enum { part1, both };

pub fn runDay02(content: []u8, part: Part) !void {
    std.mem.sort(u8, content, {}, struct {
        fn arrangeByDistance(_: void, a: u8, b: u8) bool {
            return rank(a) > rank(b);
        }
    }.arrangeByDistance);
    switch (part) {
        .both => {
            const part1 = try countWaypointsFromInstruction(content);
            std.debug.print("Ran both - part 1 result: {d}\n", .{part1});
        },
        .part1 => {
            const part1 = try countWaypointsFromInstruction(content);
            std.debug.print("part 1 result: {d}\n", .{part1});
        },
    }
}

pub fn countWaypointsFromInstruction(instructions: []const u8) !u64 {
    var target_index: usize = 0;
    var current_index: usize = 0;
    var result: u64 = 0;

    for (instructions) |instruction| {
        var distance: u64 = 0;
        target_index = if (std.mem.find(u8, waypoint_pattern, &.{instruction})) |v| v else break;
        if (target_index == current_index) {
            distance = @as(u64, @intCast(waypoint_pattern.len));
        }
        if (target_index > current_index) {
            distance = @as(u64, @intCast(target_index - current_index));
        }
        if (target_index < current_index) {
            distance = @as(u64, @intCast(waypoint_pattern.len - current_index)) + @as(u64, @intCast(target_index));
        }
        current_index = target_index;
        result += distance;
    }
    return result;
}

fn rank(value: u8) u8 {
    return switch (value) {
        'r' => 5,
        'v' => 4,
        'b' => 3,
        'g' => 2,
        'y' => 1,
        else => 0,
    };
}

test countWaypointsFromInstruction {
    const cases = [_]struct { input: []const u8, expected: u64 }{
        .{ .input = "o", .expected = 1 },
        .{ .input = "ob", .expected = 4 },
        .{ .input = "obb", .expected = 10 },
        .{ .input = "obbvb", .expected = 16 },
        .{ .input = "roygbv", .expected = 11 },
        .{ .input = "vbgyor", .expected = 30 },
        .{ .input = "vvvvvv", .expected = 35 },
    };
    for (cases) |case| {
        try testing.expectEqual(case.expected, try countWaypointsFromInstruction(case.input));
    }
}

test "test arrangement" {
    const instruct = "vrvbvg";
    const instructions = try testing.allocator.dupe(u8, instruct);
    defer testing.allocator.free(instructions);
    std.mem.sort(u8, instructions, {}, struct {
        fn arrangeByDistance(_: void, a: u8, b: u8) bool {
            return rank(a) > rank(b);
        }
    }.arrangeByDistance);
    try testing.expectEqualStrings("rvvvbg", instructions);
}
