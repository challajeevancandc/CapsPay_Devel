package com.capspay.dto.symmetry;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.annotation.JsonRootName;

import java.util.List;
public class TaxIDListResponseDTO {
    @JsonProperty("transactionStamp")
    private TransactionStampDTO transactionStamp;

    @JsonProperty("errorStatus")
    private ErrorStatusDTO errorStatus;

    @JsonProperty("taxItem")
    private List<TaxItemDTO> taxItem;

    public TransactionStampDTO getTransactionStamp() {
        return transactionStamp;
    }

    public void setTransactionStamp(TransactionStampDTO transactionStamp) {
        this.transactionStamp = transactionStamp;
    }

    public ErrorStatusDTO getErrorStatus() {
        return errorStatus;
    }

    public void setErrorStatus(ErrorStatusDTO errorStatus) {
        this.errorStatus = errorStatus;
    }

    @JsonProperty("taxItem")
    public List<TaxItemDTO> getTaxItem() {
        return taxItem;
    }
    @JsonProperty("taxItem")
    public void setTaxItem(List<TaxItemDTO> taxItem) {
        this.taxItem = taxItem;
    }
}
