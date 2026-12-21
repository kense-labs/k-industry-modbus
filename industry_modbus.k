namespace industry_modbus;

import std;
import .internal.industry_modbus_core;

struct RegisterFrame {
    ok:        bool = false,
    rc:        i64  = 0,
    unit_id:   i64  = 0,
    func_code: i64  = 0,
    reg_count: i64  = 0,
    reg0:      i64  = 0,
    reg1:      i64  = 0,
}

inline fn modbus_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "truncated_modbus_pdu"; }
    if rc == 2 { return "unsupported_function_code"; }
    return "byte_count_mismatch";
}

inline fn decode_registers(pdu: const u8[:]) -> RegisterFrame {
    // [0]=unit_id, [1]=fc (3 or 4), [2]=byte_count (even, >=2), [3..]=big-endian u16 registers
    if pdu.len < 5 {
        return RegisterFrame { ok: false, rc: 1, .. };
    }
    let uid = pdu[0] as i64;
    let fc = pdu[1] as i64;
    if fc != 3 && fc != 4 {
        return RegisterFrame { ok: false, rc: 2, .. };
    }
    let bc = pdu[2] as i64;
    if bc < 2 || (bc & 1) != 0 || pdu.len < 3 + bc {
        return RegisterFrame { ok: false, rc: 3, .. };
    }
    let cnt = bc >> 1;
    let r0 = industry_modbus_core::be_u16(pdu, 3);
    let r1 = if cnt >= 2 { industry_modbus_core::be_u16(pdu, 5) } else { 0 };
    return RegisterFrame { ok: true, rc: 0, unit_id: uid, func_code: fc, reg_count: cnt, reg0: r0, reg1: r1 };
}
