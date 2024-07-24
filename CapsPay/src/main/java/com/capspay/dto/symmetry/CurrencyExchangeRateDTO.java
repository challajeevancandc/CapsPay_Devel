package com.capspay.dto.symmetry;

import net.sourceforge.jtds.jdbc.DateTime;

import java.math.BigDecimal;

public class CurrencyExchangeRateDTO {

    private Long currencyExchangeRateId;
    private Integer isoCountryId;
    private String currencyType;
    private BigDecimal exchangeRate;
    private Integer versusIsoCountryId;
    private String versusCountryCurrencyType;
    private DateTime updatedOn;
    private Integer updatedBy;
    private DateTime recordInsertedDate;

    public Long getCurrencyExchangeRateId() {
        return currencyExchangeRateId;
    }

    public void setCurrencyExchangeRateId(Long currencyExchangeRateId) {
        this.currencyExchangeRateId = currencyExchangeRateId;
    }

    public Integer getIsoCountryId() {
        return isoCountryId;
    }

    public void setIsoCountryId(Integer isoCountryId) {
        this.isoCountryId = isoCountryId;
    }

    public String getCurrencyType() {
        return currencyType;
    }

    public void setCurrencyType(String currencyType) {
        this.currencyType = currencyType;
    }

    public BigDecimal getExchangeRate() {
        return exchangeRate;
    }

    public void setExchangeRate(BigDecimal exchangeRate) {
        this.exchangeRate = exchangeRate;
    }

    public Integer getVersusIsoCountryId() {
        return versusIsoCountryId;
    }

    public void setVersusIsoCountryId(Integer versusIsoCountryId) {
        this.versusIsoCountryId = versusIsoCountryId;
    }

    public String getVersusCountryCurrencyType() {
        return versusCountryCurrencyType;
    }

    public void setVersusCountryCurrencyType(String versusCountryCurrencyType) {
        this.versusCountryCurrencyType = versusCountryCurrencyType;
    }

    public DateTime getUpdatedOn() {
        return updatedOn;
    }

    public void setUpdatedOn(DateTime updatedOn) {
        this.updatedOn = updatedOn;
    }

    public Integer getUpdatedBy() {
        return updatedBy;
    }

    public void setUpdatedBy(Integer updatedBy) {
        this.updatedBy = updatedBy;
    }

    public DateTime getRecordInsertedDate() {
        return recordInsertedDate;
    }

    public void setRecordInsertedDate(DateTime recordInsertedDate) {
        this.recordInsertedDate = recordInsertedDate;
    }
}
