package com.capspay.dto.symmetry;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.annotation.JsonRootName;

import java.util.List;
@JsonRootName(value = "TaxIDListRequest")
public class TaxIDListRequestDTO {
    @JsonProperty("taxIDSearch")
    private List<TaxIDSearchDTO> taxIDSearch;
    @JsonProperty("taxIDSearch")
    public List<TaxIDSearchDTO> getTaxIDSearch() {
        return taxIDSearch;
    }
    @JsonProperty("taxIDSearch")
    public void setTaxIDSearch(List<TaxIDSearchDTO> taxIDSearch) {
        this.taxIDSearch = taxIDSearch;
    }
}
