"""FMO23 T4 form-specific field definitions (pos 801-1553) and balancing record."""
from dat_parser import FieldDef

# T4 detail record fields (positions 801-1553)
# Source: SPEC_08a section 8.3
T4_FIELDS = [
    FieldDef("form_type",             801,   5, "A/N"),
    FieldDef("pan",                   806,  21, "A/N",  box="54"),
    FieldDef("province_of_employment",827,   3, "A/N",  box="10"),
    FieldDef("sin",                   830,   9, "N",    box="12"),
    FieldDef("exempt_cpp",            839,   1, "A/N",  box="28A"),
    FieldDef("exempt_ei",             840,   1, "A/N",  box="28B"),
    FieldDef("employment_code",       841,   2, "A/N",  box="29"),
    FieldDef("employment_income",     843,  10, "N",    box="14"),
    FieldDef("income_tax_deducted",   853,  10, "N",    box="22"),
    FieldDef("cpp_contributions",     863,  10, "N",    box="16"),
    FieldDef("ei_insurable_earnings", 873,  10, "N",    box="24"),
    FieldDef("qpp_contributions",     883,  10, "N",    box="17"),
    FieldDef("pensionable_earnings",  893,  10, "N",    box="26"),
    FieldDef("ei_premiums",           903,  10, "N",    box="18"),
    FieldDef("union_dues",            913,  10, "N",    box="44"),
    FieldDef("rpp_contributions",     923,  10, "N",    box="20"),
    FieldDef("charitable_donations",  933,  10, "N",    box="46"),
    FieldDef("pension_adjustment",    943,  10, "N",    box="52"),
    FieldDef("rpp_dpsp_reg_num",      953,  21, "A/N",  box="50"),
    # Other Info 1-12: each is 2-digit box code + 10-digit amount = 12 bytes
    FieldDef("other_info_01_code",    974,   2, "N"),
    FieldDef("other_info_01_amt",     976,  10, "N"),
    FieldDef("other_info_02_code",    986,   2, "N"),
    FieldDef("other_info_02_amt",     988,  10, "N"),
    FieldDef("other_info_03_code",    998,   2, "N"),
    FieldDef("other_info_03_amt",    1000,  10, "N"),
    FieldDef("other_info_04_code",   1010,   2, "N"),
    FieldDef("other_info_04_amt",    1012,  10, "N"),
    FieldDef("other_info_05_code",   1022,   2, "N"),
    FieldDef("other_info_05_amt",    1024,  10, "N"),
    FieldDef("other_info_06_code",   1034,   2, "N"),
    FieldDef("other_info_06_amt",    1036,  10, "N"),
    FieldDef("other_info_07_code",   1046,   2, "N"),
    FieldDef("other_info_07_amt",    1048,  10, "N"),
    FieldDef("other_info_08_code",   1058,   2, "N"),
    FieldDef("other_info_08_amt",    1060,  10, "N"),
    FieldDef("other_info_09_code",   1070,   2, "N"),
    FieldDef("other_info_09_amt",    1072,  10, "N"),
    FieldDef("other_info_10_code",   1082,   2, "N"),
    FieldDef("other_info_10_amt",    1084,  10, "N"),
    FieldDef("other_info_11_code",   1094,   2, "N"),
    FieldDef("other_info_11_amt",    1096,  10, "N"),
    FieldDef("other_info_12_code",   1106,   2, "N"),
    FieldDef("other_info_12_amt",    1108,  10, "N"),
    FieldDef("print_vendor_filler",  1118,  80, "A/N"),
    FieldDef("pv_filler_89",         1198,   5, "A/N"),
    FieldDef("pv_filler_90",         1203,   8, "A/N"),
    FieldDef("equifax_reserved_1",   1211,  29, "A/N"),
    FieldDef("equifax_reserved_2",   1240,  29, "A/N"),
    FieldDef("equifax_reserved_3",   1269,  29, "A/N"),
    FieldDef("equifax_reserved_4",   1298,  29, "A/N"),
    FieldDef("source_file_name",     1327, 120, "A/N"),
    FieldDef("source_file_line_num", 1447,   8, "N"),
    FieldDef("employee_id",          1455,  64, "A/N"),
    FieldDef("dpp_flag",             1519,   1, "A/N"),
    FieldDef("exempt_ppip",          1520,   1, "A/N",  box="28"),
    FieldDef("ppip_premiums",        1521,  10, "N",    box="55"),
    FieldDef("ppip_insurable",       1531,  10, "N",    box="56"),
    FieldDef("dental_benefits",      1541,   1, "N",    box="45"),
    FieldDef("cpp2",                 1542,   6, "N",    box="16A"),
    FieldDef("qpp2",                 1548,   6, "N",    box="17A"),
]

# Verify T4 record ends at 1553
_last = T4_FIELDS[-1]
assert _last.start + _last.length - 1 == 1553, (
    f"T4 fields should end at 1553, got {_last.start + _last.length - 1}"
)

# T4 Balancing Record (Record Type 3) — 348 bytes
# Source: SPEC_08b section 8.6
T4_BAL_FIELDS = [
    FieldDef("record_type",           1,   1, "N"),
    FieldDef("form_type",             2,   5, "A/N"),
    FieldDef("total_employment_inc",  7,  13, "N",  box="14"),
    FieldDef("total_income_tax",     20,  13, "N",  box="22"),
    FieldDef("total_cpp",            33,  12, "N",  box="16"),
    FieldDef("total_ei_insurable",   45,  12, "N",  box="24"),
    FieldDef("total_qpp",            57,  12, "N",  box="17"),
    FieldDef("total_pensionable",    69,  12, "N",  box="26"),
    FieldDef("total_ei_premiums",    81,  12, "N",  box="18"),
    FieldDef("total_union_dues",     93,  12, "N",  box="44"),
    FieldDef("total_rpp",           105,  12, "N",  box="20"),
    FieldDef("total_charitable",    117,  12, "N",  box="46"),
    FieldDef("total_pension_adj",   129,  13, "N",  box="52"),
    # Other info totals 1-12: 12 x 12 digits = 144 bytes
    FieldDef("total_other_info",    142, 144, "N"),
    FieldDef("pan",                 286,  15, "A/N"),
    FieldDef("total_ppip",          301,  12, "N",  box="55"),
    FieldDef("total_ppip_insurable",313,  12, "N",  box="56"),
    FieldDef("total_cpp2",          325,  12, "N",  box="16A"),
    FieldDef("total_qpp2",          337,  12, "N",  box="17A"),
]

_last_bal = T4_BAL_FIELDS[-1]
assert _last_bal.start + _last_bal.length - 1 == 348, (
    f"T4 balancing should end at 348, got {_last_bal.start + _last_bal.length - 1}"
)
