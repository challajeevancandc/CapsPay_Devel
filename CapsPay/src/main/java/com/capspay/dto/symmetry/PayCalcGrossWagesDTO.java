package com.capspay.dto.symmetry;

import java.math.BigDecimal;

public class PayCalcGrossWagesDTO {

    private Long employeeId;
    private Long timecardHeaderId;
    private String locationCode;
    private String wageType;
    private String calcMethodRegularWages;
    private String calcMethodSupplementalWages;
    private BigDecimal hours;
    private BigDecimal grossWages;
    private BigDecimal monthlyGrossWages;
    private BigDecimal quarterlyGrossWages;
    private BigDecimal yearlyGrossWages;
    private String payFrequency;

    private Integer taxTypeId;
    private String taxType;
    private String state;
    private String country;
    private String payDate;

    // Constructors (default and parameterized)

    public PayCalcGrossWagesDTO() {
    }

    public PayCalcGrossWagesDTO(Long employeeId, Long timecardHeaderId, String locationCode, String wageType,
                       String calcMethodRegularWages, String calcMethodSupplementalWages,
                                BigDecimal hours, BigDecimal grossWages, BigDecimal monthlyGrossWages, BigDecimal quarterlyGrossWages, BigDecimal yearlyGrossWages, String payFrequency, Integer taxTypeId, String taxType, String state, String country, String payDate) {
        this.employeeId = employeeId;
        this.timecardHeaderId = timecardHeaderId;
        this.locationCode = locationCode;
        this.wageType = wageType;
        this.calcMethodRegularWages = calcMethodRegularWages;
        this.calcMethodSupplementalWages = calcMethodSupplementalWages;
        this.hours = hours;
        this.grossWages = grossWages;
        this.monthlyGrossWages = monthlyGrossWages;
        this.quarterlyGrossWages = quarterlyGrossWages;
        this.yearlyGrossWages = yearlyGrossWages;
        this.payFrequency = payFrequency;
        this.taxTypeId = taxTypeId;
        this.taxType = taxType;
        this.state = state;
        this.country = country;
        this.payDate = payDate;
    }

    // Getters and setters


    public Long getEmployeeId() {
        return employeeId;
    }

    public void setEmployeeId(Long employeeId) {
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

    public BigDecimal getMonthlyGrossWages() {
        return monthlyGrossWages;
    }

    public void setMonthlyGrossWages(BigDecimal monthlyGrossWages) {
        this.monthlyGrossWages = monthlyGrossWages;
    }

    public BigDecimal getQuarterlyGrossWages() {
        return quarterlyGrossWages;
    }

    public void setQuarterlyGrossWages(BigDecimal quarterlyGrossWages) {
        this.quarterlyGrossWages = quarterlyGrossWages;
    }

    public BigDecimal getYearlyGrossWages() {
        return yearlyGrossWages;
    }

    public void setYearlyGrossWages(BigDecimal yearlyGrossWages) {
        this.yearlyGrossWages = yearlyGrossWages;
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
