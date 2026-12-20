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
    print("E2E OK");
}
