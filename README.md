# zindeRV8 – Verilog ile 8 bitlik işlemci

Verilog ile yazılmış 8 bitlik, akümülatör tabanlı bir işlemci. Komutları bellekten okur, çözer ve 10 durumlu bir kontrol birimiyle çalıştırır. ALU, datapath, komut çözücü, kontrol birimi ve bellek ayrı modüllerdir.

Komut seti, SUBÜ Bilgisayar Mimarisi dersinde kullanılan zindeRV8 mimarisine dayanır.

## Yapı

```mermaid
flowchart LR
    MEM[(Bellek 256x8)] -->|from_memory| DP[Datapath<br/>PC AR IR DR AC CR + ALU]
    DP -->|address, to_memory| MEM
    DP -->|IR| DEC[Komut Çözücü]
    DEC --> CU[Kontrol Birimi<br/>FSM]
    DP -->|Z, C bayrakları| CU
    CU -->|kontrol sinyalleri| DP
    CU -->|mem_write| MEM
```

| Dosya | Görevi |
| --- | --- |
| `rtl/zinderv8_cpu.v` | Parçaları birbirine bağlayan üst modül |
| `rtl/zinderv8_control_unit.v` | 10 durumlu FSM, kontrol sinyallerini üretir |
| `rtl/instruction_decoder.v` | Opcode'a bakıp komutun türünü söyler |
| `rtl/zinderv8_datapath.v` | Register'lar, ortak veri yolu ve ALU bağlantısı |
| `rtl/zinderv8_alu.v` | 10 işlem, N Z V C bayrakları |
| `rtl/instruction_memory.v` | 256 x 8 bit bellek |

## Komut seti

| Opcode | Komut | Opcode | Komut |
| --- | --- | --- | --- |
| `10` | LDA #sayı | `26` | INC |
| `11` | LDA adres | `27` | DEC |
| `20` | ADD adres | `30` | STA adres |
| `21` | SUB adres | `40` | JMP adres |
| `22` | AND adres | `41` | JZ adres |
| `23` | OR adres | `42` | JC adres |
| `24` | XOR adres | `50` / `51` | IN / OUT |
| `25` | NOT | `F0` | HALT |

## Çalıştırma

Gereken: [Icarus Verilog](https://github.com/steveicarus/iverilog) (Mac: `brew install icarus-verilog`)

```bash
./run_tests.sh
```

5 testbench çalışır, toplam 67 kontrol yapılır. Dalga dosyaları `build/` klasörüne yazılır, GTKWave ile açılabilir.

İşlemci testi bellekteki şu programı çalıştırır:

```
00: 10 05   LDA #05    AC = 05
02: 20 80   ADD $80    AC = 05 + 03 = 08
04: 21 81   SUB $81    AC = 08 - 01 = 07
06: 30 85   STA $85    M[85] = 07
08: F0      HALT
```

## Mevcut durum ve sonraki adımlar

- İşlemci üzerinde baştan sona denenen komutlar LDA #, ADD, SUB, STA ve HALT. Diğerleri yalnız çözücü ve ALU testlerinde kontrol edildi.
- IN ve OUT için kontrol sinyali üretiliyor ama dışarıya giriş/çıkış portu bağlı değil.
- Tasarım simülasyonda çalışıyor, henüz FPGA kartında denenmedi.
