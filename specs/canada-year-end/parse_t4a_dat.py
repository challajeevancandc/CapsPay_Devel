#!/usr/bin/env python3
"""
Parse T4A .dat files per Equifax FMO23 specification.
Spec reference: specs/SPEC_T4_T4A_RL1_Calculation_Logic.md, Section 8.
"""
import sys
import os

# ── Common Fields (positions 1–800) ──────────────────────────────────
COMMON_FIELDS = [
    # (name, start, length, fmt)   — positions are 1-based in spec
    ("Record Type",              1,   1, "A/N"),
    ("Filler_2",                 2,   7, "A/N"),
    ("File ID",                  9,   3, "A/N"),
    ("Destination Code",        12,   1, "A/N"),
    ("Audit Code",              13,   5, "N"),
    ("Print Vendor Cust#",      18,   4, "A/N"),
    ("Consecutive Numbering",   22,   9, "A/N"),
    ("Print Vendor Filler",     31,   7, "N"),
    ("Equifax Employer Code",   38,  10, "N"),
    ("Equifax Employee PIN",    48,   8, "N"),
    ("Recipient Last Name",     56,  40, "A/N"),
    ("Recipient First Name",    96,  40, "A/N"),
    ("Recipient Initial",      136,   1, "A/N"),
    ("Filler_14",              137,  39, ""),
    ("Recipient Address 1",    176,  40, "A/N"),
    ("Recipient Address 2",    216,  40, "A/N"),
    ("Recipient City",         256,  40, "A/N"),
    ("Country Indicator",      296,   1, "N"),
    ("State/Province",         297,   2, "A/N"),
    ("ZIP/Postal Code",        299,  10, "A/N"),
    ("Foreign Province",       309,  23, "A/N"),
    ("Foreign Postal Code",    332,  15, "A/N"),
    ("Foreign Country",        347,  40, "A/N"),
    ("Payer Name",             387,  40, "A/N"),
    ("Payer Address 1",        427,  40, "A/N"),
    ("Payer Address 2",        467,  40, "A/N"),
    ("Payer City",             507,  40, "A/N"),
    ("Payer Country Ind",      547,   1, "N"),
    ("Payer State/Prov",       548,   2, "A/N"),
    ("Payer ZIP/Postal",       550,  10, "A/N"),
    ("Payer Foreign Prov",     560,  23, "A/N"),
    ("Payer Foreign Postal",   583,  15, "A/N"),
    ("Payer Foreign Country",  598,  40, "A/N"),
    ("Employee Status Code",   638,   1, "A/N"),
    ("Employer Contact",       639,  22, "A/N"),
    ("Contact Area Code",      661,   3, "N"),
    ("Contact Phone",          664,   8, "A/N"),
    ("Contact Extension",      672,   4, "N"),
    ("Mail Flag",              676,   1, "A/N"),
    ("Filler_40",              677,   1, "A/N"),
    ("Sort Key",               678,  10, "A/N"),
    ("Filler_42",              688,   1, "A/N"),
    ("Business Indicator",     689,   1, "A/N"),
    ("Filler_44",              690,   1, "A/N"),
    ("Filler_45",              691,   1, "A/N"),
    ("Filler_46",              692, 109, "A/N"),
]

# ── T4A Form-Specific Fields (positions 801+) ───────────────────────
T4A_FIELDS = [
    ("Form Type",              801,   5, "A/N"),
    ("Box 016 Pension",        806,  11, "N"),
    ("Box 018 Lump Sum",       817,  11, "N"),
    ("Box 020 Commissions",    828,  11, "N"),
    ("Box 022 Tax Deducted",   839,  11, "N"),
    ("Box 024 Annuities",      850,  11, "N"),
    ("Box 048 Fees/Services",  861,  11, "N"),
    ("Box 012 SIN",            872,   9, "N"),
    ("Box 013 Recipient BN",   881,  15, "A/N"),
    ("Box 061 Payer Acct#",    896,  15, "A/N"),
    ("Employer/Payer Name",    911,  40, "A/N"),
]

# 12 Other Info box/amount pairs: 3-digit box# + 11-digit amount
T4A_OTHER_INFO = []
pos = 951
for i in range(1, 13):
    T4A_OTHER_INFO.append((f"OtherInfo{i} Box#", pos, 3, "N"))
    T4A_OTHER_INFO.append((f"OtherInfo{i} Amount", pos + 3, 11, "N"))
    pos += 14

T4A_TAIL = [
    ("Print Vendor Filler", 1119,   6, "A/N"),
    ("Filler_81",           1125,   5, "N"),
    ("Filler_82",           1130,   8, "N"),
    ("Equifax Reserved 1",  1138,  29, "A/N"),
    ("Equifax Reserved 2",  1167,  29, "A/N"),
    ("Equifax Reserved 3",  1196,  29, "A/N"),
    ("Equifax Reserved 4",  1225,  29, "A/N"),
    ("Source File Name",    1254, 120, "A/N"),
    ("Source Line#",        1374,   8, "N"),
    ("Employee ID",         1382,  64, "A/N"),
    ("DPP Flag",            1446,   1, "A/N"),
]

# ── T4A Balancing Record ─────────────────────────────────────────────
T4A_BAL_FIELDS = [
    ("Record Type",           1,   1, "A/N"),
    ("Form Type",             2,   5, "A/N"),
    ("Tot Pension(016)",      7,  15, "N"),
    ("Tot Lump Sum(018)",    22,  15, "N"),
    ("Tot Commissions(020)", 37,  15, "N"),
    ("Tot Tax Deducted(022)",52,  15, "N"),
    ("Tot Annuities(024)",   67,  15, "N"),
    ("Tot Fees/Svc(048)",    82,  15, "N"),
]

T4A_BAL_OTHER = []
bal_pos = 97
for i in range(1, 13):
    T4A_BAL_OTHER.append((f"Tot OtherInfo{i}", bal_pos, 12, "N"))
    bal_pos += 12

T4A_BAL_TAIL = [
    ("Payer Acct# (BN)",   241,  15, "A/N"),
    ("Filler",              256, 661, "A/N"),
    ("Equifax Filler",      917, 350, "A/N"),
]


def extract(line, start_1based, length):
    """Extract field from line using 1-based position."""
    idx = start_1based - 1
    return line[idx:idx + length]


def fmt_dollars(raw):
    """Convert numeric string with 2 implied decimals to dollar string."""
    raw = raw.strip()
    if not raw or not raw.isdigit():
        return raw
    cents = int(raw)
    return f"${cents / 100:,.2f}"


def parse_data_record(line):
    """Parse a T4A data record (Record Type = 1)."""
    result = {}
    for name, start, length, fmt in COMMON_FIELDS:
        val = extract(line, start, length)
        result[name] = val
    for name, start, length, fmt in T4A_FIELDS:
        val = extract(line, start, length)
        result[name] = val
    for name, start, length, fmt in T4A_OTHER_INFO:
        val = extract(line, start, length)
        result[name] = val
    for name, start, length, fmt in T4A_TAIL:
        val = extract(line, start, length)
        result[name] = val
    return result


def parse_balancing_record(line):
    """Parse a T4A balancing record (Record Type = 3)."""
    result = {}
    for name, start, length, fmt in T4A_BAL_FIELDS:
        val = extract(line, start, length)
        result[name] = val
    for name, start, length, fmt in T4A_BAL_OTHER:
        val = extract(line, start, length)
        result[name] = val
    for name, start, length, fmt in T4A_BAL_TAIL:
        val = extract(line, start, length)
        result[name] = val
    return result


def print_data_record(rec, idx):
    """Pretty-print a data record."""
    print(f"\n{'='*80}")
    print(f"  DATA RECORD #{idx}")
    print(f"{'='*80}")

    # Key fields
    print(f"  Recipient:     {rec['Recipient Last Name'].strip()}")
    fn = rec['Recipient First Name'].strip()
    if fn:
        print(f"  First Name:    {fn}")
    ini = rec['Recipient Initial'].strip()
    if ini:
        print(f"  Initial:       {ini}")
    print(f"  Address:       {rec['Recipient Address 1'].strip()}")
    a2 = rec['Recipient Address 2'].strip()
    if a2:
        print(f"                 {a2}")
    print(f"  City:          {rec['Recipient City'].strip()}")
    ci = rec['Country Indicator'].strip()
    ci_label = {'1': 'US', '2': 'Canada', '3': 'Foreign'}.get(ci, ci)
    print(f"  Country:       {ci_label} ({ci})")
    print(f"  State/Prov:    {rec['State/Province'].strip()}")
    print(f"  ZIP/Postal:    {rec['ZIP/Postal Code'].strip()}")
    fp = rec['Foreign Province'].strip()
    if fp:
        print(f"  Foreign Prov:  {fp}")
    fpc = rec['Foreign Postal Code'].strip()
    if fpc:
        print(f"  Foreign Post:  {fpc}")
    fc = rec['Foreign Country'].strip()
    if fc:
        print(f"  Foreign Cntry: {fc}")

    print(f"  ---")
    print(f"  Payer:         {rec['Payer Name'].strip()}")
    print(f"  Payer Addr:    {rec['Payer Address 1'].strip()}")
    pa2 = rec['Payer Address 2'].strip()
    if pa2:
        print(f"                 {pa2}")
    print(f"  Payer City:    {rec['Payer City'].strip()}")
    pci = rec['Payer Country Ind'].strip()
    pci_label = {'1': 'US', '2': 'Canada', '3': 'Foreign'}.get(pci, pci)
    print(f"  Payer Country: {pci_label} ({pci})")
    print(f"  Payer St/Prov: {rec['Payer State/Prov'].strip()}")
    print(f"  Payer ZIP:     {rec['Payer ZIP/Postal'].strip()}")

    print(f"  ---")
    esc = rec['Employee Status Code'].strip()
    print(f"  Emp Status:    '{esc}' {'(Business)' if esc == 'B' else ''}")
    print(f"  Contact:       {rec['Employer Contact'].strip()}")
    print(f"  Phone:         {rec['Contact Area Code'].strip()}-{rec['Contact Phone'].strip()}")
    bi = rec['Business Indicator'].strip()
    print(f"  Business Ind:  '{bi}' {'(Business)' if bi == 'B' else ''}")

    print(f"  ---  T4A FORM FIELDS  ---")
    print(f"  Form Type:     '{rec['Form Type'].strip()}'")
    print(f"  Box 016 Pension:       {fmt_dollars(rec['Box 016 Pension'])}")
    print(f"  Box 018 Lump Sum:      {fmt_dollars(rec['Box 018 Lump Sum'])}")
    print(f"  Box 020 Commissions:   {fmt_dollars(rec['Box 020 Commissions'])}")
    print(f"  Box 022 Tax Deducted:  {fmt_dollars(rec['Box 022 Tax Deducted'])}")
    print(f"  Box 024 Annuities:     {fmt_dollars(rec['Box 024 Annuities'])}")
    print(f"  Box 048 Fees/Services: {fmt_dollars(rec['Box 048 Fees/Services'])}")
    print(f"  Box 012 SIN:           {rec['Box 012 SIN'].strip()}")
    print(f"  Box 013 Recipient BN:  {rec['Box 013 Recipient BN'].strip()}")
    print(f"  Box 061 Payer Acct#:   {rec['Box 061 Payer Acct#'].strip()}")
    print(f"  Employer Name(T4A):    {rec['Employer/Payer Name'].strip()}")

    # Other Info boxes — only print non-zero
    has_other = False
    for i in range(1, 13):
        box_key = f"OtherInfo{i} Box#"
        amt_key = f"OtherInfo{i} Amount"
        box_val = rec[box_key].strip()
        amt_val = rec[amt_key].strip()
        if box_val and box_val != '000' and box_val != '0':
            if not has_other:
                print(f"  --- Other Info ---")
                has_other = True
            print(f"  Box {box_val}: {fmt_dollars(amt_val)}")

    dpp = rec['DPP Flag'].strip()
    if dpp:
        print(f"  DPP Flag:      '{dpp}'")


def print_balancing_record(rec):
    """Pretty-print a balancing record."""
    print(f"\n{'='*80}")
    print(f"  BALANCING RECORD (Type 3)")
    print(f"{'='*80}")
    print(f"  Form Type:             '{rec['Form Type'].strip()}'")
    print(f"  Tot Pension(016):      {fmt_dollars(rec['Tot Pension(016)'])}")
    print(f"  Tot Lump Sum(018):     {fmt_dollars(rec['Tot Lump Sum(018)'])}")
    print(f"  Tot Commissions(020):  {fmt_dollars(rec['Tot Commissions(020)'])}")
    print(f"  Tot Tax Deducted(022): {fmt_dollars(rec['Tot Tax Deducted(022)'])}")
    print(f"  Tot Annuities(024):    {fmt_dollars(rec['Tot Annuities(024)'])}")
    print(f"  Tot Fees/Svc(048):     {fmt_dollars(rec['Tot Fees/Svc(048)'])}")
    print(f"  Payer Acct#:           {rec['Payer Acct# (BN)'].strip()}")

    # Other info totals — only print non-zero
    for i in range(1, 13):
        key = f"Tot OtherInfo{i}"
        val = rec[key].strip()
        if val and int(val) != 0:
            print(f"  Tot OtherInfo{i}:       {fmt_dollars(val)}")


def parse_file(filepath):
    """Parse an entire T4A .dat file."""
    basename = os.path.basename(filepath)
    print(f"\n{'#'*80}")
    print(f"  FILE: {basename}")
    print(f"  Size: {os.path.getsize(filepath):,} bytes")
    print(f"{'#'*80}")

    with open(filepath, 'r', encoding='utf-8', errors='replace') as f:
        lines = f.readlines()

    print(f"  Total lines: {len(lines)}")

    data_count = 0
    bal_count = 0
    issues = []

    for line_num, raw_line in enumerate(lines, 1):
        line = raw_line.rstrip('\r\n')
        if not line.strip():
            continue

        rec_type = line[0:1]
        if rec_type == '1':
            data_count += 1
            rec = parse_data_record(line)
            print_data_record(rec, data_count)

            # ── Validation checks ──
            form_type = rec['Form Type'].strip()
            if form_type != 'T4A':
                issues.append(
                    f"  Line {line_num}: Form Type is '{form_type}', expected 'T4A'"
                )

            sin = rec['Box 012 SIN'].strip()
            bn = rec['Box 013 Recipient BN'].strip()
            if sin and sin != '000000000' and bn:
                issues.append(
                    f"  Line {line_num} ({rec['Recipient Last Name'].strip()}): "
                    f"Both SIN ({sin}) and BN ({bn}) populated — "
                    f"T4A should use BN for corporations, SIN for individuals"
                )
            if not sin or sin == '000000000':
                if not bn:
                    issues.append(
                        f"  Line {line_num} ({rec['Recipient Last Name'].strip()}): "
                        f"Neither SIN nor BN populated"
                    )

            fees = rec['Box 048 Fees/Services'].strip()
            tax = rec['Box 022 Tax Deducted'].strip()
            if fees and int(fees) > 0 and tax and int(tax) == 0:
                issues.append(
                    f"  Line {line_num} ({rec['Recipient Last Name'].strip()}): "
                    f"Fees={fmt_dollars(fees)} but Tax Deducted=$0.00"
                )

            esc = rec['Employee Status Code'].strip()
            if esc != 'B':
                issues.append(
                    f"  Line {line_num} ({rec['Recipient Last Name'].strip()}): "
                    f"Employee Status Code is '{esc}', expected 'B' for T4A business"
                )

            # Check record length
            if len(line) < 1446:
                issues.append(
                    f"  Line {line_num}: Record length {len(line)}, "
                    f"expected >=1446 for T4A"
                )

        elif rec_type == '3':
            bal_count += 1
            rec = parse_balancing_record(line)
            print_balancing_record(rec)
        else:
            issues.append(
                f"  Line {line_num}: Unknown record type '{rec_type}'"
            )

    # ── Summary ──
    print(f"\n{'='*80}")
    print(f"  SUMMARY: {basename}")
    print(f"{'='*80}")
    print(f"  Data records:      {data_count}")
    print(f"  Balancing records: {bal_count}")

    if issues:
        print(f"\n  ISSUES FOUND ({len(issues)}):")
        for issue in issues:
            print(issue)
    else:
        print(f"\n  No issues found.")

    return data_count, bal_count, issues


if __name__ == '__main__':
    if len(sys.argv) < 2:
        print("Usage: python3 parse_t4a_dat.py <file1.dat> [file2.dat ...]")
        sys.exit(1)

    total_data = 0
    total_bal = 0
    all_issues = []

    for filepath in sys.argv[1:]:
        dc, bc, issues = parse_file(filepath)
        total_data += dc
        total_bal += bc
        all_issues.extend(issues)

    if len(sys.argv) > 2:
        print(f"\n{'#'*80}")
        print(f"  GRAND TOTAL: {total_data} data records, "
              f"{total_bal} balancing records, {len(all_issues)} issues")
        print(f"{'#'*80}")
