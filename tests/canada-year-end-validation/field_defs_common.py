"""FMO23 common field definitions (positions 1-800) shared by all form types."""
from dat_parser import FieldDef

# Common header fields — all forms (T4, T4A, RL-1)
# Source: SPEC_08a section 8.2
COMMON_FIELDS = [
    FieldDef("record_type",                  1,    1, "A/N"),
    FieldDef("filler_2",                     2,    7, "A/N"),
    FieldDef("file_id",                      9,    3, "A/N"),
    FieldDef("destination_code",            12,    1, "A/N"),
    FieldDef("audit_code",                  13,    5, "N"),
    FieldDef("print_vendor_customer_num",   18,    4, "A/N"),
    FieldDef("consecutive_numbering",       22,    9, "A/N"),
    FieldDef("print_vendor_filler",         31,    7, "N"),
    FieldDef("equifax_employer_code",       38,   10, "N"),
    FieldDef("equifax_employee_pin",        48,    8, "N"),
    FieldDef("recipient_last_name",         56,   40, "A/N"),
    FieldDef("recipient_first_name",        96,   40, "A/N"),
    FieldDef("recipient_initial",          136,    1, "A/N"),
    FieldDef("filler_14",                  137,   39, "A/N"),
    FieldDef("recipient_addr_line1",       176,   40, "A/N"),
    FieldDef("recipient_addr_line2",       216,   40, "A/N"),
    FieldDef("recipient_city",             256,   40, "A/N"),
    FieldDef("recipient_country_ind",      296,    1, "N"),
    FieldDef("recipient_state_province",   297,    2, "A/N"),
    FieldDef("recipient_zip_postal",       299,   10, "A/N"),
    FieldDef("recipient_foreign_province", 309,   23, "A/N"),
    FieldDef("recipient_foreign_postal",   332,   15, "A/N"),
    FieldDef("recipient_foreign_country",  347,   40, "A/N"),
    FieldDef("payer_name",                 387,   40, "A/N"),
    FieldDef("payer_addr_line1",           427,   40, "A/N"),
    FieldDef("payer_addr_line2",           467,   40, "A/N"),
    FieldDef("payer_city",                 507,   40, "A/N"),
    FieldDef("payer_country_ind",          547,    1, "N"),
    FieldDef("payer_state",                548,    2, "A/N"),
    FieldDef("payer_zip",                  550,   10, "A/N"),
    FieldDef("payer_foreign_province",     560,   23, "A/N"),
    FieldDef("payer_foreign_postal",       583,   15, "A/N"),
    FieldDef("payer_foreign_country",      598,   40, "A/N"),
    FieldDef("employee_status_code",       638,    1, "A/N"),
    FieldDef("employer_contact_name",      639,   22, "A/N"),
    FieldDef("contact_area_code",          661,    3, "N"),
    FieldDef("contact_phone",              664,    8, "A/N"),
    FieldDef("contact_extension",          672,    4, "N"),
    FieldDef("mail_flag",                  676,    1, "A/N"),
    FieldDef("filler_40",                  677,    1, "A/N"),
    FieldDef("sort_key",                   678,   10, "A/N"),
    FieldDef("filler_42",                  688,    1, "A/N"),
    FieldDef("business_indicator",         689,    1, "A/N"),
    FieldDef("filler_44",                  690,    1, "A/N"),
    FieldDef("filler_45",                  691,    1, "A/N"),
    FieldDef("filler_46",                  692,  109, "A/N"),
]

# Verify common section ends at position 800
_last = COMMON_FIELDS[-1]
assert _last.start + _last.length - 1 == 800, (
    f"Common fields should end at 800, got {_last.start + _last.length - 1}"
)
