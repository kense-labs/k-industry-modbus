namespace industry_modbus_core;

import std;

fn be_u16(buf: const u8[:], off: i64) -> i64 {
    return (buf[off] as i64) * 256 + (buf[off + 1] as i64);
}
