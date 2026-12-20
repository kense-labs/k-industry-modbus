import std;
import industry_modbus from "..";

fn main() {
    let pdu: const u8[7] = [1, 3, 4, 1, 244, 0, 100]; // reg0=500, reg1=100
    let r = industry_modbus::decode_registers(pdu[..]);
    assert(r.ok && r.unit_id == 1 && r.func_code == 3 && r.reg_count == 2 && r.reg0 == 500 && r.reg1 == 100);

    let bad: const u8[5] = [1, 5, 2, 0, 10];
    let rb = industry_modbus::decode_registers(bad[..]);
    assert(!rb.ok && rb.rc == 2);
    assert(industry_modbus::modbus_diagnostic(rb.rc) == "unsupported_function_code");

    let short_p: const u8[3] = [1, 3, 2];
    let b1 = industry_modbus::decode_registers(short_p[..]);
    assert(!b1.ok && b1.rc == 1);
    let bad_bc: const u8[5] = [1, 3, 3, 0, 10];
    let b3 = industry_modbus::decode_registers(bad_bc[..]);
    assert(!b3.ok && b3.rc == 3);
    assert(industry_modbus::modbus_diagnostic(0) == "ok");
    assert(industry_modbus::modbus_diagnostic(1) == "truncated_modbus_pdu");
    assert(industry_modbus::modbus_diagnostic(3) == "byte_count_mismatch");
    print("E2E OK");
}
