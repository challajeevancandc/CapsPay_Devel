package com.capspay.dto.timecard;

public class ImportProjectWorkLocationDto {

    private String locationCode;

    private String locationZipCode;

    public ImportProjectWorkLocationDto() {
    }

    public ImportProjectWorkLocationDto locationCode(String locationCode) {
        this.locationCode = locationCode;
        return this;
    }

    public String getLocationCode() {
        return locationCode;
    }

    public void setLocationCode(String locationCode) {
        this.locationCode = locationCode;
    }

    public ImportProjectWorkLocationDto locationZipCode(String locationZipCode) {
        this.locationZipCode = locationZipCode;
        return this;
    }

    public String getLocationZipCode() {
        return locationZipCode;
    }

    public void setLocationZipCode(String locationZipCode) {
        this.locationZipCode = locationZipCode;
    }
}

