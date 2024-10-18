package com.capspay.dto.symmetry;

import com.fasterxml.jackson.annotation.JsonIgnore;
import com.fasterxml.jackson.annotation.JsonProperty;
import com.fasterxml.jackson.annotation.JsonRootName;

import java.util.Date;
@JsonRootName(value = "jurisdictionData")
public class JurisdictionDataDTO {
    @JsonProperty("regexType")
    private String regexType;
    @JsonProperty("isOptional")
    private Boolean isOptional;
    @JsonProperty("certificateLineNo")
    private String certificateLineNo;
    @JsonProperty("regex")
    private String regex;
    @JsonProperty("helpText")
    private String helpText;
    @JsonProperty("parameterName")
    private String parameterName;
    @JsonProperty("dataType")
    private String dataType;
    @JsonProperty("regexDescription")
    private String regexDescription;
    @JsonProperty("defaultValue")
    private String defaultValue;
    @JsonProperty("description")
    private String description;
    @JsonProperty("taxEffectiveDate")
    private Date taxEffectiveDate;
    @JsonProperty("provinceCode")
    private String provinceCode;
    @JsonProperty("uniqueTaxID")
    private String uniqueTaxID;
    @JsonProperty("provinceAbbreviation")
    private String provinceAbbreviation;

    @JsonIgnore
    private String listValues;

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

    public String getListValues() {
        return listValues;
    }

    public void setListValues(String listValues) {
        this.listValues = listValues;
    }
}
