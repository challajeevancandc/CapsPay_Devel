"""Compare two Excel reports cell-by-cell.

Usage:
  python compare_reports.py                   # UAT vs generated V02
  python compare_reports.py V03               # UAT vs generated V03
  python compare_reports.py file1.xlsx file2.xlsx  # any two files

Default: compares UAT canada report_1.xlsx against generated_canada_report_v02.xlsx
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))

import pandas as pd

BASE_DIR = Path(__file__).parent.parent  # report-fix-package root
TOL = 0.005


def resolve_args():
    """Parse CLI args and return (file_a, file_b) paths."""
    uat = BASE_DIR / "UAT canada report_1.xlsx"
    if len(sys.argv) == 1:
        return uat, BASE_DIR / "generated_canada_report_v02.xlsx"
    if len(sys.argv) == 2:
        tag = sys.argv[1].lower()
        return uat, BASE_DIR / f"generated_canada_report_{tag}.xlsx"
    a, b = Path(sys.argv[1]), Path(sys.argv[2])
    if not a.is_absolute():
        a = BASE_DIR / a
    if not b.is_absolute():
        b = BASE_DIR / b
    return a, b


def load_sheet(path, sheet):
    return pd.read_excel(path, sheet_name=sheet,
                         keep_default_na=False, na_values=[''])


def vals_equal(a, b):
    if pd.isna(a) and pd.isna(b):
        return True
    if pd.isna(a) or pd.isna(b):
        return False
    if isinstance(a, (int, float)) and isinstance(b, (int, float)):
        return abs(float(a) - float(b)) <= TOL
    return str(a).strip() == str(b).strip()


def diff_keyed(uat_k, gen_k, both_keys, value_cols, id_label):
    """Compare cells for rows matched by key. Returns (count, by_col, samples)."""
    diffs_by_col = {}
    diff_count = 0
    samples = []
    for key in sorted(both_keys):
        ur = uat_k.loc[key]
        gr = gen_k.loc[key]
        if isinstance(ur, pd.DataFrame):
            ur = ur.iloc[0]
        if isinstance(gr, pd.DataFrame):
            gr = gr.iloc[0]
        for col in value_cols:
            uv, gv = ur.get(col), gr.get(col)
            if not vals_equal(uv, gv):
                diffs_by_col[col] = diffs_by_col.get(col, 0) + 1
                diff_count += 1
                if len(samples) < 30:
                    samples.append((col, key, uv, gv))
    print(f"\n  CELL DIFFS: {diff_count} across {len(diffs_by_col)} cols")
    if diffs_by_col:
        print(f"\n  Diffs by column:")
        for col, cnt in sorted(diffs_by_col.items(), key=lambda x: -x[1]):
            print(f"    {col}: {cnt}")
        print(f"\n  Sample diffs (first 30):")
        for col, k, uv, gv in samples:
            print(f"    {id_label}={k} [{col}]: UAT={uv!r}  GEN={gv!r}")
    else:
        print("  ALL CELLS MATCH")


def diff_positional(uat, gen, common_cols):
    """Fallback: compare row-by-row by position."""
    n = min(len(uat), len(gen))
    diffs_by_col = {}
    diff_count = 0
    samples = []
    for i in range(n):
        for col in common_cols:
            uv, gv = uat.iloc[i].get(col), gen.iloc[i].get(col)
            if not vals_equal(uv, gv):
                diffs_by_col[col] = diffs_by_col.get(col, 0) + 1
                diff_count += 1
                if len(samples) < 30:
                    samples.append((col, i, uv, gv))
    print(f"\n  CELL DIFFS (positional, {n} rows): {diff_count}")
    if diffs_by_col:
        print(f"\n  Diffs by column:")
        for col, cnt in sorted(diffs_by_col.items(), key=lambda x: -x[1]):
            print(f"    {col}: {cnt}")
        print(f"\n  Sample diffs (first 30):")
        for col, idx, uv, gv in samples:
            print(f"    row={idx} [{col}]: UAT={uv!r}  GEN={gv!r}")
    else:
        print("  ALL CELLS MATCH")
    if len(uat) != len(gen):
        diff = abs(len(uat) - len(gen))
        more = 'more' if len(uat) > len(gen) else 'fewer'
        print(f"\n  ROW COUNT DIFF: UAT has {diff} {more} rows")


def compare_cols(uat, gen):
    uat_c, gen_c = set(uat.columns), set(gen.columns)
    if uat_c != gen_c:
        print(f"\n  COLUMN DIFF:")
        if uat_c - gen_c:
            print(f"    UAT only: {uat_c - gen_c}")
        if gen_c - uat_c:
            print(f"    GEN only: {gen_c - uat_c}")
    else:
        print(f"  Columns: MATCH ({len(uat_c)} cols)")
    return sorted(uat_c & gen_c)


def print_key_diff(uat_keys, gen_keys, label):
    uat_only = uat_keys - gen_keys
    gen_only = gen_keys - uat_keys
    both = uat_keys & gen_keys
    print(f"\n  ROWS: UAT-only={len(uat_only)}, GEN-only={len(gen_only)}, "
          f"matched={len(both)}")
    if uat_only:
        print(f"\n  UAT-ONLY (first 10):")
        for k in sorted(uat_only)[:10]:
            print(f"    {k}")
    if gen_only:
        print(f"\n  GEN-ONLY (first 10):")
        for k in sorted(gen_only)[:10]:
            print(f"    {k}")
    return both


def compare_sheet1(file_a, file_b):
    print("\n" + "#" * 80)
    print("# SHEET1 COMPARISON (raw data)")
    print("#" * 80)
    uat = load_sheet(file_a, 'Sheet1')
    gen = load_sheet(file_b, 'Sheet1')
    print(f"\n  UAT: {uat.shape[0]} rows x {uat.shape[1]} cols")
    print(f"  GEN: {gen.shape[0]} rows x {gen.shape[1]} cols")
    common_cols = compare_cols(uat, gen)

    key_cols = ['Type', 'Eor_Employee_Id', 'tax_type_description',
                'Pay Date', 'Check Number', 'Work_State', 'Corp_Name']
    key_cols = [k for k in key_cols if k in common_cols]

    def make_key(row):
        return '|'.join(str(row.get(k, '')).strip()
                        if not pd.isna(row.get(k, '')) else ''
                        for k in key_cols)

    uat['_key'] = uat.apply(make_key, axis=1)
    gen['_key'] = gen.apply(make_key, axis=1)

    if uat['_key'].duplicated().sum() or gen['_key'].duplicated().sum():
        print(f"\n  Duplicate keys — sorting both sides for comparison")
        sort_cols = [c for c in ['Type', 'EOR', 'Eor_Employee_Id',
                     'tax_type_description', 'Pay Date', 'Check Number',
                     'Work_State', 'Corp_Name', 'Client_Id1', 'Invoice #',
                     'Canadian Gross'] if c in common_cols]
        uat = uat.sort_values(sort_cols).reset_index(drop=True)
        gen = gen.sort_values(sort_cols).reset_index(drop=True)
        diff_positional(uat, gen, common_cols)
        return

    both = print_key_diff(set(uat['_key']), set(gen['_key']), "key")
    value_cols = [c for c in common_cols if c not in key_cols]
    diff_keyed(uat.set_index('_key'), gen.set_index('_key'),
               both, value_cols, "Key")


def compare_sheet2(file_a, file_b):
    print("\n" + "#" * 80)
    print("# SHEET2 COMPARISON (form flags)")
    print("#" * 80)
    uat = load_sheet(file_a, 'Sheet2')
    gen = load_sheet(file_b, 'Sheet2')
    print(f"\n  UAT: {uat.shape[0]} rows x {uat.shape[1]} cols")
    print(f"  GEN: {gen.shape[0]} rows x {gen.shape[1]} cols")
    common_cols = compare_cols(uat, gen)

    key_col = 'eor_employee_id'
    if key_col not in common_cols:
        print(f"  WARNING: {key_col} not found. Positional comparison.")
        diff_positional(uat, gen, common_cols)
        return

    both = print_key_diff(set(uat[key_col]), set(gen[key_col]), key_col)
    value_cols = [c for c in common_cols if c != key_col]
    diff_keyed(uat.set_index(key_col), gen.set_index(key_col),
               both, value_cols, "Emp")


def main():
    file_a, file_b = resolve_args()
    print("=" * 80)
    print("COMPARE EXCEL REPORTS")
    print(f"  A: {file_a.name}")
    print(f"  B: {file_b.name}")
    print("=" * 80)
    for f in [file_a, file_b]:
        if not f.exists():
            print(f"ERROR: {f.name} not found")
            sys.exit(1)
    compare_sheet1(file_a, file_b)
    compare_sheet2(file_a, file_b)
    print("\n" + "=" * 80)
    print("COMPARISON COMPLETE")
    print("=" * 80)


if __name__ == "__main__":
    main()
