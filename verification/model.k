import std;
import industry_modbus from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let fcs: const u8[4] = [3, 4, 5, 6];
    let bcs: const u8[4] = [0, 2, 3, 4];
    for fi in 0..4 {
        for bi in 0..4 {
            let pdu: const u8[7] = [1, fcs[fi], bcs[bi], 0, 42, 0, 99];
            let exp = (fcs[fi] == 3 || fcs[fi] == 4) && (bcs[bi] == 2 || bcs[bi] == 4);
            let r = industry_modbus::decode_registers(pdu[..]);
            let post = if exp { r.rc == 0 && r.reg0 == 42 && r.reg_count == (bcs[bi] as i64) / 2 } else { r.rc > 0 };
            law(idx, exp, r.ok, post);
            idx += 1;
        }
    }
}
