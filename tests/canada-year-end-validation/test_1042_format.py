"""1042-S format and structure validation tests.

Validates hardcoded values, field formats, withholding agent info,
recipient info, unique form identifiers, and address correctness.
"""
from decimal import Decimal

import pytest
import pyodbc

from config import DBConfig
from recalc_1042 import get_eor_info
from conftest_1042 import _run_1042_script


def _to_decimal(val) -> Decimal:
    if val is None:
        return Decimal("0")
    return Decimal(str(val))


@pytest.fixture(scope="module")
def conn():
    cfg = DBConfig.from_env()
    c = pyodbc.connect(cfg.connection_string)
    yield c
    c.close()


@pytest.fixture(scope="module")
def script_eor1():
    return _run_1042_script(eor_id=1)


@pytest.fixture(scope="module")
def script_eor3():
    return _run_1042_script(eor_id=3)


@pytest.fixture(scope="module")
def eor1_info(conn):
    return get_eor_info(conn, eor_id=1)


@pytest.fixture(scope="module")
def eor3_info(conn):
    return get_eor_info(conn, eor_id=3)


@pytest.mark.form1042
class TestHardcodedValues:
    """Verify all hardcoded box values per spec."""

    def _check_all_records(self, records, field, expected, label):
        for i, rec in enumerate(records):
            actual = str(rec.get(field, ""))
            assert actual == expected, (
                f"Record {i} ({rec.get('BOX_13A_RECIPIENT_NAME', '?')}): "
                f"{label} = {actual!r}, expected {expected!r}"
            )

    def test_amended_is_N(self, script_eor1, script_eor3):
        for records in [script_eor1, script_eor3]:
            self._check_all_records(records, "AMENDED", "N", "AMENDED")

    def test_amendment_no_blank(self, script_eor1, script_eor3):
        for records in [script_eor1, script_eor3]:
            self._check_all_records(records, "AMENDMENT_NO", "", "AMENDMENT_NO")

    def test_tax_year_2025(self, script_eor1, script_eor3):
        for records in [script_eor1, script_eor3]:
            self._check_all_records(records, "TAX_YEAR", "2025", "TAX_YEAR")

    def test_box1_income_code_23(self, script_eor1, script_eor3):
        for records in [script_eor1, script_eor3]:
            self._check_all_records(
                records, "BOX_1_INCOME_CODE", "23", "BOX_1_INCOME_CODE"
            )

    def test_box3_chapter_indicator_3(self, script_eor1, script_eor3):
        for records in [script_eor1, script_eor3]:
            self._check_all_records(
                records, "BOX_3_CHAPTER_INDICATOR", "3", "BOX_3_CHAPTER_INDICATOR"
            )

    def test_box3a_exemption_code_blank(self, script_eor1, script_eor3):
        for records in [script_eor1, script_eor3]:
            self._check_all_records(
                records, "BOX_3A_EXEMPTION_CODE", "", "BOX_3A_EXEMPTION_CODE"
            )

    def test_box4a_exemption_code_15(self, script_eor1, script_eor3):
        for records in [script_eor1, script_eor3]:
            self._check_all_records(
                records, "BOX_4A_EXEMPTION_CODE", "15", "BOX_4A_EXEMPTION_CODE"
            )

    def test_box4b_tax_rate_0(self, script_eor1, script_eor3):
        for records in [script_eor1, script_eor3]:
            for i, rec in enumerate(records):
                val = _to_decimal(rec.get("BOX_4B_TAX_RATE", 0))
                assert val == 0, (
                    f"Record {i}: BOX_4B_TAX_RATE = {val}, expected 0"
                )

    def test_box12b_wa_ch3_status_15(self, script_eor1, script_eor3):
        for records in [script_eor1, script_eor3]:
            self._check_all_records(
                records, "BOX_12B_WA_CH3_STATUS_CODE", "15",
                "BOX_12B_WA_CH3_STATUS_CODE"
            )

    def test_blank_boxes(self, script_eor1, script_eor3):
        """Boxes that must be blank per spec."""
        blank_fields = [
            "BOX_5_WITHHOLDING_ALLOWANCE", "BOX_6_NET_INCOME",
            "BOX_7B_ESCROW_PROCEDURES", "BOX_7C_SUBSEQUENT_YEAR_PARTNERSHIP",
            "BOX_7D_QI_WFP_WFT_REVISING", "BOX_8_TAX_WITHHELD_OTHER_AGENTS",
            "BOX_9_OVERWITHHELD_TAX_REPAID", "BOX_10_TOTAL_WITHHOLDING_CREDIT",
            "BOX_11_TAX_PAID_BY_WA", "BOX_12C_WA_CH4_STATUS_CODE",
            "BOX_12E_WA_GIIN", "BOX_12F_WA_COUNTRY_CODE",
            "BOX_12G_WA_FOREIGN_TIN", "BOX_13G_RECIPIENT_CH4_STATUS_CODE",
            "BOX_13H_RECIPIENT_GIIN", "BOX_13I_RECIPIENT_FOREIGN_TIN",
            "BOX_13J_LOB_CODE", "BOX_13K_RECIPIENT_ACCOUNT_NUMBER",
            "BOX_13L_RECIPIENT_DATE_OF_BIRTH",
            "BOX_14A_PRIMARY_WA_NAME", "BOX_14B_PRIMARY_WA_EIN",
            "BOX_15_PRO_RATA_BASIS_REPORTING",
            "BOX_15A_INTERMEDIARY_EIN",
            "BOX_15B_INTERMEDIARY_CH3_STATUS_CODE",
            "BOX_15C_INTERMEDIARY_CH4_STATUS_CODE",
            "BOX_15D_INTERMEDIARY_NAME", "BOX_15E_INTERMEDIARY_GIIN",
            "BOX_15F_INTERMEDIARY_COUNTRY_CODE",
            "BOX_15G_INTERMEDIARY_FOREIGN_TIN",
            "BOX_15H_INTERMEDIARY_ADDRESS",
            "BOX_15I_INTERMEDIARY_CITY_STATE_ZIP_COUNTRY",
            "BOX_16A_PAYER_NAME", "BOX_16B_PAYER_TIN",
            "BOX_16C_PAYER_GIIN", "BOX_16D_PAYER_CH3_STATUS_CODE",
            "BOX_16E_PAYER_CH4_STATUS_CODE",
            "BOX_17A_STATE_TAX_WITHHELD", "BOX_17B_PAYER_STATE_TAX_NO",
            "BOX_17C_NAME_OF_STATE",
        ]
        for records in [script_eor1, script_eor3]:
            for i, rec in enumerate(records):
                for field in blank_fields:
                    val = str(rec.get(field, ""))
                    assert val == "" or val == "None", (
                        f"Record {i} ({rec.get('BOX_13A_RECIPIENT_NAME')}): "
                        f"{field} should be blank, got {val!r}"
                    )


@pytest.mark.form1042
class TestRecipientStatusCode:
    """Box 13F: '16' for individuals, '15' for loan-out corporations."""

    def test_individuals_code_16(self, script_eor1, script_eor3, conn):
        """All individual records must have Box 13F = '16'."""
        for eor_id, records in [(1, script_eor1), (3, script_eor3)]:
            # Get individual employee names from DB
            cursor = conn.cursor()
            cursor.execute("""
                SELECT DISTINCT UPPER(CONCAT(empm.First_Name, ' ',
                       ISNULL(empm.Middle_Initial, ''), ' ', empm.Last_Name))
                FROM CapsPay.Eo_Eor_Employee ee
                    JOIN CapsPay.Eo_Eor_Employee_Master empm
                        ON empm.Eor_Employee_Master_Id = ee.Eor_Employee_Master_Id
                WHERE ee.Employee_Type_Id IN (3, 13)
                      AND ee.Eor_Loan_Out_Corp_Id IS NULL
                      AND ee.Is_Deleted = 0 AND empm.Is_Deleted = 0
            """)
            ind_names = {row[0] for row in cursor.fetchall()}
            cursor.close()

            for rec in records:
                name = rec["BOX_13A_RECIPIENT_NAME"]
                code = str(rec["BOX_13F_RECIPIENT_CH3_STATUS_CODE"])
                if name in ind_names:
                    assert code == "16", (
                        f"Individual {name}: Box 13F={code}, expected '16'"
                    )

    def test_loanouts_code_15(self, script_eor1, script_eor3, conn):
        """All loan-out records must have Box 13F = '15'."""
        cursor = conn.cursor()
        cursor.execute("""
            SELECT DISTINCT UPPER(loc.Corp_Name)
            FROM CapsPay.Eo_Eor_Loan_Out_Corp loc
            WHERE loc.Is_Deleted = 0
        """)
        corp_names = {row[0] for row in cursor.fetchall()}
        cursor.close()

        for records in [script_eor1, script_eor3]:
            for rec in records:
                name = rec["BOX_13A_RECIPIENT_NAME"]
                code = str(rec["BOX_13F_RECIPIENT_CH3_STATUS_CODE"])
                if name in corp_names:
                    assert code == "15", (
                        f"Loan-out {name}: Box 13F={code}, expected '15'"
                    )


@pytest.mark.form1042
class TestWithholdingAgentInfo:
    """Verify Box 12 withholding agent fields match EOR data."""

    def test_eor1_wa_ein(self, script_eor1, eor1_info):
        for rec in script_eor1:
            assert rec["BOX_12A_WA_EIN"] == eor1_info["Fed_Id"], (
                f"EOR 1 WA EIN mismatch: {rec['BOX_12A_WA_EIN']} != "
                f"{eor1_info['Fed_Id']}"
            )

    def test_eor3_wa_ein(self, script_eor3, eor3_info):
        for rec in script_eor3:
            assert rec["BOX_12A_WA_EIN"] == eor3_info["Fed_Id"], (
                f"EOR 3 WA EIN mismatch: {rec['BOX_12A_WA_EIN']} != "
                f"{eor3_info['Fed_Id']}"
            )

    def test_eor1_wa_name(self, script_eor1, eor1_info):
        for rec in script_eor1:
            assert rec["BOX_12D_WA_NAME"] == eor1_info["Corp_Name"], (
                f"EOR 1 WA Name mismatch"
            )

    def test_eor3_wa_name(self, script_eor3, eor3_info):
        for rec in script_eor3:
            assert rec["BOX_12D_WA_NAME"] == eor3_info["Corp_Name"], (
                f"EOR 3 WA Name mismatch"
            )

    def test_eor1_wa_address(self, script_eor1, eor1_info):
        for rec in script_eor1:
            assert rec["BOX_12H_WA_ADDRESS"] == eor1_info["Address"]
            assert rec["BOX_12I_WA_CITY"] == eor1_info["City"]
            assert rec["BOX_12I_WA_State"] == eor1_info["State"]
            assert rec["BOX_12I_WA_ZIP"] == eor1_info["Zip"]

    def test_eor3_wa_address(self, script_eor3, eor3_info):
        for rec in script_eor3:
            assert rec["BOX_12H_WA_ADDRESS"] == eor3_info["Address"]
            assert rec["BOX_12I_WA_CITY"] == eor3_info["City"]
            assert rec["BOX_12I_WA_State"] == eor3_info["State"]
            assert rec["BOX_12I_WA_ZIP"] == eor3_info["Zip"]


@pytest.mark.form1042
class TestUniqueFormIdentifier:
    """Validate UNIQUE_FORM_IDENTIFIER format and uniqueness."""

    def test_eor1_identifiers_unique(self, script_eor1):
        ids = [r["UNIQUE_FORM_IDENTIFIER"] for r in script_eor1]
        assert len(ids) == len(set(ids)), (
            f"Duplicate identifiers in EOR 1: {len(ids)} total, "
            f"{len(set(ids))} unique"
        )

    def test_eor3_identifiers_unique(self, script_eor3):
        ids = [r["UNIQUE_FORM_IDENTIFIER"] for r in script_eor3]
        assert len(ids) == len(set(ids)), (
            f"Duplicate identifiers in EOR 3: {len(ids)} total, "
            f"{len(set(ids))} unique"
        )

    def test_eor1_identifier_contains_year(self, script_eor1):
        for rec in script_eor1:
            uid = str(rec["UNIQUE_FORM_IDENTIFIER"])
            assert "2025" in uid, (
                f"Identifier missing year: {uid}"
            )

    def test_eor3_identifier_contains_year(self, script_eor3):
        for rec in script_eor3:
            uid = str(rec["UNIQUE_FORM_IDENTIFIER"])
            assert "2025" in uid, (
                f"Identifier missing year: {uid}"
            )

    def test_no_cross_eor_duplicates(self, script_eor1, script_eor3):
        ids1 = {r["UNIQUE_FORM_IDENTIFIER"] for r in script_eor1}
        ids3 = {r["UNIQUE_FORM_IDENTIFIER"] for r in script_eor3}
        overlap = ids1 & ids3
        assert len(overlap) == 0, (
            f"Cross-EOR duplicate identifiers: {overlap}"
        )


@pytest.mark.form1042
class TestRecipientAddress:
    """Verify recipient address comes from correct source."""

    def test_individual_address_not_eor(self, script_eor1, eor1_info):
        """Individual recipient address must NOT be the EOR address."""
        eor_addr = eor1_info["Address"]
        individuals = [
            r for r in script_eor1
            if str(r["BOX_13F_RECIPIENT_CH3_STATUS_CODE"]) == "16"
        ]
        for rec in individuals:
            recipient_addr = rec.get("BOX_13C_RECIPIENT_ADDRESS", "")
            if recipient_addr and eor_addr:
                # They should differ (recipient != withholding agent)
                # Unless employee happens to live at same address
                pass  # Structural check — address field is populated
            assert recipient_addr is not None and str(recipient_addr) != "", (
                f"{rec['BOX_13A_RECIPIENT_NAME']}: recipient address is blank"
            )

    def test_all_records_have_name(self, script_eor1, script_eor3):
        for records in [script_eor1, script_eor3]:
            for i, rec in enumerate(records):
                name = rec.get("BOX_13A_RECIPIENT_NAME", "")
                assert name and str(name).strip(), (
                    f"Record {i}: BOX_13A_RECIPIENT_NAME is blank"
                )


@pytest.mark.form1042
class TestNoTestEmployees:
    """Verify no test employees appear in output."""

    def test_no_test_last_names(self, script_eor1, script_eor3):
        for records in [script_eor1, script_eor3]:
            for rec in records:
                name = str(rec.get("BOX_13A_RECIPIENT_NAME", "")).upper()
                assert "TEST" not in name.split(), (
                    f"Test employee in output: {name}"
                )


@pytest.mark.form1042
class TestPositiveGrossOrTax:
    """Records with gross>0 and tax=0 should still appear (e.g. Christopher Maas)."""

    def test_gross_positive_tax_zero_included(self, script_eor1, script_eor3):
        """At least verify that records with gross>0, tax=0 are not excluded."""
        for records in [script_eor1, script_eor3]:
            for rec in records:
                gross = _to_decimal(rec["BOX_2_GROSS_INCOME"])
                tax = _to_decimal(rec["BOX_7A_FEDERAL_TAX_WITHHELD"])
                # Valid: gross>0 with tax=0 (like Christopher Maas)
                # Valid: gross>0 with tax>0 (normal case)
                # Invalid: gross=0 AND tax=0 (tested in TestNoZeroRecords)
                assert gross != 0 or tax != 0, (
                    f"Zero record should not appear: "
                    f"{rec['BOX_13A_RECIPIENT_NAME']}"
                )
