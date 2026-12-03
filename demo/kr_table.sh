#!/bin/bash
# Sizing sweep of one candidate circuit, as a table sorted by PDP (Step 3b results).
#   bash demo/kr_table.sh inv_cmos        (also nand2_cmos, nor2_cmos, xor_tg8, mux_tg6, fa_tgab24, ...)
# Columns: k (width scale), r (P/N width ratio), worst delay, average power, PDP = P x tmax.
ROOT=$(cd "$(dirname "$0")/.." && pwd)
CSV=$ROOT/results/ngspice46_2026-11-16/step3b_sweep_1800mV.csv
cell=${1:-inv_cmos}
grep -q "^$cell," "$CSV" || { echo "no sweep rows for '$cell'; cells:"; cut -d, -f1 "$CSV" | sort -u | tail -n +2 | tr '\n' ' '; echo; exit 1; }

echo "Sizing sweep of $cell: 1.8 V, 27 C, FO4 load, Ngspice (TSMC 0.18 um BSIM3)"
grep -E "^(K_LIST|R_LIST)" "$ROOT/step3_cells/run_cells.py" | sed 's/^/  /'
echo "  widths: Wn = k x Wn,ref   Wp = k x Wp,ref x r/2   (reference X1: k = 1, r = 2), L = 0.2 um"
echo "  PDP = P_total x t_max;  wrong = outputs at the wrong level (must be 0)"
echo
grep "^$cell," "$CSV" | sort -t, -k13 -g | awk -F, '
  BEGIN { printf "%4s  %5s %5s  %9s  %8s  %8s  %5s\n", "rank", "k", "r", "tmax(ps)", "P(uW)", "PDP(fJ)", "wrong"
          print "  --------------------------------------------------------" }
  { mark = (NR == 1) ? "  <= chosen (minimum PDP)" : ""
    if ($6 + 0 == 1 && $7 + 0 == 2) mark = mark "  <= reference size"
    printf "%4d  %5s %5s  %9.1f  %8.2f  %8.2f  %5s%s\n", NR, $6, $7, $8, $12, $13, $18, mark }'
