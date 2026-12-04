//! Day 3: Foggy Forest

const std = @import("std");
const builtin = @import("builtin");

const assert = std.debug.assert;
const testing = std.testing;
const Allocator = std.mem.Allocator;

pub fn runDay03(allocator: Allocator, content: []u8) !void {
    const result = try mapTreeGrids(allocator, content);
    std.debug.print("result: {d}\n", .{result});
}

pub fn mapTreeGrids(allocator: Allocator, map: []const u8) !u64 {
    var tokens = std.mem.tokenizeAny(u8, map, " \t\n\n,");
    var rows: std.ArrayList([]const u8) = .empty;
    var tree_grid: u64 = 0;
    defer rows.deinit(allocator);

    while (tokens.next()) |token| {
        try rows.append(allocator, token);
    }

    for (rows.items, 0..) |row, i| {
        if (std.mem.find(u8, row, "#")) |v| {
            for (v..row.len) |j| {
                if (rows.items[i][j] == '#') {
                    var spacing: usize = 1;
                    tree_grid += blk: {
                        var count: u64 = 0;
                        while (i + spacing < rows.items.len and j + spacing < row.len) : (spacing += 1) {
                            if (rows.items[i][j + spacing] == '#' and rows.items[i + spacing][j] == '#' and rows.items[i + spacing][j + spacing] == '#') {
                                count += 1;
                            }
                        }
                        break :blk count;
                    };
                }
            }
        }
    }

    return tree_grid;
}

test mapTreeGrids {
    const cases = [_]struct { input: []const u8, expected: u64 }{
        .{
            .input =
            \\ #...#
            \\ .....
            \\ .....
            \\ .....
            \\ #...#
            ,
            .expected = 1,
        },
        .{
            .input =
            \\ .#..#
            \\ .....
            \\ .....
            \\ .#..#
            \\ .....
            ,
            .expected = 1,
        },
        .{
            .input =
            \\ #.###
            \\ .##.#
            \\ ##.##
            \\ .#.#.
            \\ .##.#
            ,
            .expected = 1,
        },
        .{
            .input =
            \\ #...#..
            \\ .......
            \\ ..#...#
            \\ .......
            \\ #...#..
            \\ .......
            \\ ..#...#
            ,
            .expected = 2,
        },
        .{
            .input =
            \\ #.#.#
            \\ .....
            \\ #.#.#
            \\ .....
            \\ #.#.#
            ,
            .expected = 5,
        },
    };

    for (cases, 0..) |case, i| {
        errdefer std.debug.print("case: {d} - failed\n", .{@as(u8, @intCast(i))});
        try testing.expectEqual(case.expected, try mapTreeGrids(testing.allocator, case.input));
        std.debug.print("success: {d}\n", .{@as(u8, @intCast(i))});
    }
}
