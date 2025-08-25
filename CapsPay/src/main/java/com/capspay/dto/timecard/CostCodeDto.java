package com.capspay.dto.timecard;

public class CostCodeDto {
    private String header;
    private String value;

    // Constructors
    public CostCodeDto() {}

    public CostCodeDto(String header, String value) {
        this.header = header;
        this.value = value;
    }

    // Getters and Setters
    public String getHeader() {
        return header;
    }

    public void setHeader(String header) {
        this.header = header;
    }

    public String getValue() {
        return value;
    }

    public void setValue(String value) {
        this.value = value;
    }
}
