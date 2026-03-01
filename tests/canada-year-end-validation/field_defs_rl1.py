"""FMO23 RL-1 form-specific field definitions (pos 801-1884) and balancing record."""
from dat_parser import FieldDef

# RL-1 detail record fields (positions 801-1884)
# Source: SPEC_08b section 8.5
RL1_FIELDS = [
    FieldDef("form_type",             801,   5, "A/N"),
    FieldDef("employment_income",     806,  10, "N",    box="A"),
    FieldDef("qpp_contributions",     816,  10, "N",    box="B"),
    FieldDef("ei_premiums",           826,  10, "N",    box="C"),
    FieldDef("rpp_contributions",     836,  10, "N",    box="D"),
    FieldDef("quebec_tax",            846,  10, "N",    box="E"),
    FieldDef("union_dues",            856,  10, "N",    box="F"),
    FieldDef("pensionable_wages",     866,  10, "N",    box="G"),
    FieldDef("qpip_premiums",         876,  10, "N",    box="H"),
    FieldDef("qpip_insurable",        886,  10, "N",    box="I"),
    FieldDef("private_health",        896,  10, "N",    box="J"),
    FieldDef("trips_remote",          906,  10, "N",    box="K"),
    FieldDef("other_benefits",        916,  10, "N",    box="L"),
    FieldDef("commissions",           926,  10, "N",    box="M"),
    FieldDef("charitable_donations",  936,  10, "N",    box="N"),
    FieldDef("other_taxable_income",  946,  10, "N",    box="O"),
    FieldDef("multi_employer_ins",    956,  10, "N",    box="P"),
    FieldDef("deferred_salary",       966,  10, "N",    box="Q"),
    FieldDef("indian_income",         976,  10, "N",    box="R"),
    FieldDef("tips_received",         986,  10, "N",    box="S"),
    FieldDef("tips_allocated",        996,  10, "N",    box="T"),
    FieldDef("phased_retirement",    1006,  10, "N",    box="U"),
    FieldDef("sin",                  1016,   9, "N"),
    FieldDef("reference_number",     1025,   9, "A/N"),
    FieldDef("tax_slip_number_mag",  1034,   9, "A/N"),
    FieldDef("account_number",       1043,  16, "A/N"),
    FieldDef("filler_71",           1059,  40, "A/N"),
    FieldDef("filler_72",           1099,  40, "A/N"),
    FieldDef("filler_73",           1139,  40, "A/N"),
    FieldDef("code_o",              1179,   2, "A/N"),
    FieldDef("cpp_contributions",   1181,   9, "N"),
    FieldDef("filler_76",           1190,   8, "A/N"),
    FieldDef("tax_slip_number_ppr", 1198,   9, "A/N"),
    FieldDef("filler_78",           1207,   5, "A/N"),
    FieldDef("filler_79",           1212,   8, "A/N"),
    FieldDef("equifax_reserved_1",  1220,  29, "A/N"),
    FieldDef("equifax_reserved_2",  1249,  29, "A/N"),
    FieldDef("equifax_reserved_3",  1278,  29, "A/N"),
    FieldDef("equifax_reserved_4",  1307,  29, "A/N"),
    FieldDef("source_file_name",    1336, 120, "A/N"),
    FieldDef("source_file_line_num",1456,   8, "N"),
    FieldDef("employee_id",         1464,  64, "A/N"),
    FieldDef("dpp_flag",            1528,   1, "A/N"),
    FieldDef("meals_accommodation", 1529,  10, "N",    box="V"),
    FieldDef("motor_vehicle",       1539,  10, "N",    box="W"),
    # Additional Info 1-4: each is 5-char code + 11-digit amount = 16 bytes
    FieldDef("addl_info_01_code",   1549,   5, "A/N"),
    FieldDef("addl_info_01_amt",    1554,  11, "N"),
    FieldDef("addl_info_02_code",   1565,   5, "A/N"),
    FieldDef("addl_info_02_amt",    1570,  11, "N"),
    FieldDef("addl_info_03_code",   1581,   5, "A/N"),
    FieldDef("addl_info_03_amt",    1586,  11, "N"),
    FieldDef("addl_info_04_code",   1597,   5, "A/N"),
    FieldDef("addl_info_04_amt",    1602,  11, "N"),
    FieldDef("equifax_filler",      1613, 272, "A/N"),
]

# Verify RL-1 record ends at 1884
_last = RL1_FIELDS[-1]
assert _last.start + _last.length - 1 == 1884, (
    f"RL-1 fields should end at 1884, got {_last.start + _last.length - 1}"
)

# RL-1 Balancing Record (Record Type 3) — 1200 bytes
# Source: SPEC_08b section 8.6
RL1_BAL_FIELDS = [
    FieldDef("record_type",               1,    1, "N"),
    FieldDef("form_type",                 2,    5, "A/N"),
    FieldDef("total_employment_inc",      7,   12, "N",  box="A"),
    FieldDef("total_qpp",               19,   12, "N",  box="B"),
    FieldDef("total_ei",                31,   12, "N",  box="C"),
    FieldDef("total_rpp",               43,   12, "N",  box="D"),
    FieldDef("total_quebec_tax",        55,   12, "N",  box="E"),
    FieldDef("total_union_dues",        67,   12, "N",  box="F"),
    FieldDef("total_pensionable",       79,   12, "N",  box="G"),
    FieldDef("total_meals",             91,   12, "N",  box="V"),
    FieldDef("total_motor_vehicle",    103,   12, "N",  box="W"),
    FieldDef("total_private_health",   115,   12, "N",  box="J"),
    FieldDef("total_trips",            127,   12, "N",  box="K"),
    FieldDef("total_other_benefits",   139,   12, "N",  box="L"),
    FieldDef("total_commissions",      151,   12, "N",  box="M"),
    FieldDef("total_charitable",       163,   12, "N",  box="N"),
    FieldDef("total_other_taxable",    175,   12, "N",  box="O"),
    FieldDef("total_multi_employer",   187,   12, "N",  box="P"),
    FieldDef("total_deferred_salary",  199,   12, "N",  box="Q"),
    FieldDef("total_indian_income",    211,   12, "N",  box="R"),
    FieldDef("total_tips",             223,   12, "N",  box="S"),
    FieldDef("total_allocated_tips",   235,   12, "N",  box="T"),
    FieldDef("total_phased_retire",    247,   12, "N",  box="U"),
    FieldDef("account_number",         259,   16, "A/N"),
    FieldDef("total_cpp",              275,   12, "N"),
    FieldDef("total_qpip",            287,   12, "N",  box="H"),
    FieldDef("total_qpip_insurable",  299,   12, "N",  box="I"),
    # Additional info totals 1-4: 4 x 12 = 48
    FieldDef("total_addl_info_1",     311,   12, "N"),
    FieldDef("total_addl_info_2",     323,   12, "N"),
    FieldDef("total_addl_info_3",     335,   12, "N"),
    FieldDef("total_addl_info_4",     347,   12, "N"),
    FieldDef("equifax_filler",        359,  842, "A/N"),
]

_last_bal = RL1_BAL_FIELDS[-1]
assert _last_bal.start + _last_bal.length - 1 == 1200, (
    f"RL-1 balancing should end at 1200, got {_last_bal.start + _last_bal.length - 1}"
)
