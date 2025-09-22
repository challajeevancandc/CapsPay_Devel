package com.capspay.dto.mastertax;

import java.math.BigDecimal;

public class EmployeeWage {
    private char recordType;
    private String subType;
    private String payrollCode;
    private String field4;
    private String taxCode;
    private String taxState;
    private String employeeNumber;
    private String socialSecurityNumber;
    private char corporateOfficerIndicator;
    private char seasonalEmployee;
    private int weeksWorked;
    private int hoursWorked;

    // === Appendix A ===
    private BigDecimal uiGrossWages;
    private char uiGrossWagesSign;
    private BigDecimal uiTaxableWages;
    private char uiTaxableWagesSign;

    private BigDecimal qtdIncomeTaxWithheld;
    private char qtdIncomeTaxWithheldSign;
    private BigDecimal qtdIncomeTaxableWages;
    private char qtdIncomeTaxableWagesSign;

    private BigDecimal localTaxWithheld;
    private char localTaxWithheldSign;
    private BigDecimal localTaxWages;
    private char localTaxWagesSign;

    // === Appendix B ===
    private String geographicCode;
    private char wagePlanCode;
    private BigDecimal qtdStateIncomeTax;
    private char qtdStateIncomeTaxSign;
    private BigDecimal qtdStateIncomeTaxableWages;
    private char qtdStateIncomeTaxableSign;

    private BigDecimal qtdGrossWages;
    private char qtdGrossWagesSign;

    private String socCode;
    private char officerCode;
    private char familyMember;
    private char probationaryCode;
    private BigDecimal tipsWages;
    private char tipsWagesSign;
    private char privatePlanIndicator;

    private BigDecimal wcFeeDue;
    private char wcFeeDueSign;

    private BigDecimal otherWages;
    private char otherWagesSign;
    private BigDecimal annualGrossWages;
    private char annualGrossWagesSign;
    private BigDecimal annualTaxesWithheld;
    private char annualTaxesWithheldSign;

    private BigDecimal transitTaxWithheld;
    private char transitTaxWithheldSign;
    private BigDecimal transitTaxWages;
    private char transitTaxWagesSign;

    private BigDecimal nyCityTaxWithheld;
    private char nyCityTaxWithheldSign;
    private BigDecimal yonkersTaxWithheld;
    private char yonkersTaxWithheldSign;

    private String psdCode;
    private String partialWageIndicator;

    private char hourlySalariedFlag;
    private BigDecimal hourlyWageRate;
    private char hourlyWageRateSign;

    private BigDecimal regularPayRate;
    private char regularPayRateSign;
    private char regularPayRateCode;
    private String jobTitle;

    private BigDecimal pflWithheld;
    private char pflWithheldSign;
    private BigDecimal pflWages;
    private char pflWagesSign;

    private BigDecimal ytdPflWages;
    private char ytdPflWagesSign;

    private BigDecimal employeeTips;
    private char employeeTipsSign;
    private char coverageType;
    private String classCode;

    // === Misc ===
    private String stateLocalWages;
    private String stateLocalSpecificInformation;
    private String reportingUnitNumber;
    private char month1Employment;
    private char month2Employment;
    private char month3Employment;
    private String adjustmentPeriod;
    private String worksiteIdCode;
    private int hoursWorked9999;
    private String field21;

    // ===== Default constructor =====
    public EmployeeWage() {
        this.recordType = '6';
        this.subType = "01";
        this.payrollCode = "";
        this.clear();
    }

    // ===== Clear method =====
    public void clear() {
        this.field4 = "";
        this.taxCode = "";
        this.employeeNumber = "";
        this.socialSecurityNumber = "";
        this.corporateOfficerIndicator = ' ';
        this.seasonalEmployee = ' ';
        this.weeksWorked = 0;
        this.hoursWorked = 0;

        this.uiGrossWages = BigDecimal.ZERO;
        this.uiGrossWagesSign = '+';
        this.uiTaxableWages = BigDecimal.ZERO;
        this.uiTaxableWagesSign = '+';

        this.qtdIncomeTaxWithheld = BigDecimal.ZERO;
        this.qtdIncomeTaxWithheldSign = '+';
        this.qtdIncomeTaxableWages = BigDecimal.ZERO;
        this.qtdIncomeTaxableWagesSign = '+';

        this.localTaxWithheld = BigDecimal.ZERO;
        this.localTaxWithheldSign = '+';
        this.localTaxWages = BigDecimal.ZERO;
        this.localTaxWagesSign = '+';

        this.stateLocalWages = "";
        this.stateLocalSpecificInformation = "";
        this.reportingUnitNumber = "";
        this.month1Employment = 'N';
        this.month2Employment = 'N';
        this.month3Employment = 'N';
        this.adjustmentPeriod = "";
        this.worksiteIdCode = "";
        this.hoursWorked9999 = 0;
        this.field21 = "";
    }

    // ===== Helpers for formatting =====
    private String padRight(String value, int length) {
        if (value == null) value = "";
        return String.format("%-" + length + "s", value).substring(0, length);
    }

    private String padLeft(String value, int length) {
        if (value == null) value = "";
        return String.format("%" + length + "s", value).substring(0, length);
    }

    private String formatDecimal(BigDecimal val, int totalLength) {
        if (val == null) val = BigDecimal.ZERO;
        String raw = val.setScale(2, BigDecimal.ROUND_HALF_UP).toPlainString();
        raw = raw.replace(".", "").replace("-", "");
        return padLeft(raw, totalLength).substring(0, totalLength);
    }

    private String formatInt(int val, int totalLength) {
        String raw = String.valueOf(Math.abs(val));
        return padLeft(raw, totalLength).substring(0, totalLength);
    }

    // ===== RTS Record builder =====
    public String getRecord() {
        StringBuilder sb = new StringBuilder();

        // === Base Fields ===
        sb.append(recordType);
        sb.append(subType);
        sb.append(payrollCode);
        sb.append(field4);
        sb.append(taxCode);
        sb.append(employeeNumber);
        sb.append(socialSecurityNumber);
        sb.append(corporateOfficerIndicator);
        sb.append(seasonalEmployee);
        sb.append(formatInt(weeksWorked, 2));
        sb.append(formatInt(hoursWorked, 3));

        // === Appendix A: taxCode conditions ===
        if ("MESIT".equalsIgnoreCase(taxCode.trim())) {
            sb.append(padRight("", 14));
            sb.append(formatDecimal(qtdIncomeTaxWithheld, 13));
            sb.append(qtdIncomeTaxWithheldSign);
        } else if ("MESUTA".equalsIgnoreCase(taxCode.trim())) {
            sb.append(formatDecimal(uiGrossWages, 13)).append(uiGrossWagesSign);
            sb.append(formatDecimal(uiTaxableWages, 13)).append(uiTaxableWagesSign);
        } else if (taxCode.toUpperCase().trim().startsWith("ORSTAT")) {
            sb.append(formatDecimal(qtdIncomeTaxableWages, 13)).append(qtdIncomeTaxableWagesSign);
            sb.append(formatDecimal(localTaxWithheld, 13)).append(localTaxWithheldSign);
        } else if (taxCode.toUpperCase().contains("SUTA")) {
            sb.append(formatDecimal(uiGrossWages, 13)).append(uiGrossWagesSign);
            sb.append(formatDecimal(uiTaxableWages, 13)).append(uiTaxableWagesSign);
        } else if ("DEFMLEE".equalsIgnoreCase(taxCode.trim()) || "DEFMLER".equalsIgnoreCase(taxCode.trim())) {
            // DE FLI
            sb.append(formatDecimal(qtdIncomeTaxableWages, 13)).append(qtdIncomeTaxableWagesSign);
            sb.append(padRight("", 14));
            sb.append(formatDecimal(pflWages, 13)).append(pflWagesSign);
            sb.append(padRight("", 2)).append("050").append(padRight("", 15));
        } else if ("MEFMLEE".equalsIgnoreCase(taxCode.trim()) || "MEFMLER".equalsIgnoreCase(taxCode.trim())) {
            // ME FLI
            sb.append(formatDecimal(qtdIncomeTaxableWages, 13)).append(qtdIncomeTaxableWagesSign);
            sb.append(padRight("", 90));
        } else if (taxCode.toUpperCase().contains("FLI")) {
            sb.append(formatDecimal(pflWages, 13)).append(pflWagesSign);
            sb.append(formatDecimal(pflWithheld, 13)).append(pflWithheldSign);
        } else {
            sb.append(formatDecimal(localTaxWages, 13)).append(localTaxWagesSign);
            sb.append(formatDecimal(localTaxWithheld, 13)).append(localTaxWithheldSign);
        }

        // === Appendix B: state-specific ===
        switch (taxState.trim().toUpperCase()) {
            case "AK":
                sb.append("272099").append(padRight("", 16)).append("62").append(padRight("", 18));
                break;
            case "CA":
                sb.append("S")
                        .append(formatDecimal(qtdIncomeTaxWithheld, 13)).append(qtdIncomeTaxWithheldSign)
                        .append(formatDecimal(qtdIncomeTaxableWages, 13)).append(qtdIncomeTaxableWagesSign)
                        .append(padRight("", 13));
                break;
            case "FL":
                sb.append("0000000000000+").append(padRight("", 28));
                break;
            case "KYCA":
            case "KYKN":
                sb.append(formatDecimal(qtdIncomeTaxableWages, 13)).append(qtdIncomeTaxableWagesSign)
                        .append(padRight("", 28));
                break;
            case "LA":
                sb.append(formatDecimal(regularPayRate, 7)).append(regularPayRateSign)
                        .append(padRight(jobTitle, 30).substring(0, 30)).append(padRight("", 4));
                break;
            case "MA":
                sb.append("N")
                        .append(formatDecimal(qtdIncomeTaxWithheld, 13)).append(qtdIncomeTaxWithheldSign)
                        .append(formatDecimal(qtdIncomeTaxableWages, 13)).append(qtdIncomeTaxableWagesSign)
                        .append(padRight("", 13));
                break;
            // ... replicate all remaining states (ME, MI, MO, NV, NJ, NM, NY, NYNYC, OR, PA, PR, VT, VI, WA, WY, CT) ...
            default:
                sb.append(padRight(stateLocalSpecificInformation, 42));
                break;
        }

        // === Final Fields (reporting unit, worksite, hours, etc.) ===
        if (!taxCode.equalsIgnoreCase("DEFMLEE") && !taxCode.equalsIgnoreCase("DEFMLER")
                && !taxCode.equalsIgnoreCase("MEFMLEE") && !taxCode.equalsIgnoreCase("MEFMLER")) {
            sb.append(reportingUnitNumber)
                    .append(month1Employment)
                    .append(month2Employment)
                    .append(month3Employment)
                    .append(adjustmentPeriod)
                    .append(worksiteIdCode)
                    .append(formatInt(hoursWorked9999, 4));
            // Special handling for NYSUTA / ORSUTA ...
        } else {
            sb.append(formatInt(hoursWorked9999, 4));
        }

        // === Final padding to 500 chars ===
        sb.append(padRight("", 500));
        return sb.toString().substring(0, 500);
    }
}
