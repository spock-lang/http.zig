const std = @import("std");
const httpz = @import("httpz");

test "request: readBody must not over-read past Content-Length into pooled buffer" {
    const allocator = std.testing.allocator;
    const io = std.testing.io;

    const PoolType = @typeInfo(@FieldType(httpz.Request.State, "buffer_pool")).pointer.child;
    const ConnType = @typeInfo(@FieldType(httpz.Request, "conn")).pointer.child;

    // Small static request buffer (64B) so Content-Length=20 forces the buffer_pool
    // path (pooled buffer is 256B > 20B).
    var pool = try PoolType.init(io, allocator, 2, 256);
    defer pool.deinit();

    const cfg: httpz.Config.Request = .{
        .buffer_size = 64,
        .max_body_size = 1024,
        .max_header_count = 16,
    };

    var arena = std.heap.ArenaAllocator.init(allocator);
    defer arena.deinit();
    var req_arena = std.heap.ArenaAllocator.init(allocator);
    defer req_arena.deinit();

    var state = try httpz.Request.State.init(arena.allocator(), &pool, &cfg);
    defer state.deinit();

    const req1_hdr = "POST /a HTTP/1.1\r\nHost: x\r\nContent-Length: 20\r\n\r\n"; // 49 bytes (spare=15 < 20)
    const req1_body = "0123456789abcdefghij"; // 20 bytes
    const req2 = "GET /b HTTP/1.1\r\nHost: x\r\n\r\n"; // 28 bytes pipelined

    var conn: ConnType = undefined;
    conn.req_arena = req_arena;

    var r1 = std.Io.Reader.fixed(req1_hdr);
    try std.testing.expectEqual(false, try state.parse(&conn, &r1));

    var r2 = std.Io.Reader.fixed(req1_body ++ req2);
    const done = try state.parse(&conn, &r2);
    try std.testing.expectEqual(true, done);
    try std.testing.expectEqual(@as(usize, 20), state.body_pos);
    try std.testing.expectEqualStrings(req1_body, state.body.?.data[0..state.body_len]);
    try std.testing.expectEqualStrings(req2, r2.buffered());
}
