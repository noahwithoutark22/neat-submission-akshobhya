# Recurrent SNN 96-256-2: ABC-searched neuron netlists, 7x32 one-hot row select

Team **Akshobhya**, member Yash Dubey.

This entry is built on the NEAT baseline (`submissions/baseline` of the challenge repository, Apache-2.0) and credits
it fully. **The trained network, its weights, the seeds, the training and the read-out fit are the baseline's and are
not touched.** What we changed is the circuit that computes them, to draw less power. The outputs are bit-identical to
the baseline's on all three full test blocks, so the score is the baseline's, 0.7259 (0.725903 unrounded). We make no
accuracy claim.

| | baseline | this entry |
|---|---|---|
| score (mean test R²) | 0.7259 | 0.7259 (same outputs, bin for bin) |
| average power, mean of 3 sessions | 5.99 µW | **4.94 µW** (-17.5 %) |
| cells | 260 250 | 250 867 |
| die | 7.13 mm² at 20 % | 6.22 mm² at 22 % |

Per session (power of the routed circuit over the first 5000 test bins, `flow/measure.sh`):

| session | baseline µW | this entry µW | change |
|---|---|---|---|
| indy_20160622_01 | 7.15 | 5.856 | -18.1 % |
| indy_20160630_01 | 5.35 | 4.429 | -17.2 % |
| indy_20170131_02 | 5.47 | 4.539 | -17.0 % |
| **mean** | **5.99** | **4.941** | **-17.5 %** |

The baseline figures are the published ones. We re-measured the baseline ourselves on indy_20160630_01 only: 5.347 µW
(published 5.345 µW), so our environment matches the official one. The numbers of this entry are those of the
repository's own `evaluate/evaluate.sh` ([`evaluation/report.md`](evaluation/report.md), [`evaluation/results.json`](evaluation/results.json)):
eligible, the synthesis view equals the RTL, real time is met, the routed circuit equals the RTL on all sessions,
setup and hold are met at all nine corners, 22 % utilisation accepted at the first attempt (hold margin 0.3 ns).

## What changed

Three changes, all in how the circuit is built. The architecture (96 inputs, two recurrent networks of 128 neurons,
14-bit saturating membranes, one adder per neuron, hardwired ROM columns, three read-out integrators per axis, high-pass,
`dlclkp` clock gating, 200 ns clock) is the baseline's; see the baseline's README in the challenge
repository for it.

1. **New neuron netlists** (`rtl/neat_neuron.v`, module `neat_nrn`, the largest gain). The baseline maps the neuron
   datapath (`pipeline/cells/neuron.v`) onto drive-1 cells with LibreLane's `AREA_0` ABC script: 135, 128 and 124 cells
   for the leak shifts 4, 5 and 6. We looked for a different mapping of the same function that switches less. We
   captured the real waveforms at the ports of 18 neurons of the routed baseline (gate-level simulation with SDF),
   replayed them into candidate netlists and ran OpenSTA power on each, 9 s per candidate. Candidates were made with
   random ABC recipes on the exact reference function, and each was proven equal to `neuron.v` by the SAT proof of
   `pipeline/cells/prove.sh`. The best recipe (`pipeline/cells/LOWPOWER.abc`) gives netlists of 108, 110 and 111 cells.
   The replay predicted -34 % on the neuron cells; the routed circuit gave -12 % of the whole power.
   *The netlist in `rtl/neat_neuron.v` is the artefact.* The recipe contains `&deepsyn -T 3`, a time-limited search,
   so running it again need not give the same netlist, and `pipeline/cells/make_netlists.sh` (unchanged from the
   baseline, it uses `AREA_0.abc`) reproduces the baseline's netlist, not ours. `prove.sh` is the check that applies
   to ours: it proves each of the three netlists equal to `neuron.v`.
2. **Row codes split 7 x 32 instead of 14 x 16** (`NEAT_RB` in `rtl/gen/<session>/neat_config.vh`, parametrised in
   `rtl/neat_decoder.v` and in `pipeline/gen_rtl.py`). A weight row is still selected by two registered one-hot codes,
   ra = row / 32 and rb = row % 32. A toy model of the code lines predicted 7-18 % fewer row-code gate toggles per bin; on its own the change measured -1.2 % total, with the buffers down by 0.08 µW. With
   `ROW_B = 16` in `gen_rtl.py` the files are the baseline's byte for byte. `gen_rtl.py` changes only how the Verilog
   is written, not a value it writes: `evaluate/regenerate.sh` reproduces all generated files (`evaluation/regenerate.json`).
3. **Declared utilisation 22 %** (`submission.json`) instead of 20 %. The layout is accepted first time, with more hold
   slack (+19 ps against +7 ps at the worst corner) and 4 910 hold delay cells instead of 7 295 for the same design at 20 %.

## Power by class, indy_20160630_01 (`flow/tools/power_by_class.py`)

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
| **total (sum of the rows)** | 5.368 | 4.445 |
| `power.json` (root-clock corrected) | **5.347** | **4.429** |

How each step contributed on this session (one change at a time, 20 % unless stated, `power.json`):

| design | µW | vs baseline 5.347 |
|---|---|---|
| neuron netlists alone | 4.708 | -11.95 % |
| row split 7 x 32 alone | 5.285 | -1.16 % |
| both | 4.612 | -13.75 % |
| both, at 22 % utilisation (this entry) | 4.429 | -17.2 % |

Flip-flops and the clock trees did not change; the gain is in logic, buffers and hold cells.

## What did not work

Measured on indy_20160630_01 with the same flow:

- **A clock gate every 32 neurons instead of every 128** (membranes): +3.9 % (5.556 µW). The extra gated trees (+0.05 µW),
  hold cells (+0.09 µW) and logic (+0.06 µW) cost more than they saved.
- **The best netlist per leak shift** (a search over 400 candidates, one recipe per shift) instead of one recipe for
  all three: +0.4 % (4.629 against 4.612 µW). The replay proxy predicted -4 % on the neurons; the routed circuit
  gained -1.8 % on logic and lost it again in buffers and hold cells. The proxy has an error of 5-9 %, which is as
  large as the differences between good candidates.
- **24 % utilisation** with the stack: accepted only with a hold margin of 0.5 ns, and 5.3 % *worse* than 20 % (11 252
  hold delay cells against 7 295; mean of the three sessions 5.42 µW). 22 % was better than 20 %; 24 % was worse.
- **26 % utilisation**: global routing did not converge in reasonable time (we stopped it).
- **Utilisation alone on the baseline** (RTL unchanged): 22 % -0.6 %, 24 % -1.25 %. With the new netlists the gain from
  22 % is larger (-4.0 % on every session), mostly from fewer hold delay cells.

## Checks (all run with the repository's scripts)

- `evaluate/subm.py --check .`: valid.
- All three full test blocks, simulated as the synthesis view (`tb/run_rtl.sh --synth-view`), give the baseline's
  outputs bin for bin: 132 745, 107 444 and 52 116 bins identical, every result in time. `evaluate.sh` shows that the
  synthesis view gives the outputs of the RTL on all three sessions, and the RTL score is the baseline's, 0.725903.
- `evaluate/regenerate.sh`: the regenerated files are identical for all three sessions (run on the 20 % copy of this
  design, which differs from this folder in `submission.json` only).
- `evaluate/evaluate.sh`: [`evaluation/report.md`](evaluation/report.md). One informational note: clock slew at the slowest corner
  (`max_ss_100C_1v60`) is above the 0.75 ns limit on the root clock port and on two clock-gate pins; the report lists it
  as not rejecting a layout.
- The gate-level simulation of the routed circuit equals the golden outputs on the first 5000 bins of each session.
- Everything was run in the Docker environment of `env/SETUP.md` (LibreLane 3.0.16) on an Intel Core Ultra 9 285.
  The hardened layouts reproduced exactly (same cells, die and hold slack) in a second folder on this machine.

## Files

As the baseline's (see its README), with these differences:

| Path | Contents |
|---|---|
| `submission.json` | team, member, clock 200 ns, utilisation 22 %, the affine read-out constants of each session |
| `rtl/neat_neuron.v` | the neuron datapath: the code, and under `NEAT_SYNTH` our netlists (108 / 110 / 111 drive-1 cells) |
| `rtl/neat_decoder.v` | the baseline core, with the row split `NEAT_RB` parametrised |
| `rtl/gen/<session>/` | generated; `neat_config.vh` has `NEAT_RB 32`, `neat_weights.vh` the ROM columns for the 7 x 32 codes |
| `pipeline/gen_rtl.py` | the baseline's, with `ROW_B = 32` (the only change: how the Verilog is written) |
| `pipeline/cells/LOWPOWER.abc` | the ABC recipe that gave our netlists (time-limited, see above) |
| `evaluation/` | the report and results of `evaluate/evaluate.sh`, and the result of `regenerate.sh` |
| `models/`, `pipeline/*.py` (other) | the baseline's, unchanged |

## Licence

Apache-2.0, as the baseline (see `LICENSE`).
