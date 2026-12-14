pub const Conn = struct {};
pub const Message = struct {};
pub const MessageTextType = enum { text, binary };
pub const OpCode = enum { text, binary, close, ping, pong };
pub const Handshake = struct {
    pub const Pool = struct {};
    pub fn parse(_: anytype, _: anytype) !?@This() { return null; }
};
pub const server = struct {
    pub const Config = struct { max_message_size: usize = 0, buffers: struct { small_size: usize = 0, small_pool: usize = 0, large_limit: usize = 0 } = .{}, handshake: struct { timeout: u32 = 0, max_size: usize = 0, max_headers: u16 = 0, count: u16 = 0 } = .{} };
    pub const Worker = fn (type) type;
    pub const Client = struct {};
};
pub const buffer = struct {
    pub const Provider = struct {};
};
