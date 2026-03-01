"""FMO23 T4A form-specific field definitions (pos 801-1618) and balancing record."""
from dat_parser import FieldDef

# T4A detail record fields (positions 801-1618)
# Source: SPEC_08b section 8.4
# Key differences: 11-digit amounts, 3-digit box codes, no province field
T4A_FIELDS = [
    FieldDef("form_type",             801,   5, "A/N"),
    FieldDef("pension",               806,  11, "N",    box="016"),
    FieldDef("lump_sum",              817,  11, "N",    box="018"),
    FieldDef("commissions",           828,  11, "N",    box="020"),
    FieldDef("income_tax_deducted",   839,  11, "N",    box="022"),
    FieldDef("annuities",             850,  11, "N",    box="024"),
    FieldDef("fees_for_services",     861,  11, "N",    box="048"),
    FieldDef("sin",                   872,   9, "N",    box="012"),
    FieldDef("recipient_bn",          881,  15, "A/N",  box="013"),
    FieldDef("payer_account_number",  896,  15, "A/N",  box="061"),
    FieldDef("employer_payer_name",   911,  40, "A/N"),
    # Other Info 1-12: each is 3-digit box code + 11-digit amount = 14 bytes
    FieldDef("other_info_01_code",    951,   3, "N"),
    FieldDef("other_info_01_amt",     954,  11, "N"),
    FieldDef("other_info_02_code",    965,   3, "N"),
    FieldDef("other_info_02_amt",     968,  11, "N"),
    FieldDef("other_info_03_code",    979,   3, "N"),
    FieldDef("other_info_03_amt",     982,  11, "N"),
    FieldDef("other_info_04_code",    993,   3, "N"),
    FieldDef("other_info_04_amt",     996,  11, "N"),
    FieldDef("other_info_05_code",   1007,   3, "N"),
    FieldDef("other_info_05_amt",    1010,  11, "N"),
    FieldDef("other_info_06_code",   1021,   3, "N"),
    FieldDef("other_info_06_amt",    1024,  11, "N"),
    FieldDef("other_info_07_code",   1035,   3, "N"),
    FieldDef("other_info_07_amt",    1038,  11, "N"),
    FieldDef("other_info_08_code",   1049,   3, "N"),
    FieldDef("other_info_08_amt",    1052,  11, "N"),
    FieldDef("other_info_09_code",   1063,   3, "N"),
    FieldDef("other_info_09_amt",    1066,  11, "N"),
    FieldDef("other_info_10_code",   1077,   3, "N"),
    FieldDef("other_info_10_amt",    1080,  11, "N"),
    FieldDef("other_info_11_code",   1091,   3, "N"),
    FieldDef("other_info_11_amt",    1094,  11, "N"),
    FieldDef("other_info_12_code",   1105,   3, "N"),
    FieldDef("other_info_12_amt",    1108,  11, "N"),
    FieldDef("print_vendor_filler",  1119,   6, "A/N"),
    FieldDef("pv_filler_81",         1125,   5, "A/N"),
    FieldDef("pv_filler_82",         1130,   8, "A/N"),
    FieldDef("equifax_reserved_1",   1138,  29, "A/N"),
    FieldDef("equifax_reserved_2",   1167,  29, "A/N"),
    FieldDef("equifax_reserved_3",   1196,  29, "A/N"),
    FieldDef("equifax_reserved_4",   1225,  29, "A/N"),
    FieldDef("source_file_name",     1254, 120, "A/N"),
    FieldDef("source_file_line_num", 1374,   8, "N"),
    FieldDef("employee_id",          1382,  64, "A/N"),
    FieldDef("dpp_flag",             1446,   1, "A/N"),
    # Field 91: spec says pos 1447-1618, len 1 for dental + implied filler
    # The spec entry says "1447-1618 | 1" which is contradictory.
    # Dental benefits is 1 byte at pos 1447; remaining 171 bytes is filler.
    FieldDef("dental_benefits",      1447,   1, "N",    box="015"),
    FieldDef("filler_end",           1448, 171, "A/N"),
]

# Verify T4A record ends at 1618
_last = T4A_FIELDS[-1]
assert _last.start + _last.length - 1 == 1618, (
    f"T4A fields should end at 1618, got {_last.start + _last.length - 1}"
)

# T4A Balancing Record (Record Type 3) — 1266 bytes
# Source: SPEC_08b section 8.6
T4A_BAL_FIELDS = [
    FieldDef("record_type",             1,    1, "N"),
    FieldDef("form_type",               2,    5, "A/N"),
    FieldDef("total_pension",            7,   15, "N",  box="016"),
    FieldDef("total_lump_sum",          22,   15, "N",  box="018"),
    FieldDef("total_commissions",       37,   15, "N",  box="020"),
    FieldDef("total_income_tax",        52,   15, "N",  box="022"),
    FieldDef("total_annuities",         67,   15, "N",  box="024"),
    FieldDef("total_fees",              82,   15, "N",  box="048"),
    # Other info totals 1-12: 12 x 12 digits = 144 bytes
    FieldDef("total_other_info",        97,  144, "N"),
    FieldDef("payer_account_number",   241,   15, "A/N", box="061"),
    FieldDef("filler_22",              256,  661, "A/N"),
    FieldDef("equifax_filler",         917,  350, "A/N"),
]

_last_bal = T4A_BAL_FIELDS[-1]
assert _last_bal.start + _last_bal.length - 1 == 1266, (
    f"T4A balancing should end at 1266, got {_last_bal.start + _last_bal.length - 1}"
)
