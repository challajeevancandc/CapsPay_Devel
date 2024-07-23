package com.capspay.dto.symmetry;

import com.fasterxml.jackson.annotation.JsonProperty;

import java.math.BigDecimal;
import java.util.List;
public class PayCalcResponseDto {
    @JsonProperty("PayCalcResponse")
    private PayCalcResponse payCalcResponse;

    public PayCalcResponse getPayCalcResponse() {
        return payCalcResponse;
    }

    public void setPayCalcResponse(PayCalcResponse payCalcResponse) {
        this.payCalcResponse = payCalcResponse;
    }

    public static class PayCalcResponse {
        private List<PayCalc> payCalc;
        private TransactionStamp transactionStamp;
        private ErrorStatus errorStatus;

        public List<PayCalc> getPayCalc() {
            return payCalc;
        }

        public void setPayCalc(List<PayCalc> payCalc) {
            this.payCalc = payCalc;
        }

        public TransactionStamp getTransactionStamp() {
            return transactionStamp;
        }

        public void setTransactionStamp(TransactionStamp transactionStamp) {
            this.transactionStamp = transactionStamp;
        }

        public ErrorStatus getErrorStatus() {
            return errorStatus;
        }

        public void setErrorStatus(ErrorStatus errorStatus) {
            this.errorStatus = errorStatus;
        }
    }

    public static class PayCalc {
        private String employeeID;
        private List<TaxCalculation> taxCalculation;
        private ErrorStatus errorStatus;

        public String getEmployeeID() {
            return employeeID;
        }

        public void setEmployeeID(String employeeID) {
            this.employeeID = employeeID;
        }

        public List<TaxCalculation> getTaxCalculation() {
            return taxCalculation;
        }

        public void setTaxCalculation(List<TaxCalculation> taxCalculation) {
            this.taxCalculation = taxCalculation;
        }

        public ErrorStatus getErrorStatus() {
            return errorStatus;
        }

        public void setErrorStatus(ErrorStatus errorStatus) {
            this.errorStatus = errorStatus;
        }
    }

    public static class TaxCalculation {
        private String locationCode;
        private String uniqueTaxID;
        @JsonProperty("isResident")
        private boolean isResident;
        private String wageType;
        private String description;
        private BigDecimal taxAmount;
        private BigDecimal grossWages;
        private BigDecimal subjectWages;
        private BigDecimal grossSubjectWages;
        @JsonProperty("isUnemploymentTax")
        private boolean isUnemploymentTax;
        private BigDecimal rate;
        private double wageBase;
        private double subjectWagesCTD;
        private double excessWagesCTD;
        private double subjectWagesQTD;
        private double excessWagesQTD;
        private double subjectWagesYTD;
        private double excessWagesYTD;
        private List<SubAccount> subAccounts;

        public String getLocationCode() {
            return locationCode;
        }

        public void setLocationCode(String locationCode) {
            this.locationCode = locationCode;
        }

        public String getUniqueTaxID() {
            return uniqueTaxID;
        }

        public void setUniqueTaxID(String uniqueTaxID) {
            this.uniqueTaxID = uniqueTaxID;
        }
        @JsonProperty("isResident")
        public boolean isResident() {
            return isResident;
        }
        @JsonProperty("isResident")
        public void setResident(boolean resident) {
            isResident = resident;
        }

        public String getWageType() {
            return wageType;
        }

        public void setWageType(String wageType) {
            this.wageType = wageType;
        }

        public String getDescription() {
            return description;
        }

        public void setDescription(String description) {
            this.description = description;
        }

        public BigDecimal getTaxAmount() {
            return taxAmount;
        }

        public void setTaxAmount(BigDecimal taxAmount) {
            this.taxAmount = taxAmount;
        }

        public BigDecimal getGrossWages() {
            return grossWages;
        }

        public void setGrossWages(BigDecimal grossWages) {
            this.grossWages = grossWages;
        }

        public BigDecimal getSubjectWages() {
            return subjectWages;
        }

        public void setSubjectWages(BigDecimal subjectWages) {
            this.subjectWages = subjectWages;
        }

        public BigDecimal getGrossSubjectWages() {
            return grossSubjectWages;
        }

        public void setGrossSubjectWages(BigDecimal grossSubjectWages) {
            this.grossSubjectWages = grossSubjectWages;
        }

        @JsonProperty("isUnemploymentTax")
        public boolean isUnemploymentTax() {
            return isUnemploymentTax;
        }
        @JsonProperty("isUnemploymentTax")
        public void setUnemploymentTax(boolean unemploymentTax) {
            isUnemploymentTax = unemploymentTax;
        }

        public BigDecimal getRate() {
            return rate;
        }

        public void setRate(BigDecimal rate) {
            this.rate = rate;
        }

        public double getWageBase() {
            return wageBase;
        }

        public void setWageBase(double wageBase) {
            this.wageBase = wageBase;
        }

        public double getSubjectWagesCTD() {
            return subjectWagesCTD;
        }

        public void setSubjectWagesCTD(double subjectWagesCTD) {
            this.subjectWagesCTD = subjectWagesCTD;
        }

        public double getExcessWagesCTD() {
            return excessWagesCTD;
        }

        public void setExcessWagesCTD(double excessWagesCTD) {
            this.excessWagesCTD = excessWagesCTD;
        }

        public double getSubjectWagesQTD() {
            return subjectWagesQTD;
        }

        public void setSubjectWagesQTD(double subjectWagesQTD) {
            this.subjectWagesQTD = subjectWagesQTD;
        }

        public double getExcessWagesQTD() {
            return excessWagesQTD;
        }

        public void setExcessWagesQTD(double excessWagesQTD) {
            this.excessWagesQTD = excessWagesQTD;
        }

        public double getSubjectWagesYTD() {
            return subjectWagesYTD;
        }

        public void setSubjectWagesYTD(double subjectWagesYTD) {
            this.subjectWagesYTD = subjectWagesYTD;
        }

        public double getExcessWagesYTD() {
            return excessWagesYTD;
        }

        public void setExcessWagesYTD(double excessWagesYTD) {
            this.excessWagesYTD = excessWagesYTD;
        }

        public List<SubAccount> getSubAccounts() {
            return subAccounts;
        }

        public void setSubAccounts(List<SubAccount> subAccounts) {
            this.subAccounts = subAccounts;
        }
    }

    public static class SubAccount {
        private String wageType;
        private String description;
        private double taxAmount;

        public String getWageType() {
            return wageType;
        }

        public void setWageType(String wageType) {
            this.wageType = wageType;
        }

        public String getDescription() {
            return description;
        }

        public void setDescription(String description) {
            this.description = description;
        }

        public double getTaxAmount() {
            return taxAmount;
        }

        public void setTaxAmount(double taxAmount) {
            this.taxAmount = taxAmount;
        }
    }

    public static class TransactionStamp {
        private String calcDateTime;
        private String steVersion;
        private String schemaVersion;
        private int totalTransactions;
        private int failedTransactions;
        private String transactionType;

        public String getCalcDateTime() {
            return calcDateTime;
        }

        public void setCalcDateTime(String calcDateTime) {
            this.calcDateTime = calcDateTime;
        }

        public String getSteVersion() {
            return steVersion;
        }

        public void setSteVersion(String steVersion) {
            this.steVersion = steVersion;
        }

        public String getSchemaVersion() {
            return schemaVersion;
        }

        public void setSchemaVersion(String schemaVersion) {
            this.schemaVersion = schemaVersion;
        }

        public int getTotalTransactions() {
            return totalTransactions;
        }

        public void setTotalTransactions(int totalTransactions) {
            this.totalTransactions = totalTransactions;
        }

        public int getFailedTransactions() {
            return failedTransactions;
        }

        public void setFailedTransactions(int failedTransactions) {
            this.failedTransactions = failedTransactions;
        }

        public String getTransactionType() {
            return transactionType;
        }

        public void setTransactionType(String transactionType) {
            this.transactionType = transactionType;
        }
    }

    public static class ErrorStatus {
        private int errorCode;
        private String errorMessage;

        public int getErrorCode() {
            return errorCode;
        }

        public void setErrorCode(int errorCode) {
            this.errorCode = errorCode;
        }

        public String getErrorMessage() {
            return errorMessage;
        }

        public void setErrorMessage(String errorMessage) {
            this.errorMessage = errorMessage;
        }
    }
}
