# Detect Your Birthdate

A Verilog FSM that detects a birthdate, **27 February**, in a serial bit stream.

## Target Sequence
| Part | Value | Binary |
|------|-------|--------|
| Month | 2 | `0010` |
| Day | 27 | `11011` |

The detector looks for the 9-bit sequence **`001011011`**, received one bit per clock cycle, first bit on the left.

## Design
- Mealy FSM with nine states, `S0` to `S8`
- Each state records how many bits of the sequence have matched
- On a mismatch, the FSM keeps the longest partial match that is still valid

## Ports
| Port | Direction | Description |
|------|-----------|-------------|
| `clk` | Input | Clock, rising edge |
| `rst` | Input | Asynchronous, active-high reset |
| `din` | Input | Serial data |
| `detected` | Output | High when the last bit of the sequence is on `din` |

## State Transitions
| State | Matched | Next if `din=0` | Next if `din=1` |
|-------|---------|-----------------|-----------------|
| S0 | none | S1 | S0 |
| S1 | `0` | S2 | S0 |
| S2 | `00` | S2 | S3 |
| S3 | `001` | S4 | S0 |
| S4 | `0010` | S2 | S5 |
| S5 | `00101` | S1 | S6 |
| S6 | `001011` | S7 | S0 |
| S7 | `0010110` | S2 | S8 |
| S8 | `00101101` | S1 | S0 (`detected = 1`) |

## Files
| File | Description |
|------|-------------|
| `top_module.v` | Sequence detector |
| `testbench.v` | Applies a 20-bit test stream |

## Simulation
```bash
iverilog -o detector top_module.v testbench.v
vvp detector
```

## Waveform
![Simulation waveform](output.png)

`detected` goes high between 155 and 165 time units. The full sequence is complete at the rising edge at 165.

Because this is a Mealy output, `detected` follows `din` immediately. It should be read at the rising clock edge. The testbench prints values 1 time unit after the edge, so its console log shows the detection one row early.
