package com.capspay.model.symmetry;

import com.fasterxml.jackson.annotation.JsonProperty;

import javax.persistence.*;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

@Entity
@Table(name = "Canada_Tax_Item", schema = "CapsPay")
public class CanadaTaxItem {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Canada_Tax_Item_Id")
    private Long canadaTaxItemId;

    @Column(name = "[Description]")
    private String description;

    @Column(name = "Max_Contribution_Period")
    private Integer maxContributionPeriod;

    @Column(name = "Rate")
    private Integer rate;

    @Column(name = "Lcp_Amount")
    private Integer lcpAmount;

    @Column(name = "Average_Assessment_Rate")
    private Integer averageAssessmentRate;

    @Column(name = "Province_Name")
    private String provinceName;

    @Column(name = "Max_Contribution")
    private Integer maxContribution;

    @Column(name = "Annual_Max")
    private Integer annualMax;

    @Column(name = "Lcp_Rate")
    private Integer lcpRate;

    @Column(name = "Maximum_Insurable")
    private Integer maximumInsurable;
    @JsonProperty("isResident")
    @Column(name = "Is_Resident")
    private Boolean isResident;

    @Column(name = "Basic_Amount")
    private Integer basicAmount;
    @JsonProperty("isEmployerTax")
    @Column(name = "Is_Employer_Tax")
    private Boolean isEmployerTax;

    @Column(name = "Tax_Effective_Date")
    private Date taxEffectiveDate;

    @Column(name = "V1_Rate")
    private Integer v1Rate;

    @Column(name = "Country")
    private String country;

    @Column(name = "Unique_Tax_Id")
    private String uniqueTaxID;

    @Column(name = "Province_Code")
    private String provinceCode;

    @Column(name = "Province_Abbreviation")
    private String provinceAbbreviation;

    @Column(name = "[Version]")
    private Integer version;
    @Column(name = "[Updated_By]")
    private Long updatedBy;
    @Column(name = "[Location_Code]")
    private String locationCode;

    @OneToMany(mappedBy = "canadaTaxItem", cascade = CascadeType.ALL, orphanRemoval = true)
    private List<JurisdictionData> jurisdictionData = new ArrayList<>();


    public Long getCanadaTaxItemId() {
        return canadaTaxItemId;
    }

    public void setCanadaTaxItemId(Long canadaTaxItemId) {
        this.canadaTaxItemId = canadaTaxItemId;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Integer getMaxContributionPeriod() {
        return maxContributionPeriod;
    }

    public void setMaxContributionPeriod(Integer maxContributionPeriod) {
        this.maxContributionPeriod = maxContributionPeriod;
    }

    public Integer getRate() {
        return rate;
    }

    public void setRate(Integer rate) {
        this.rate = rate;
    }

    public Integer getLcpAmount() {
        return lcpAmount;
    }

    public void setLcpAmount(Integer lcpAmount) {
        this.lcpAmount = lcpAmount;
    }

    public Integer getAverageAssessmentRate() {
        return averageAssessmentRate;
    }

    public void setAverageAssessmentRate(Integer averageAssessmentRate) {
        this.averageAssessmentRate = averageAssessmentRate;
    }

    public String getProvinceName() {
        return provinceName;
    }

    public void setProvinceName(String provinceName) {
        this.provinceName = provinceName;
    }

    public Integer getMaxContribution() {
        return maxContribution;
    }

    public void setMaxContribution(Integer maxContribution) {
        this.maxContribution = maxContribution;
    }

    public Integer getAnnualMax() {
        return annualMax;
    }

    public void setAnnualMax(Integer annualMax) {
        this.annualMax = annualMax;
    }

    public Integer getLcpRate() {
        return lcpRate;
    }

    public void setLcpRate(Integer lcpRate) {
        this.lcpRate = lcpRate;
    }

    public Integer getMaximumInsurable() {
        return maximumInsurable;
    }

    public void setMaximumInsurable(Integer maximumInsurable) {
        this.maximumInsurable = maximumInsurable;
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

    public Integer getVersion() {
        return version;
    }

    public void setVersion(Integer version) {
        this.version = version;
    }

    public Long getUpdatedBy() {
        return updatedBy;
    }

    public void setUpdatedBy(Long updatedBy) {
        this.updatedBy = updatedBy;
    }

    public String getLocationCode() {
        return locationCode;
    }

    public void setLocationCode(String locationCode) {
        this.locationCode = locationCode;
    }

    public List<JurisdictionData> getJurisdictionData() {
        return jurisdictionData;
    }

    public void setJurisdictionData(List<JurisdictionData> jurisdictionData) {
        this.jurisdictionData = jurisdictionData;
    }
}