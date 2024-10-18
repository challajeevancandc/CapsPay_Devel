package com.capspay.dto.symmetry;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.annotation.JsonRootName;

import java.util.Date;
import java.util.List;
@JsonRootName("taxItem")
public class TaxItemDTO {
    @JsonProperty("description")
    private String description;
    @JsonProperty("max_contribution_period")
    private Integer max_contribution_period;
    @JsonProperty("rate")
    private Integer rate;
    @JsonProperty("LCPAmount")
    private Integer LCPAmount;
    @JsonProperty("AverageAssessmentRate")
    private Integer AverageAssessmentRate;
    @JsonProperty("provinceName")
    private String provinceName;
    @JsonProperty("max_contribution")
    private Integer max_contribution;
    @JsonProperty("annual_max")
    private Integer annual_max;
    @JsonProperty("LCPRate")
    private Integer LCPRate;
    @JsonProperty("MaximumInsurable")
    private Integer MaximumInsurable;
    @JsonProperty("isResident")
    private Boolean isResident;
    private Integer basicAmount;

    @JsonProperty("isEmployerTax")
    private Boolean isEmployerTax;
    @JsonProperty("taxEffectiveDate")
    private Date taxEffectiveDate;
    @JsonProperty("v1Rate")
    private Integer v1Rate;
    @JsonProperty("country")
    private String country;
    @JsonProperty("uniqueTaxID")
    private String uniqueTaxID;
    @JsonProperty("provinceCode")
    private String provinceCode;
    @JsonProperty("provinceAbbreviation")
    private String provinceAbbreviation;
    @JsonProperty("jurisdictionData")
    private List<JurisdictionDataDTO> jurisdictionData;

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Integer getMax_contribution_period() {
        return max_contribution_period;
    }

    public void setMax_contribution_period(Integer max_contribution_period) {
        this.max_contribution_period = max_contribution_period;
    }

    public Integer getRate() {
        return rate;
    }

    public void setRate(Integer rate) {
        this.rate = rate;
    }

    public Integer getLCPAmount() {
        return LCPAmount;
    }

    public void setLCPAmount(Integer LCPAmount) {
        this.LCPAmount = LCPAmount;
    }

    public Integer getAverageAssessmentRate() {
        return AverageAssessmentRate;
    }

    public void setAverageAssessmentRate(Integer averageAssessmentRate) {
        AverageAssessmentRate = averageAssessmentRate;
    }

    public String getProvinceName() {
        return provinceName;
    }

    public void setProvinceName(String provinceName) {
        this.provinceName = provinceName;
    }

    public Integer getMax_contribution() {
        return max_contribution;
    }

    public void setMax_contribution(Integer max_contribution) {
        this.max_contribution = max_contribution;
    }

    public Integer getAnnual_max() {
        return annual_max;
    }

    public void setAnnual_max(Integer annual_max) {
        this.annual_max = annual_max;
    }

    public Integer getLCPRate() {
        return LCPRate;
    }

    public void setLCPRate(Integer LCPRate) {
        this.LCPRate = LCPRate;
    }

    public Integer getMaximumInsurable() {
        return MaximumInsurable;
    }

    public void setMaximumInsurable(Integer maximumInsurable) {
        MaximumInsurable = maximumInsurable;
    }

    @JsonProperty("isResident")
    public Boolean getResident() {
        return isResident;
    }

    @JsonProperty("isResident")
    public void setResident(Boolean resident) {
        isResident = resident;
    }

    public Integer getBasicAmount() {
        return basicAmount;
    }

    public void setBasicAmount(Integer basicAmount) {
        this.basicAmount = basicAmount;
    }
    @JsonProperty("isEmployerTax")
    public Boolean getEmployerTax() {
        return isEmployerTax;
    }
    @JsonProperty("isEmployerTax")
    public void setEmployerTax(Boolean employerTax) {
        isEmployerTax = employerTax;
    }

    public Date getTaxEffectiveDate() {
        return taxEffectiveDate;
    }

    public void setTaxEffectiveDate(Date taxEffectiveDate) {
        this.taxEffectiveDate = taxEffectiveDate;
    }

    public Integer getV1Rate() {
        return v1Rate;
    }

    public void setV1Rate(Integer v1Rate) {
        this.v1Rate = v1Rate;
    }

    public String getCountry() {
        return country;
    }

    public void setCountry(String country) {
        this.country = country;
    }

    public String getUniqueTaxID() {
        return uniqueTaxID;
    }

    public void setUniqueTaxID(String uniqueTaxID) {
        this.uniqueTaxID = uniqueTaxID;
    }

    public String getProvinceCode() {
        return provinceCode;
    }

    public void setProvinceCode(String provinceCode) {
        this.provinceCode = provinceCode;
    }

    public String getProvinceAbbreviation() {
        return provinceAbbreviation;
    }

    public void setProvinceAbbreviation(String provinceAbbreviation) {
        this.provinceAbbreviation = provinceAbbreviation;
    }
    @JsonProperty("jurisdictionData")
    public List<JurisdictionDataDTO> getJurisdictionData() {
        return jurisdictionData;
    }

    @JsonProperty("jurisdictionData")
    public void setJurisdictionData(List<JurisdictionDataDTO> jurisdictionData) {
        this.jurisdictionData = jurisdictionData;
    }
}
