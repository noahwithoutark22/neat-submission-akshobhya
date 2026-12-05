# Recurrent SNN 96-256-2: ABC-searched neuron netlists, 7x32 one-hot row select

**Team Akshobhya** · Yash Dubey · NEAT Open Hardware Challenge · Apache-2.0

This entry keeps the trained network of the NEAT baseline and rebuilds the circuit that computes it. The weights, the
seeds, the training and the read-out fit are the baseline's and are untouched. Every output is bit-identical to the
baseline's on all three full test blocks, so the accuracy is the baseline's. We make no accuracy claim; the change is in
the circuit.

| | baseline | this entry |
|---|---|---|
| score (mean test R²) | 0.7259 | 0.7259 (0.725903 unrounded, same outputs bin for bin) |
| average power, mean of 3 sessions | 5.99 µW | **4.94 µW** (-17.5 %) |
| standard cells | 260 250 | 250 867 |
| die | 7.13 mm² at 20 % utilisation | 6.22 mm² at 22 % utilisation |

## Contents

1. [Results](#1-results)
2. [What changed](#2-what-changed)
3. [Power analysis](#3-power-analysis)
4. [What did not work](#4-what-did-not-work)
5. [Verification](#5-verification)
6. [Repository layout](#6-repository-layout)
7. [Reproducing the results](#7-reproducing-the-results)
8. [Credits and licence](#8-credits-and-licence)

## 1. Results

Power of the routed circuit over the first 5000 test bins of each session (`flow/measure.sh`), 200 ns clock:

| session | baseline µW | this entry µW | change |
|---|---|---|---|
| indy_20160622_01 | 7.15 | 5.856 | -18.1 % |
| indy_20160630_01 | 5.35 | 4.429 | -17.2 % |
| indy_20170131_02 | 5.47 | 4.539 | -17.0 % |
| **mean** | **5.99** | **4.941** | **-17.5 %** |

The baseline figures are the published ones. We re-measured the baseline on indy_20160630_01 only and obtained
5.347 µW (published 5.345 µW), so our environment reproduces the official one.

The figures of this entry are those of the challenge repository's own `evaluate/evaluate.sh`
([`evaluation/report.md`](evaluation/report.md), [`evaluation/results.json`](evaluation/results.json)): the entry is
eligible, the synthesis view equals the RTL, every result is in time, the routed circuit equals the RTL on all
sessions, and setup and hold are met at all nine corners. The layout at 22 % utilisation was accepted at the first
attempt with the default hold margin of 0.3 ns.

## 2. What changed

Three changes, all in how the circuit is built. The architecture is the baseline's and is described in its README: 96
inputs, two recurrent networks of 128 leaky integrate-and-fire neurons, 14-bit saturating membranes, one adder per
neuron, hardwired ROM columns, three read-out integrators per axis, a high-pass, `dlclkp` clock gating and a 200 ns
clock.

### 2.1 New neuron netlists

Files: `rtl/neat_neuron.v` (module `neat_nrn`), `pipeline/cells/LOWPOWER.abc`.

The baseline maps the neuron datapath (`pipeline/cells/neuron.v`) onto drive-1 cells with the `AREA_0` ABC script of
LibreLane, giving 135, 128 and 124 cells for the leak shifts 4, 5 and 6. We searched for a mapping of the same
function that switches less:

1. We captured the real signals at the ports of 18 neurons of the routed baseline (gate-level simulation with SDF).
2. We generated candidate netlists with random ABC recipes applied to the exact reference function.
3. We replayed the captured signals into each candidate and computed its power with OpenSTA, 9 s per candidate.
4. We proved each kept candidate equal to `neuron.v` for every input (SAT proof, `pipeline/cells/prove.sh`).

The best recipe gives netlists of 108, 110 and 111 cells. The replay predicted -34 % on the neuron cells; the routed
circuit gave -12 % of the total power.

> **The netlist in `rtl/neat_neuron.v` is the artefact.** The recipe contains `&deepsyn -T 3`, a time-limited search,
> so running it again need not give the same netlist. `pipeline/cells/make_netlists.sh` is unchanged from the baseline
> and uses `AREA_0.abc`, so it reproduces the baseline's netlist, not ours. `prove.sh` is the check that applies to
> ours: it proves each of the three netlists equal to `neuron.v`.

### 2.2 Row select split 7 x 32 instead of 14 x 16

Files: `rtl/neat_decoder.v`, `pipeline/gen_rtl.py`, `rtl/gen/<session>/neat_config.vh` (`NEAT_RB`).

A weight row is still selected by two registered one-hot codes, ra = row / 32 and rb = row % 32. A simple model of the
code lines predicted 7-18 % fewer row-code gate toggles per bin. On its own the change measured -1.2 % of the total
power, with the buffers down by 0.08 µW. With `ROW_B = 16` in `gen_rtl.py` the generated files are the baseline's byte
for byte. `gen_rtl.py` changes only how the Verilog is written, never a value it writes:
`evaluate/regenerate.sh` reproduces all generated files (`evaluation/regenerate.json`).

### 2.3 Declared utilisation 22 %

File: `submission.json`.

Compared with 20 %, the layout has 4 910 hold delay cells instead of 7 295 and more hold slack (+19 ps against +7 ps at
the worst corner). It reduced the power by 4.0 % on every session.

## 3. Power analysis

By class of cell on indy_20160630_01 (`flow/tools/power_by_class.py`, µW):

| class | baseline, 20 % | this entry, 22 % |
|---|---|---|
| logic | 2.532 | 1.943 |
| buffers and inverters | 1.049 | 0.817 |
| gated clock trees | 0.749 | 0.732 |
| flip-flops | 0.726 | 0.730 |
| hold delay cells | 0.257 | 0.157 |
| root clock tree | 0.037 | 0.048 |
| clock gates | 0.011 | 0.012 |
| fill, tap and decap | 0.006 | 0.006 |
| **sum of the rows** | 5.368 | 4.445 |
| **`power.json`** (root-clock corrected) | **5.347** | **4.429** |

Flip-flops and clock trees did not change. The gain is in logic, buffers and hold cells.

Contribution of each step on the same session (one change at a time, 20 % unless stated, `power.json`):

| design | µW | vs baseline 5.347 |
|---|---|---|
| neuron netlists alone | 4.708 | -11.95 % |
| row split 7 x 32 alone | 5.285 | -1.16 % |
| both | 4.612 | -13.75 % |
| both, at 22 % utilisation (this entry) | 4.429 | -17.2 % |

## 4. What did not work

Measured on indy_20160630_01 with the same flow:

| attempt | result |
|---|---|
| A membrane clock gate every 32 neurons instead of every 128 | +3.9 % (5.556 µW). The extra gated trees (+0.05 µW), hold cells (+0.09 µW) and logic (+0.06 µW) cost more than they saved. |
| The best netlist per leak shift (400 candidates, one recipe per shift) instead of one recipe for all three | +0.4 % (4.629 against 4.612 µW). The replay predicted -4 % on the neurons; the routed circuit gained -1.8 % on logic and lost it again in buffers and hold cells. The replay has an error of 5-9 %, as large as the differences between good candidates. |
| 24 % utilisation with the new netlists | Accepted only with a hold margin of 0.5 ns, and 5.3 % worse than 20 % (11 252 hold delay cells against 7 295; mean of the three sessions 5.42 µW). |
| 26 % utilisation | Global routing did not converge in reasonable time; we stopped it. |
| Utilisation alone on the baseline (RTL unchanged) | 22 % -0.6 %, 24 % -1.25 %. With the new netlists the gain at 22 % is larger, mostly from fewer hold delay cells. |

## 5. Verification

All checks use the challenge repository's scripts.

- `evaluate/subm.py --check`: valid.
- Bit-exactness: the full test blocks simulated as the synthesis view (`tb/run_rtl.sh --synth-view`) give the
  baseline's outputs bin for bin (132 745, 107 444 and 52 116 bins identical, every result in time). `evaluate.sh`
  shows that the synthesis view equals the RTL on all three sessions, and the RTL score is the baseline's, 0.725903.
- `evaluate/regenerate.sh`: the regenerated files are identical for all three sessions (run on the 20 % copy of this
  design, which differs from this folder in `submission.json` only).
- `evaluate/evaluate.sh`: eligible, 4.941 µW, 250 867 cells ([`evaluation/report.md`](evaluation/report.md)). One
  informational note: the clock slew at the slowest corner (`max_ss_100C_1v60`) is above the 0.75 ns limit on the root
  clock port and on two clock-gate pins. The report lists it as not rejecting a layout.
- The gate-level simulation of the routed circuit equals the golden outputs on the first 5000 bins of each session.
- Environment: the Docker setup of `env/SETUP.md` (LibreLane 3.0.16) on an Intel Core Ultra 9 285. The hardened
  layouts reproduced exactly (same cells, die and hold slack) in a second folder on the same machine.

## 6. Repository layout

The layout is the baseline's (see its README). Files that differ:

| path | contents |
|---|---|
| `submission.json` | team, member, 200 ns clock, 22 % utilisation, affine read-out constants of each session |
| `rtl/neat_neuron.v` | the neuron datapath: the code, and under `NEAT_SYNTH` our netlists (108 / 110 / 111 drive-1 cells) |
| `rtl/neat_decoder.v` | the baseline core with the row split (`NEAT_RB`) parametrised |
| `rtl/gen/<session>/` | generated files: `neat_config.vh` (`NEAT_RB 32`), `neat_weights.vh` (ROM columns for the 7 x 32 codes), `neat_weights.hex`, `affine.json` |
| `pipeline/gen_rtl.py` | the baseline's, with `ROW_B = 32`; the only change is how the Verilog is written |
| `pipeline/cells/LOWPOWER.abc` | the ABC recipe that produced our netlists (time-limited, see 2.1) |
| `evaluation/` | report and results of `evaluate/evaluate.sh`, and the result of `regenerate.sh` |
| `models/`, other `pipeline/` files | the baseline's, unchanged |

## 7. Reproducing the results

From the root of the challenge repository, after `source env/env.sh`, with this repository copied to `mysub/`:

    "$NEAT_PYTHON" evaluate/subm.py --check mysub
    mysub/pipeline/run_pipeline.sh generate indy_20160630_01        # regenerates rtl/gen/ (identical files)
    tb/run_rtl.sh mysub indy_20160630_01 data/streams/indy_20160630_01/test_full.hex work/out630
    mysub/pipeline/cells/prove.sh work/cells                        # SAT proof of the three neuron netlists
    flow/harden.sh mysub indy_20160630_01 work/h630 && flow/measure.sh mysub indy_20160630_01 work/h630/runs/accepted work/m630
    evaluate/evaluate.sh mysub work/eval                            # everything, about 17 hours

## 8. Credits and licence

- The network, weights, training pipeline, read-out fit, architecture and the evaluation flow are those of the NEAT
  baseline (`submissions/baseline` of the challenge repository, Apache-2.0). This entry changes the circuit only.
- Tools: LibreLane 3.0.16 (Yosys, ABC, OpenROAD), OpenSTA, Icarus Verilog and the SkyWater sky130 PDK.
- Licence: Apache-2.0, as the baseline (see `LICENSE`).
