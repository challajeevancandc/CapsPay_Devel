package com.capspay.dao.reports.mastertax;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

public class CMasterTaxRTS {

    public static class FileHeader {

        private char m_RecordType;
        private String m_SubType;
        private String m_CustomerID;
        private String m_Field4;
        private String m_ProcessDate;
        private String m_ProcessTime;
        private String m_FileType;
        private String m_Version;
        private String m_Field9;


        public FileHeader() {

            this.m_RecordType = '0'; //
            this.m_SubType = "00";
            this.m_CustomerID = "";
            this.m_Field4 = "";
            this.m_ProcessDate = LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMdd"));
            this.m_ProcessTime = LocalDateTime.now().format(DateTimeFormatter.ofPattern("HHmmss"));
            this.m_FileType = "MTAXRTS";
            this.m_Version = "36";
            this.m_Field9 = "";

        }

        public char getRecordType() {
            return m_RecordType;
        }

        public void setRecordType(char recordType) {
            this.m_RecordType = recordType;
        }

        public String getSubType() {
            return m_SubType;
        }

        public void setSubType(String subType) {
            this.m_SubType =
                    String.format("%-2s", m_SubType) // left-align in 2 chars
                            .replace(' ', '0')                        // replace spaces with '0'
                            .substring(0, 2);


        }

        public String getCustomerID() {
            return this.m_CustomerID;
        }

        public void setCustomerID(String customerID) {
            this.m_CustomerID = String.format("%05d", Integer.parseInt(customerID)).substring(0, 5);
            ;
        }

        public String getField4() {
            return this.m_Field4;
        }

        public void setField4(String field4) {
            String val = val = String.format("%-27s", field4); // Pad right with spaces to length 27
            m_Field4 = val.substring(0, 27);
        }

        public String getProcessDate() {
            return m_ProcessDate;
        }

        public void setProcessDate(String processDate) {
            m_ProcessDate = String.format("%8s", processDate).replace(' ', '0').substring(0, 8);
        }

        public String getProcessTime() {
            return m_ProcessTime;
        }

        public void setProcessTime(String processTime) {
            this.m_ProcessTime = String.format("%6s", processTime).replace(' ', '0').substring(0, 6);
        }

        public String getFileType() {
            return m_FileType;
        }

        public void setFileType(String fileType) {
            this.m_FileType = String.format("%-7s", fileType).substring(0, 7);
        }

        public String getVersion() {
            return m_Version;
        }

        public void setVersion(String version) {
            this.m_Version = String.format("%-2s", version).substring(0, 2);
            ;
        }

        public String getField9() {
            return this.m_Field9;
        }

        public void setField9(String field9) {
            m_Field9 = String.format("%-342s", field9).substring(0, 342);
        }

        // Example method to return a formatted record
        public String getRecord() {

            return m_RecordType +
                    m_SubType +
                    m_CustomerID +
                    m_Field4 +
                    m_ProcessDate +
                    m_ProcessTime +
                    m_FileType +
                    m_Version +
                    m_Field9;
        }
    }


    public class PayrollHeader {
        private final DateTimeFormatter DATE_FORMAT = DateTimeFormatter.ofPattern("yyyyMMdd");

        private char m_RecordType;
        private String m_SubType;
        private String m_PayrollCode;
        private String m_Field4;
        private String m_Field5;
        private String m_PayrollDescription;
        private LocalDate m_QuarterEndDate;
        private char m_TransactionType;
        private String m_CompanyGroupName;
        private String m_Field10;

        public PayrollHeader() {
            this.m_RecordType = '1';
            this.m_SubType = "00";
            this.m_PayrollCode = "";
            this.m_Field4 = "";
            this.m_Field5 = "";
            this.m_PayrollDescription = "";
            this.m_QuarterEndDate = LocalDate.now();
            this.m_TransactionType = ' ';
            this.m_CompanyGroupName = "";
            this.m_Field10 = "";
        }


        public char getRecordType() {
            return m_RecordType;
        }

        public void setRecordType(char recordType) {
            this.m_RecordType = recordType;
        }


        public String getSubType() {
            return m_SubType;
        }

        public void setSubType(String subType) {
            this.m_SubType = String.format("%-2s", subType).substring(0, 2);
        }

        public String getPayrollCode() {
            return m_PayrollCode;
        }

        public void setPayrollCode(String payrollCode) {
            this.m_PayrollCode = String.format("%-10s", payrollCode).substring(0, 10);
        }

        public String getField4() {
            return m_Field4;
        }

        public void setField4(String field4) {
            this.m_Field4 = String.format("%-2s", field4).substring(0, 2);
        }

        public String getField5() {
            return m_Field5;
        }

        public void setField5(String field5) {
            this.m_Field5 = String.format("%-20s", field5).substring(0, 20);
        }


        public String getPayrollDescription() {
            return m_PayrollDescription;
        }

        public void setPayrollDescription(String payrollDescription) {
            m_PayrollDescription = String.format("%-40s", payrollDescription).substring(0, 40);
        }

        public LocalDate getQuarterEndDate() {
            return m_QuarterEndDate;
        }

        public void setQuarterEndDate(LocalDate quarterEndDate) {
            this.m_QuarterEndDate = quarterEndDate;
        }

        public char getTransactionType() {
            return m_TransactionType;
        }

        public void setTransactionType(char transactionType) {
            this.m_TransactionType = transactionType;
        }

        public String getCompanyGroupName() {
            return m_CompanyGroupName;
        }

        public void setCompanyGroupName(String companyGroupName) {
            this.m_CompanyGroupName = String.format("%-40s", companyGroupName).substring(0, 40);
        }

        public String getField10() {
            return m_Field10;
        }

        public void setField10(String field10) {
            this.m_Field10 = String.format("%-40s", field10).substring(0, 40);
        }

        public String getRecord() {
            return m_RecordType +
                    m_SubType +
                    m_PayrollCode +
                    m_Field4 +
                    m_Field5 +
                    m_PayrollDescription +
                    m_QuarterEndDate.format(DATE_FORMAT) +
                    m_TransactionType +
                    m_CompanyGroupName +
                    m_Field10;
        }

    }

    public class ReconciliationAmounts {
        char m_RecordType;
        String m_SubType;
        String m_PayrollCode;
        String m_Field4;
        String m_TaxCode;
        String m_Field6;
        BigDecimal m_QTDTax;
        char m_QTDTaxSign;
        BigDecimal m_YTDTax;
        char m_YTDTaxSign;
        BigDecimal m_QTDTaxableWages;
        char m_QTDTaxableWagesSign;
        BigDecimal m_YTDTaxableWages;
        char m_YTDTaxableWagesSign;
        BigDecimal m_QTDGrossWages;
        char m_QTDGrossWagesSign;
        BigDecimal m_YTDGrossWages;
        char m_YTDGrossWagesSign;
        BigDecimal m_QTDTaxableWagesExceedingLimit;
        char m_QTDTaxableWagesExceedingLimitSign;
        BigDecimal m_QTDGrossWagesExceedingLimit;
        char m_QTDGrossWagesExceedingLimitSign;
        String m_Field23;

        public ReconciliationAmounts()
        {
            this.m_RecordType = '5';
            this.m_SubType = "00";
            this.m_PayrollCode = "";
            this.Clear();
        }


        public void Clear()
        {
            this.m_Field4 = "";
            this.m_TaxCode = "";
            this.m_Field6 = "";
            this.m_QTDTax = BigDecimal.ZERO;
            this.m_QTDTaxSign = '+';
            this.m_YTDTax = BigDecimal.ZERO;
            this.m_YTDTaxSign = '+';
            this.m_QTDTaxableWages = BigDecimal.ZERO;
            this.m_QTDTaxableWagesSign = '+';
            this.m_YTDTaxableWages = BigDecimal.ZERO;
            this.m_YTDTaxableWagesSign = '+';
            this.m_QTDGrossWages = BigDecimal.ZERO;
            this.m_QTDGrossWagesSign = '+';
            this.m_YTDGrossWages = BigDecimal.ZERO;
            this.m_YTDGrossWagesSign = '+';
            this.m_QTDTaxableWagesExceedingLimit = BigDecimal.ZERO;
            this.m_QTDTaxableWagesExceedingLimitSign = '+';
            this.m_QTDGrossWagesExceedingLimit = BigDecimal.ZERO;
            this.m_QTDGrossWagesExceedingLimitSign = '+';
            this.m_Field23 = "";
        }

        public char getRecordType() {
            return m_RecordType;
        }

        public void setRecordType(char recordType) {
            this.m_RecordType = recordType;
        }

        public String getSubType() {
            return m_SubType;
        }

        public void setSubType(String subType) {
            m_SubType = String.format("%2s", subType).substring(0, 2); // Pad left with spaces
        }

        public String getPayrollCode() {
            return m_PayrollCode;
        }

        public void setPayrollCode(String payrollCode) {
            m_PayrollCode = String.format("%-10s", payrollCode).substring(0, 10); // Pad right
        }

        public String getField4() {
            return m_Field4;
        }

        public void setField4(String field4) {
            m_Field4 = String.format("%-2s", field4).substring(0, 2);
        }

        public String getTaxCode() {
            return m_TaxCode;
        }

        public void setTaxCode(String taxCode) {
            m_TaxCode = String.format("%-20s", taxCode).substring(0, 20);
        }

        public String getField6() {
            return m_Field6;
        }

        public void setField6(String field6) {
            m_Field6 = String.format("%-31s", field6).substring(0, 31);
        }

        public BigDecimal getQTDTax() {
            return m_QTDTax;
        }

        public void setQTDTax(BigDecimal qtdTax) {
            this.m_QTDTax = qtdTax;
        }

        public char getQTDTaxSign() {
            return m_QTDTaxSign;
        }

        public void setQTDTaxSign(char qtdTaxSign) {
            this.m_QTDTaxSign = qtdTaxSign;
        }

        public BigDecimal getYTDTax() {
            return m_YTDTax;
        }

        public void setYTDTax(BigDecimal ytdTax) {
            this.m_YTDTax = ytdTax;
        }

        public char getYTDTaxSign() {
            return m_YTDTaxSign;
        }

        public void setYTDTaxSign(char ytdTaxSign) {
            this.m_YTDTaxSign = ytdTaxSign;
        }

        public BigDecimal getQTDTaxableWages() {
            return m_QTDTaxableWages;
        }

        public void setQTDTaxableWages(BigDecimal qtdTaxableWages) {
            this.m_QTDTaxableWages = qtdTaxableWages;
        }

        public char getQTDTaxableWagesSign() {
            return m_QTDTaxableWagesSign;
        }

        public void setQTDTaxableWagesSign(char qtdTaxableWagesSign) {
            this.m_QTDTaxableWagesSign = qtdTaxableWagesSign;
        }

        public BigDecimal getYTDTaxableWages() {
            return m_YTDTaxableWages;
        }

        public void setYTDTaxableWages(BigDecimal ytdTaxableWages) {
            this.m_YTDTaxableWages = ytdTaxableWages;
        }

        public char getYTDTaxableWagesSign() {
            return m_YTDTaxableWagesSign;
        }

        public void setYTDTaxableWagesSign(char ytdTaxableWagesSign) {
            this.m_YTDTaxableWagesSign = ytdTaxableWagesSign;
        }

        public BigDecimal getQTDGrossWages() {
            return m_QTDGrossWages;
        }

        public void setQTDGrossWages(BigDecimal qtdGrossWages) {
            this.m_QTDGrossWages = qtdGrossWages;
        }

        public char getQTDGrossWagesSign() {
            return m_QTDGrossWagesSign;
        }

        public void setQTDGrossWagesSign(char qtdGrossWagesSign) {
            this.m_QTDGrossWagesSign = qtdGrossWagesSign;
        }

        public BigDecimal getYTDGrossWages() {
            return m_YTDGrossWages;
        }

        public void setYTDGrossWages(BigDecimal ytdGrossWages) {
            this.m_YTDGrossWages = ytdGrossWages;
        }

        public char getYTDGrossWagesSign() {
            return m_YTDGrossWagesSign;
        }

        public void setYTDGrossWagesSign(char ytdGrossWagesSign) {
            this.m_YTDGrossWagesSign = ytdGrossWagesSign;
        }

        public BigDecimal getQTDTaxableWagesExceedingLimit() {
            return m_QTDTaxableWagesExceedingLimit;
        }

        public void setQTDTaxableWagesExceedingLimit(BigDecimal val) {
            this.m_QTDTaxableWagesExceedingLimit = val;
        }

        public char getQTDTaxableWagesExceedingLimitSign() {
            return m_QTDTaxableWagesExceedingLimitSign;
        }

        public void setQTDTaxableWagesExceedingLimitSign(char sign) {
            this.m_QTDTaxableWagesExceedingLimitSign = sign;
        }

        public BigDecimal getQTDGrossWagesExceedingLimit() {
            return m_QTDGrossWagesExceedingLimit;
        }

        public void setQTDGrossWagesExceedingLimit(BigDecimal val) {
            this.m_QTDGrossWagesExceedingLimit = val;
        }

        public char getQTDGrossWagesExceedingLimitSign() {
            return m_QTDGrossWagesExceedingLimitSign;
        }

        public void setQTDGrossWagesExceedingLimitSign(char sign) {
            this.m_QTDGrossWagesExceedingLimitSign = sign;
        }

        public String getField23() {
            return m_Field23;
        }

        public void setField23(String field23) {
            m_Field23 = String.format("%-222s", field23).substring(0, 222);
        }

        public String getRecord() {
            StringBuilder strRecord = new StringBuilder();

            strRecord.append(m_RecordType);
            strRecord.append(m_SubType);
            strRecord.append(m_PayrollCode);
            strRecord.append(m_Field4);
            strRecord.append(m_TaxCode);
            strRecord.append(m_Field6);

            // Helper to format BigDecimal like C# "00000000000.00" and remove '-' and '.'
            strRecord.append(formatDecimal(m_QTDTax));
            strRecord.append(m_QTDTaxSign);

            strRecord.append(formatDecimal(m_YTDTax));
            strRecord.append(m_YTDTaxSign);

            strRecord.append(formatDecimal(m_QTDTaxableWages));
            strRecord.append(m_QTDTaxableWagesSign);

            strRecord.append(formatDecimal(m_YTDTaxableWages));
            strRecord.append(m_YTDTaxableWagesSign);

            strRecord.append(formatDecimal(m_QTDGrossWages));
            strRecord.append(m_QTDGrossWagesSign);

            strRecord.append(formatDecimal(m_YTDGrossWages));
            strRecord.append(m_YTDGrossWagesSign);

            strRecord.append(formatDecimal(m_QTDTaxableWagesExceedingLimit));
            strRecord.append(m_QTDTaxableWagesExceedingLimitSign);

            strRecord.append(formatDecimal(m_QTDGrossWagesExceedingLimit));
            strRecord.append(m_QTDGrossWagesExceedingLimitSign);

            strRecord.append(m_Field23);

            return strRecord.toString();
        }

        // Helper method to format BigDecimal like C# decimal formatting
        private String formatDecimal(BigDecimal value) {
            if (value == null) value = BigDecimal.ZERO;
            // Format with 2 decimals, total 13 digits including leading zeros
            String formatted = String.format("%013.2f", value);
            // Remove '.' and '-' to match C# behavior
            formatted = formatted.replace(".", "").replace("-", "");
            // Ensure length is exactly 13
            if (formatted.length() > 13) {
                formatted = formatted.substring(0, 13);
            }
            return formatted;
        }
    }


}
