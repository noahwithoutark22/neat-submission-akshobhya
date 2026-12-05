# Evaluation: Akshobhya: baseline network, lower-power circuit: new neuron netlists, 7x32 row codes

Score (mean test R²): **0.7259**. Average power (mean of the sessions): **4.941 µW** (limit 10 µW). Eligible: **yes**.

Layout: 250 867 standard cells with 1.793 mm² of area, on a die of 6.22 mm² at 22 % utilisation. Hold margin of the timing repair: 0.3 ns. Worst slack at the typical corner (tt, 1.8 V, 25 °C): setup 118.46 ns, hold 0.33 ns. Over all nine corners: setup 117.07 ns (max_ss_100C_1v60), hold 0.02 ns (max_ff_n40C_1v95).

Place and route: run u22 accepted after 117 min.

Slow signal edges (slew violations) on clock pins and on pins of memory blocks, at the nine corners. They are reported and do not reject a layout. Found: 3 clock pins and 0 pins of memory blocks with a violation at one corner or more. At the typical corner with nominal parasitics: 1 clock pin and 0 pins of memory blocks, of 2498 pins with a violation in the whole design. The worst, each at its worst corner:

| pin | cell | corner | slew ns | limit ns |
|---|---|---|---|---|
| clk | port | max_ss_100C_1v60 | 1.541 | 0.750 |
| g_hp.u_icg_hp/CLK | sky130_fd_sc_hd__dlclkp_1 | max_ss_100C_1v60 | 0.824 | 0.750 |
| u_icg_o/CLK | sky130_fd_sc_hd__dlclkp_1 | max_ss_100C_1v60 | 0.824 | 0.750 |

Accuracy and checks, on the whole test block (the empty-stream check and the zero-image run on 5000 bins; the zero-image R² is information for the committee):

| session | R² | R² x | R² y | synthesis view = RTL | real time | empty R² | zero-image R² |
|---|---|---|---|---|---|---|---|
| indy_20160622_01 | 0.7636 | 0.765 | 0.762 | yes | yes | -0.002 | -0.002 |
| indy_20160630_01 | 0.6387 | 0.549 | 0.728 | yes | yes | -0.008 | 0.000 |
| indy_20170131_02 | 0.7754 | 0.779 | 0.772 | yes | yes | -0.006 | 0.000 |

Power, on the first 5000 test bins of the routed circuit:

| session | power µW | leakage µW | energy/bin nJ | cycles/bin | latency max µs | routed circuit = RTL |
|---|---|---|---|---|---|---|
| indy_20160622_01 | 5.856 | 0.695 | 23.423 | 42.1 | 12.6 | yes |
| indy_20160630_01 | 4.429 | 0.694 | 17.717 | 31.6 | 8.6 | yes |
| indy_20170131_02 | 4.539 | 0.697 | 18.158 | 32.0 | 12.4 | yes |

Activity per bin: the power window (the routed circuit, first 5000 bins) and the whole test block (the synthesis view).

| session | cycles/bin window | cycles/bin block | active µs/bin window | active µs/bin block |
|---|---|---|---|---|
| indy_20160622_01 | 42.1 | 39.2 | 8.42 | 7.83 |
| indy_20160630_01 | 31.6 | 30.6 | 6.32 | 6.13 |
| indy_20170131_02 | 32.0 | 30.3 | 6.39 | 6.05 |

Lint of the Verilog files outside rtl/gen/: nothing to inspect.
Files over 1 MB or binary in pipeline/ and in rtl/ outside rtl/gen/, for the committee: none.
