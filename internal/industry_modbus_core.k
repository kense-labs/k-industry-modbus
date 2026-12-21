namespace industry_modbus_core;

import std;

inline fn be_u16(buf: const u8[:], off: i64) -> i64 {
    return if off >= 0 && off + 1 < buf.len { ((buf[off] as i64) << 8) | (buf[off + 1] as i64) } else { 0 };
}
