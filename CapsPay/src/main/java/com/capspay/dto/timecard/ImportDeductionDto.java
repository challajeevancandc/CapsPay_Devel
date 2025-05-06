package com.capspay.dto.timecard;

public class ImportDeductionDto {

    private String code;

    private String description;

    public ImportDeductionDto() {
    }

    public ImportDeductionDto code(String code) {
        this.code = code;
        return this;
    }

    public String getCode() {
        return code;
    }

    public void setCode(String code) {
        this.code = code;
    }

    public ImportDeductionDto description(String description) {
        this.description = description;
        return this;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }
}

