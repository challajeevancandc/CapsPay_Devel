package com.capspay.dto.mastertax;

import lombok.Data;

@Data
public class FileTrailer {
    private char recordType;     // m_RecordType
    private String subType;      // m_SubType
    private String payrollCode;  // m_PayrollCode
    private String field4;       // m_Field4
    private int recordCount;     // m_RecordCount
    private String field6;       // m_Field6

    // ===== Constructor =====
    public FileTrailer() {
        this.recordType = '9';
        this.subType = "99";
        this.payrollCode = "9999999999";
        this.field4 = "";
        this.recordCount = 0;
        this.field6 = "";
    }

    // ===== Utility: zero-padded integer =====
    private String formatInt(int val, int length) {
        String raw = String.valueOf(Math.abs(val));
        return String.format("%0" + length + "d", Integer.parseInt(raw)).substring(0, length);
    }

    // ===== RTS line builder =====
    public String getRecord() {
        StringBuilder sb = new StringBuilder();
        sb.append(recordType);
        sb.append(subType);
        sb.append(payrollCode);
        sb.append(field4);
        sb.append(formatInt(recordCount, 10));
        sb.append(field6);
        return sb.toString();
    }
}
