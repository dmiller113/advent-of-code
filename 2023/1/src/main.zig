const std = @import("std");
const testing = std.testing;
const ascii = std.ascii;
const mem = std.mem;

const DATA_FILE_PATH = "data/input";
const PART_ONE_TEST_FILE = "data/test";
const PART_TWO_TEST_FILE = "data/test_part_two";
const REPLACEMENTS = [_][]const u8{
    "one",   "two",   "three",
    "four",  "five",  "six",
    "seven", "eight", "nine",
};

fn handle_input_file(file: std.fs.File) !u32 {
    var buffer_reader = std.io.bufferedReader(file.reader());
    var input_stream = buffer_reader.reader();

    var buffer: [1024]u8 = undefined;
    var accumulator: u32 = 0;

    while (try input_stream.readUntilDelimiterOrEof(&buffer, '\n')) |line| {
        accumulator += try map_calibration_line_to_number(line);
    }

    return accumulator;
}

fn handle_part_two_input_file(file: std.fs.File) !u32 {
    var buffer_reader = std.io.bufferedReader(file.reader());
    var input_stream = buffer_reader.reader();
    var buffer: [1024]u8 = undefined;

    var f_b_allocator = std.heap.FixedBufferAllocator.init(&buffer);
    var allocator = f_b_allocator.allocator();

    var line_buffer: [1024]u8 = undefined;
    var accumulator: u32 = 0;

    while (try input_stream.readUntilDelimiterOrEof(&line_buffer, '\n')) |line| {
        accumulator += try map_calibration_line_to_number(
            try to_numbers(allocator, line),
        );
    }

    return accumulator;
}

fn to_numbers(allocator: mem.Allocator, line: []u8) ![]u8 {
    var return_line = line[0..];
    var buffer: [1]u8 = undefined;
    var replacement_index: []u8 = undefined;

    for (REPLACEMENTS, 1..) |REPLACEMENT, idx| {
        replacement_index = try std.fmt.bufPrint(&buffer, "{d}", .{idx});
        return_line = try substring_replace(
            allocator,
            return_line,
            REPLACEMENT,
            replacement_index,
        );
    }
    std.debug.print("{s}\n", .{return_line});
    return return_line;
}

fn to_number(ch: u8) u8 {
    return ch - '0';
}

fn map_calibration_line_to_number(input_line: []const u8) !u8 {
    var first_number: ?u8 = null;
    var last_number: ?u8 = null;

    for (input_line) |current_character| {
        if (ascii.isDigit(current_character)) {
            var number = to_number(current_character);

            if (null == first_number) {
                first_number = number;
            }

            last_number = number;
        }
    }

    if (first_number) |first| {
        if (last_number) |last| {
            return first * 10 + last;
        }
    }

    return 0;
}

fn substring_replace(
    allocator: mem.Allocator,
    string: []const u8,
    find_slice: []const u8,
    replace_slice: []const u8,
) ![]u8 {
    const slice_len = find_slice.len;
    var current_string = string[0..];
    var result = std.ArrayList(u8).init(allocator);
    defer result.deinit();

    while (mem.indexOf(u8, current_string, find_slice)) |index| {
        var end_of_found_slice = index + slice_len;

        if (current_string.len < end_of_found_slice) {
            break;
        }

        try result.appendSlice(current_string[0..index]);
        try result.appendSlice(replace_slice);
        current_string = current_string[end_of_found_slice..];
    }

    try result.appendSlice(current_string);
    return result.toOwnedSlice();
}

pub fn main() !void {
    var file = try std.fs.cwd().openFile(
        DATA_FILE_PATH,
        .{},
    );
    defer file.close();

    std.debug.print("Part one: {}\n", .{try handle_input_file(file)});
}

test "Part One test" {
    var file = try std.fs.cwd().openFile(
        PART_ONE_TEST_FILE,
        .{},
    );
    defer file.close();

    try testing.expectEqual(try handle_input_file(file), 142);
}

test "Part Two test" {
    var file = try std.fs.cwd().openFile(
        PART_TWO_TEST_FILE,
        .{},
    );
    defer file.close();

    try testing.expectEqual(try handle_part_two_input_file(file), 281);
}
