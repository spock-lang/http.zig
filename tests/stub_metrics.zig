pub fn Counter(comptime T: type) type {
    return struct {
        pub const Impl = struct {
            pub fn init(_: []const u8, _: anytype) @This() { return .{}; }
            pub fn incr(_: *@This()) void {}
            pub fn incrBy(_: *@This(), _: T) void {}
        };
    };
}
pub fn writeNoop(_: anytype) !void {}
pub fn initializeNoopMetrics() void {}
pub fn write(_: anytype) !void {}
