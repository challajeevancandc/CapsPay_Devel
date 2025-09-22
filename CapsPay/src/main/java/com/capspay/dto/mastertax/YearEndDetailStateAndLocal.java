package com.capspay.dto.mastertax;

import lombok.Data;

@Data
public class YearEndDetailStateAndLocal {
    private char recordType;               // m_RecordType
    private String subType;                // m_SubType
    private String payrollCode;            // m_PayrollCode
    private String field4;                 // m_Field4
    private String taxCode;                // m_TaxCode
    private String field6;                 // m_Field6

    private int w2Count;                   // m_W2Count
    private char w2CountSign;              // m_W2CountSign
    private int totalEmployeeCount;        // m_TotalEmployeeCount
    private char totalEmployeeCountSign;   // m_TotalEmployeeCountSign

    private String field11;                // m_Field11

    // ===== Default constructor =====
    public YearEndDetailStateAndLocal() {
        this.recordType = '5';
        this.subType = "02";
        this.payrollCode = "";
        this.clear();
    }

    // ===== Clear method =====
    public void clear() {
        this.field4 = "";
        this.taxCode = "";
        this.field6 = "";
        this.w2Count = 0;
        this.w2CountSign = '+';
        this.totalEmployeeCount = 0;
        this.totalEmployeeCountSign = '+';
        this.field11 = "";
    }

    // ===== RTS line builder =====
    public String getRecord() {
        StringBuilder sb = new StringBuilder();
        sb.append(recordType);
        sb.append(subType);
        sb.append(payrollCode);
        sb.append(field4);
        sb.append(taxCode);
        sb.append(field6);
        sb.append(w2Count);
        sb.append(w2CountSign);
        sb.append(totalEmployeeCount);
        sb.append(totalEmployeeCountSign);
        sb.append(field11);
        return sb.toString();
    }
}
