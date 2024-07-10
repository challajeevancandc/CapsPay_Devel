package com.capspay.dto.symmetry;

import java.math.BigDecimal;

public class PayCalcGrossWagesDTO {

    private String employeeId;
    private Long timecardHeaderId;
    private String locationCode;
    private String wageType;
    private String calcMethodRegularWages;
    private String calcMethodSupplementalWages;
    private BigDecimal hours;
    private BigDecimal grossWages;
    private String payFrequency;

    private Integer taxTypeId;
    private String taxType;
    private String state;
    private String country;
    private String payDate;

    // Constructors (default and parameterized)

    public PayCalcGrossWagesDTO() {
    }

    public PayCalcGrossWagesDTO(String employeeId, Long timecardHeaderId, String locationCode, String wageType,
                       String calcMethodRegularWages, String calcMethodSupplementalWages,
                                BigDecimal hours, BigDecimal grossWages, String payFrequency, Integer taxTypeId, String taxType, String state, String country, String payDate) {
        this.employeeId = employeeId;
        this.timecardHeaderId = timecardHeaderId;
        this.locationCode = locationCode;
        this.wageType = wageType;
        this.calcMethodRegularWages = calcMethodRegularWages;
        this.calcMethodSupplementalWages = calcMethodSupplementalWages;
        this.hours = hours;
        this.grossWages = grossWages;
        this.payFrequency = payFrequency;
        this.taxTypeId = taxTypeId;
        this.taxType = taxType;
        this.state = state;
        this.country = country;
        this.payDate = payDate;
    }

    // Getters and setters

    public String getEmployeeId() {
        return employeeId;
    }

    public void setEmployeeId(String employeeId) {
        this.employeeId = employeeId;
    }

    public Long getTimecardHeaderId() {
        return timecardHeaderId;
    }

    public void setTimecardHeaderId(Long timecardHeaderId) {
        this.timecardHeaderId = timecardHeaderId;
    }

    public String getLocationCode() {
        return locationCode;
    }

    public void setLocationCode(String locationCode) {
        this.locationCode = locationCode;
    }

    public String getWageType() {
        return wageType;
    }

    public void setWageType(String wageType) {
        this.wageType = wageType;
    }

    public String getCalcMethodRegularWages() {
        return calcMethodRegularWages;
    }

    public void setCalcMethodRegularWages(String calcMethodRegularWages) {
        this.calcMethodRegularWages = calcMethodRegularWages;
    }

    public String getCalcMethodSupplementalWages() {
        return calcMethodSupplementalWages;
    }

    public void setCalcMethodSupplementalWages(String calcMethodSupplementalWages) {
        this.calcMethodSupplementalWages = calcMethodSupplementalWages;
    }

    public BigDecimal getHours() {
        return hours;
    }

    public void setHours(BigDecimal hours) {
        this.hours = hours;
    }

    public BigDecimal getGrossWages() {
        return grossWages;
    }

    public void setGrossWages(BigDecimal grossWages) {
        this.grossWages = grossWages;
    }

    public String getPayFrequency() {
        return payFrequency;
    }

    public void setPayFrequency(String payFrequency) {
        this.payFrequency = payFrequency;
    }

    public Integer getTaxTypeId() {
        return taxTypeId;
    }

    public void setTaxTypeId(Integer taxTypeId) {
        this.taxTypeId = taxTypeId;
    }

    public String getTaxType() {
        return taxType;
    }

    public void setTaxType(String taxType) {
        this.taxType = taxType;
    }

    public String getState() {
        return state;
    }

    public void setState(String state) {
        this.state = state;
    }

    public String getCountry() {
        return country;
    }

    public void setCountry(String country) {
        this.country = country;
    }

    public String getPayDate() {
        return payDate;
    }

    public void setPayDate(String payDate) {
        this.payDate = payDate;
    }
}
