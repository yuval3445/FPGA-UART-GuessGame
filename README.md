# UART Communication System & Guessing Game on FPGA

A UART transmitter and receiver written in VHDL, plus a small guessing game that you play over the UART. I built it in Quartus and ran it on a Terasic DE0 FPGA board.

## How the game works

You send a byte from a serial terminal and the FPGA replies with one character:

| Reply | Meaning |
|---|---|
| `>` | Your guess is lower than the secret value, so guess higher |
| `<` | Your guess is higher than the secret value, so guess lower |
| `*` | Correct, you win |
| `!` | You ran out of tries, you lose |

The secret value comes from an 8-bit counter that runs freely, and it gets captured when the first byte arrives. So it depends on when you start playing. That first byte also counts as your first guess. You get 7 wrong guesses, and the next byte you send after a win or a loss starts a new round.

The board shows what is going on. `HEX0` and `HEX1` show your last guess in hex, `HEX2` shows the tries left, and the RGB LED is blue while the FPGA waits for a guess, green after a win and red after a loss. The speaker plays a different tone for "higher", "lower" and "win".

## UART settings

| Parameter | Value |
|---|---|
| Baud rate | 9600 |
| Frame | 8 data bits, no parity, 1 stop bit (8N1) |
| Bit order | LSB first |
| System clock | 50 MHz |

The clock frequency and baud rate are generics or constants (`clockfreq` and `baud` in `receiver.vhd`, `clk_freq` and `baudrate` in `Timer.vhd`), so changing them means editing one line in each file.

## Design

```
                 +-------------------------------------------+
   rx  --------> | receiver  -->  game_controller  --> transmitter --> tx
                 |                    |   |   |              |
                 +--------------------|---|---|--------------+
                                      |   |   |
                                 sound_gen | hex_to_7seg x3
                                  (speaker) | RGB LED
```

### Transmitter

The transmitter is built from small blocks that a Moore FSM controls.

| File | What it does |
|---|---|
| `moore_SMC.vhd` | 7-state Moore FSM: idle, start bit, data bits, stop bit |
| `Timer.vhd` | Baud-rate timer that gives one pulse per bit period |
| `dcount.vhd` | 3-bit data counter that flags the last bit |
| `shift_reg.vhd` | 8-bit shift register with parallel load |
| `sedrFF.vhd` | Flip-flop with set, reset and enable that drives the `tx` line |
| `transmitter.vhd` | Wires the blocks together and turns the trigger input into a single send pulse |

### Receiver

`receiver.vhd` is one 11-state FSM. It synchronizes `rx` to the system clock, detects the start bit and checks it again in the middle of the bit, then samples each data bit in the middle of its period. After the last data bit it checks the stop bit. If the line is still low at that point, it treats this as a framing error and waits in a separate state until the line goes high again. When a byte arrives it raises a new-data pulse (`dout_new`) and a ready flag.

### Game and outputs

| File | What it does |
|---|---|
| `game_controller.vhd` | 6-state FSM: init, wait for guess, check, send feedback, win, lose |
| `sound_gen.vhd` | Speaker tone generator, one tone per mode |
| `hex_to_7seg.vhd` | Hex digit to 7-segment decoder |
| `uart_top.vhd` | Top level that connects everything |

## Hardware and tools

- Terasic DE0 board (50 MHz clock)
- Quartus for synthesis and programming, ModelSim for simulation
- A PC serial terminal connected to the board's `rx` and `tx` pins

## Running it

1. Create a Quartus project with `uart_top` as the top-level entity, add all the `.vhd` files, and set the pin assignments for `clk`, `resetN`, `rx`, `tx`, `hex0` to `hex2`, `speaker` and the three LEDs to match your board.
2. Compile and program the DE0.
3. Open a serial terminal at 9600 baud, 8N1, no flow control.
4. Send any character to start a round, then keep sending guesses and read the replies.

## Files

```
*.vhd       VHDL sources (11 files, top level is uart_top.vhd)
README.md   This file
```

Quartus project files, testbenches and images can go in their own folders (`quartus/`, `sim/`, `docs/`) later.

## What I would improve

- Add a self-checking testbench for the transmitter and receiver.
- Use a two-flop synchronizer on `rx` to lower the metastability risk.
- Add parity and make the baud rate configurable from the top level.
- Replace `std_logic_unsigned` with `numeric_std`.

## Author

Yuval Palombo, Computer Engineering student at Ruppin Academic Center.
