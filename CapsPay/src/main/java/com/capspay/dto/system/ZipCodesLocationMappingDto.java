package com.capspay.dto.system;

public class ZipCodesLocationMappingDto {

    private Integer zipCodesLocationId;
    private Integer zipCodeId;
    private String zipCode;
    private Integer locationId;
    private String locationCode;
    private String locationName;
    private String locationState;
    private String country;
    private Integer deleted;
    private String createDatetime;
    private Integer updateCount;
    private String updateDatetime;
    private Integer updateUser;
    private String userId;

    public Integer getZipCodesLocationId() {
        return zipCodesLocationId;
    }

    public void setZipCodesLocationId(Integer zipCodesLocationId) {
        this.zipCodesLocationId = zipCodesLocationId;
    }

    public Integer getZipCodeId() {
        return zipCodeId;
    }

    public void setZipCodeId(Integer zipCodeId) {
        this.zipCodeId = zipCodeId;
    }

    public String getZipCode() {
        return zipCode;
    }

    public void setZipCode(String zipCode) {
        this.zipCode = zipCode;
    }

    public Integer getLocationId() {
        return locationId;
    }

    public void setLocationId(Integer locationId) {
        this.locationId = locationId;
    }

    public String getLocationCode() {
        return locationCode;
    }

    public void setLocationCode(String locationCode) {
        this.locationCode = locationCode;
    }

    public String getLocationName() {
        return locationName;
    }

    public void setLocationName(String locationName) {
        this.locationName = locationName;
    }

    public String getLocationState() {
        return locationState;
    }

    public void setLocationState(String locationState) {
        this.locationState = locationState;
    }

    public String getCountry() {
        return country;
    }

    public void setCountry(String country) {
        this.country = country;
    }

    public Integer getDeleted() {
        return deleted;
    }

    public void setDeleted(Integer deleted) {
        this.deleted = deleted;
    }

    public String getCreateDatetime() {
        return createDatetime;
    }

    public void setCreateDatetime(String createDatetime) {
        this.createDatetime = createDatetime;
    }

//    public Integer getCreatedUser() {
//        return createdUser;
//    }
//
//    public void setCreatedUser(Integer createdUser) {
//        this.createdUser = createdUser;
//    }

    public Integer getUpdateCount() {
        return updateCount;
    }

    public void setUpdateCount(Integer updateCount) {
        this.updateCount = updateCount;
    }

    public String getUpdateDatetime() {
        return updateDatetime;
    }

    public void setUpdateDatetime(String updateDatetime) {
        this.updateDatetime = updateDatetime;
    }

    public Integer getUpdateUser() {
        return updateUser;
    }

    public void setUpdateUser(Integer updateUser) {
        this.updateUser = updateUser;
    }

    public String getUserId() {
        return userId;
    }

    public void setUserId(String userId) {
        this.userId = userId;
    }
}
