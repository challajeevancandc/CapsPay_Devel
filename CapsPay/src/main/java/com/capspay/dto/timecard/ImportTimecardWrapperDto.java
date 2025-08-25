package com.capspay.dto.timecard;

public class ImportTimecardWrapperDto {
    private String key;
    private ImportTimecardDto value;

    public ImportTimecardWrapperDto() {}

    public ImportTimecardWrapperDto(String key, ImportTimecardDto value) {
        this.key = key;
        this.value = value;
    }

    public String getKey() {
        return key;
    }
    public void setKey(String key) {
        this.key = key;
    }
    public ImportTimecardDto getValue() {
        return value;
    }
    public void setValue(ImportTimecardDto value) {
        this.value = value;
    }

}
