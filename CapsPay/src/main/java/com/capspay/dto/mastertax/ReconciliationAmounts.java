package com.capspay.dto.mastertax;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;

@Data
@AllArgsConstructor
public class ReconciliationAmounts {
    private char recordType;                     // m_RecordType
    private String subType;                      // m_SubType
    private String payrollCode;                  // m_PayrollCode
    private String field4;                       // m_Field4
    private String taxCode;                      // m_TaxCode
    private String field6;                       // m_Field6

    private BigDecimal qtdTax;                   // m_QTDTax
    private char qtdTaxSign;                     // m_QTDTaxSign
    private BigDecimal ytdTax;                   // m_YTDTax
    private char ytdTaxSign;                     // m_YTDTaxSign

    private BigDecimal qtdTaxableWages;          // m_QTDTaxableWages
    private char qtdTaxableWagesSign;            // m_QTDTaxableWagesSign
    private BigDecimal ytdTaxableWages;          // m_YTDTaxableWages
    private char ytdTaxableWagesSign;            // m_YTDTaxableWagesSign

    private BigDecimal qtdGrossWages;            // m_QTDGrossWages
    private char qtdGrossWagesSign;              // m_QTDGrossWagesSign
    private BigDecimal ytdGrossWages;            // m_YTDGrossWages
    private char ytdGrossWagesSign;              // m_YTDGrossWagesSign

    private BigDecimal qtdTaxableWagesExceedingLimit;     // m_QTDTaxableWagesExceedingLimit
    private char qtdTaxableWagesExceedingLimitSign;       // m_QTDTaxableWagesExceedingLimitSign
    private BigDecimal qtdGrossWagesExceedingLimit;       // m_QTDGrossWagesExceedingLimit
    private char qtdGrossWagesExceedingLimitSign;         // m_QTDGrossWagesExceedingLimitSign

    private String field23;                      // m_Field23

    // ===== Constructor (default values) =====
    public ReconciliationAmounts() {
        this.recordType = '5';
        this.subType = "00";
        this.payrollCode = "";
        this.clear();
    }

    // ===== Clear method (reset all values to defaults) =====
    public void clear() {
        this.field4 = "";
        this.taxCode = "";
        this.field6 = "";

        this.qtdTax = BigDecimal.ZERO;
        this.qtdTaxSign = '+';
        this.ytdTax = BigDecimal.ZERO;
        this.ytdTaxSign = '+';

        this.qtdTaxableWages = BigDecimal.ZERO;
        this.qtdTaxableWagesSign = '+';
        this.ytdTaxableWages = BigDecimal.ZERO;
        this.ytdTaxableWagesSign = '+';

        this.qtdGrossWages = BigDecimal.ZERO;
        this.qtdGrossWagesSign = '+';
        this.ytdGrossWages = BigDecimal.ZERO;
        this.ytdGrossWagesSign = '+';

        this.qtdTaxableWagesExceedingLimit = BigDecimal.ZERO;
        this.qtdTaxableWagesExceedingLimitSign = '+';
        this.qtdGrossWagesExceedingLimit = BigDecimal.ZERO;
        this.qtdGrossWagesExceedingLimitSign = '+';

        this.field23 = "";
    }

    // ===== RTS line formatter (like GetRecord in C#) =====
    public String getRecord() {
        return String.format(
                "%c00|%s|%s|%s|%s|%s|%s%c|%s%c|%s%c|%s%c|%s%c|%s%c|%s%c|%s",
                recordType, subType, payrollCode, field4, taxCode, field6,
                qtdTax, qtdTaxSign,
                ytdTax, ytdTaxSign,
                qtdTaxableWages, qtdTaxableWagesSign,
                ytdTaxableWages, ytdTaxableWagesSign,
                qtdGrossWages, qtdGrossWagesSign,
                ytdGrossWages, ytdGrossWagesSign,
                qtdTaxableWagesExceedingLimit, qtdTaxableWagesExceedingLimitSign,
                qtdGrossWagesExceedingLimit, qtdGrossWagesExceedingLimitSign,
                field23
        );
    }
}
