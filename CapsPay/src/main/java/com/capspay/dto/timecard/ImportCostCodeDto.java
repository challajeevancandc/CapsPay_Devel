package com.capspay.dto.timecard;

public class ImportCostCodeDto {

    private String costcode;

    private String costCodeDescription;

    public ImportCostCodeDto() {
    }

    public ImportCostCodeDto costcode(String costcode) {
        this.costcode = costcode;
        return this;
    }

    public String getCostcode() {
        return costcode;
    }

    public void setCostcode(String costcode) {
        this.costcode = costcode;
    }

    public ImportCostCodeDto costCodeDescription(String costCodeDescription) {
        this.costCodeDescription = costCodeDescription;
        return this;
    }

    public String getCostCodeDescription() {
        return costCodeDescription;
    }

    public void setCostCodeDescription(String costCodeDescription) {
        this.costCodeDescription = costCodeDescription;
    }
}