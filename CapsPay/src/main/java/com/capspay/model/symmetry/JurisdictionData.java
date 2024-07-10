package com.capspay.model.symmetry;
import com.fasterxml.jackson.annotation.JsonProperty;

import javax.persistence.*;
import java.util.Date;
@Entity
@Table(name = "Canada_Jurisdiction_Data", schema = "CapsPay")
public class JurisdictionData {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "Jurisdiction_Data_Id")
    private Long jurisdictionDataId;

    @Column(name = "Regex_Type")
    private String regexType;
    @JsonProperty("isOptional")
    @Column(name = "Is_Optional")
    private Boolean isOptional;

    @Column(name = "Certificate_Line_No")
    private String certificateLineNo;

    @Column(name = "Regex")
    private String regex;

    @Column(name = "Help_Text")
    private String helpText;

    @Column(name = "Parameter_Name")
    private String parameterName;

    @Column(name = "Data_Type")
    private String dataType;

    @Column(name = "Regex_Description")
    private String regexDescription;

    @Column(name = "Default_Value")
    private String defaultValue;

    @Column(name = "Description")
    private String description;

    @Column(name = "Tax_Effective_Date")
    private Date taxEffectiveDate;

    @Column(name = "Province_Code")
    private String provinceCode;

    @Column(name = "Unique_Tax_Id")
    private String uniqueTaxID;

    @Column(name = "Province_Abbreviation")
    private String provinceAbbreviation;

    @ManyToOne
    @JoinColumn(name = "Canada_Tax_Item_Id")
    private CanadaTaxItem canadaTaxItem;

    // Getters and Setters


    public Long getJurisdictionDataId() {
        return jurisdictionDataId;
    }

    public void setJurisdictionDataId(Long jurisdictionDataId) {
        this.jurisdictionDataId = jurisdictionDataId;
    }

    public String getRegexType() {
        return regexType;
    }

    public void setRegexType(String regexType) {
        this.regexType = regexType;
    }
    @JsonProperty("isOptional")
    public Boolean getOptional() {
        return isOptional;
    }
    @JsonProperty("isOptional")
    public void setOptional(Boolean optional) {
        isOptional = optional;
    }

    public String getCertificateLineNo() {
        return certificateLineNo;
    }

    public void setCertificateLineNo(String certificateLineNo) {
        this.certificateLineNo = certificateLineNo;
    }

    public String getRegex() {
        return regex;
    }

    public void setRegex(String regex) {
        this.regex = regex;
    }

    public String getHelpText() {
        return helpText;
    }

    public void setHelpText(String helpText) {
        this.helpText = helpText;
    }

    public String getParameterName() {
        return parameterName;
    }

    public void setParameterName(String parameterName) {
        this.parameterName = parameterName;
    }

    public String getDataType() {
        return dataType;
    }

    public void setDataType(String dataType) {
        this.dataType = dataType;
    }

    public String getRegexDescription() {
        return regexDescription;
    }

    public void setRegexDescription(String regexDescription) {
        this.regexDescription = regexDescription;
    }

    public String getDefaultValue() {
        return defaultValue;
    }

    public void setDefaultValue(String defaultValue) {
        this.defaultValue = defaultValue;
    }

    public String getDescription() {
        return description;
    }

    public void setDescription(String description) {
        this.description = description;
    }

    public Date getTaxEffectiveDate() {
        return taxEffectiveDate;
    }

    public void setTaxEffectiveDate(Date taxEffectiveDate) {
        this.taxEffectiveDate = taxEffectiveDate;
    }

    public String getProvinceCode() {
        return provinceCode;
    }

    public void setProvinceCode(String provinceCode) {
        this.provinceCode = provinceCode;
    }

    public String getUniqueTaxID() {
        return uniqueTaxID;
    }

    public void setUniqueTaxID(String uniqueTaxID) {
        this.uniqueTaxID = uniqueTaxID;
    }

    public String getProvinceAbbreviation() {
        return provinceAbbreviation;
    }

    public void setProvinceAbbreviation(String provinceAbbreviation) {
        this.provinceAbbreviation = provinceAbbreviation;
    }

    public CanadaTaxItem getCanadaTaxItem() {
        return canadaTaxItem;
    }

    public void setCanadaTaxItem(CanadaTaxItem canadaTaxItem) {
        this.canadaTaxItem = canadaTaxItem;
    }
}
