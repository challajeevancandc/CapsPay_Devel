package com.capspay.dto.symmetry;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.annotation.JsonRootName;

@JsonRootName(value = "taxIDSearch")
public class TaxIDSearchDTO {
    private String payDate;
    private String taxIDSearchString;

    public String getPayDate() {
        return payDate;
    }
    @JsonProperty("payDate")
    public void setPayDate(String payDate) {
        this.payDate = payDate;
    }

    public String getTaxIDSearchString() {
        return taxIDSearchString;
    }
    @JsonProperty("taxIDSearchString")
    public void setTaxIDSearchString(String taxIDSearchString) {
        this.taxIDSearchString = taxIDSearchString;
    }
}
