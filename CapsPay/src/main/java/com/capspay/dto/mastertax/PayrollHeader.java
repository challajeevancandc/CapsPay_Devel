package com.capspay.dto.mastertax;

import lombok.Data;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

@Data
public class PayrollHeader {
    private char recordType;           // m_RecordType
    private String subType;            // m_SubType
    private String payrollCode;        // m_PayrollCode
    private String field4;             // m_Field4
    private String field5;             // m_Field5
    private String payrollDescription; // m_PayrollDescription
    private LocalDate quarterEndDate;  // m_QuarterEndDate
    private char transactionType;      // m_TransactionType
    private String companyGroupName;   // m_CompanyGroupName
    private String field10;            // m_Field10

    // Default constructor (equivalent to C# constructor)
    public PayrollHeader() {
        this.recordType = '1';
        this.subType = "00";
        this.payrollCode = "";
        this.field4 = "";
        this.field5 = "";
        this.payrollDescription = "";
        this.quarterEndDate = LocalDate.now();
        this.transactionType = ' ';
        this.companyGroupName = "";
        this.field10 = "";
    }

    // Full constructor
    public PayrollHeader(char recordType, String subType, String payrollCode,
                         String field4, String field5, String payrollDescription,
                         LocalDate quarterEndDate, char transactionType,
                         String companyGroupName, String field10) {
        this.recordType = recordType;
        this.subType = subType;
        this.payrollCode = payrollCode;
        this.field4 = field4;
        this.field5 = field5;
        this.payrollDescription = payrollDescription;
        this.quarterEndDate = quarterEndDate;
        this.transactionType = transactionType;
        this.companyGroupName = companyGroupName;
        this.field10 = field10;
    }

    // Build RTS line (like C# GetRecord())
    public String getRecord() {
        String dateStr = quarterEndDate.format(DateTimeFormatter.ofPattern("yyyyMMdd"));
        return String.format("%c00|%s|%s|%s|%s|%s|%s|%c|%s|%s",
                recordType, subType, payrollCode, field4, field5,
                payrollDescription, dateStr, transactionType,
                companyGroupName, field10);
    }
}
