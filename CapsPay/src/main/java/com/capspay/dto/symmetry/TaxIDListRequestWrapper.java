package com.capspay.dto.symmetry;
import com.fasterxml.jackson.annotation.JsonProperty;
public class TaxIDListRequestWrapper {
    @JsonProperty("TaxIDListResponse")
    private TaxIDListResponseDTO taxIDListResponse;

    public TaxIDListResponseDTO getTaxIDListResponse() {
        return taxIDListResponse;
    }

    public void setTaxIDListResponse(TaxIDListResponseDTO taxIDListResponse) {
        this.taxIDListResponse = taxIDListResponse;
    }
}
