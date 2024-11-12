package com.capspay.dto.system;

import java.math.BigDecimal;
import java.util.Date;

public class CurrencyExchangeDto {
    private Integer currencyExchangeRateId;
    private Integer isoCountryId;
    private String isoCountry;
    private String currencyType;
    private BigDecimal exchangeRate;
    private Integer versusIsoCountryId;
    private String versusIsoCountry;
    private String versusCountryCurrencyType;
    private Integer updateUser;
    private String userId;
    private Date updateDatetime;
    private Integer deleted;

    public Integer getCurrencyExchangeRateId() {
        return currencyExchangeRateId;
    }

    public void setCurrencyExchangeRateId(Integer currencyExchangeRateId) {
        this.currencyExchangeRateId = currencyExchangeRateId;
    }

    public Integer getIsoCountryId() {
        return isoCountryId;
    }

    public void setIsoCountryId(Integer isoCountryId) {
        this.isoCountryId = isoCountryId;
    }

    public String getIsoCountry() {
        return isoCountry;
    }

    public void setIsoCountry(String isoCountry) {
        this.isoCountry = isoCountry;
    }

    public String getCurrencyType() {
        return currencyType;
    }

    public void setCurrencyType(String currencyType) {
        this.currencyType = currencyType;
    }

    public Integer getVersusIsoCountryId() {
        return versusIsoCountryId;
    }

    public void setVersusIsoCountryId(Integer versusIsoCountryId) {
        this.versusIsoCountryId = versusIsoCountryId;
    }

    public BigDecimal getExchangeRate() {
        return exchangeRate;
    }

    public void setExchangeRate(BigDecimal exchangeRate) {
        this.exchangeRate = exchangeRate;
    }

    public String getVersusIsoCountry() {
        return versusIsoCountry;
    }

    public void setVersusIsoCountry(String versusIsoCountry) {
        this.versusIsoCountry = versusIsoCountry;
    }

    public String getVersusCountryCurrencyType() {
        return versusCountryCurrencyType;
    }

    public void setVersusCountryCurrencyType(String versusCountryCurrencyType) {
        this.versusCountryCurrencyType = versusCountryCurrencyType;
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

    public Date getUpdateDatetime() {
        return updateDatetime;
    }

    public void setUpdateDatetime(Date updateDatetime) {
        this.updateDatetime = updateDatetime;
    }

    public Integer getDeleted() {
        return deleted;
    }

    public void setDeleted(Integer deleted) {
        this.deleted = deleted;
    }
}
