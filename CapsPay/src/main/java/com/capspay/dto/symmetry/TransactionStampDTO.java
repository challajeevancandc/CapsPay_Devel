package com.capspay.dto.symmetry;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.annotation.JsonRootName;

@JsonRootName("transactionStamp")
public class TransactionStampDTO {
    @JsonProperty("schemaVersion")
    private String schemaVersion;

    @JsonProperty("transactionType")
    private String transactionType;

    @JsonProperty("totalTransactions")
    private int totalTransactions;

    @JsonProperty("failedTransactions")
    private int failedTransactions;

    @JsonProperty("steVersion")
    private String steVersion;

    @JsonProperty("calcDateTime")
    private String calcDateTime;

    public String getSchemaVersion() {
        return schemaVersion;
    }

    public void setSchemaVersion(String schemaVersion) {
        this.schemaVersion = schemaVersion;
    }

    public String getTransactionType() {
        return transactionType;
    }

    public void setTransactionType(String transactionType) {
        this.transactionType = transactionType;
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

    public String getSteVersion() {
        return steVersion;
    }

    public void setSteVersion(String steVersion) {
        this.steVersion = steVersion;
    }

    public String getCalcDateTime() {
        return calcDateTime;
    }

    public void setCalcDateTime(String calcDateTime) {
        this.calcDateTime = calcDateTime;
    }
}
