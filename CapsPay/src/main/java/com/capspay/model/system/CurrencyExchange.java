package com.capspay.model.system;

import javax.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Date;

@Entity
@Table(name = "currency_exchange_rates")
public class CurrencyExchange {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "currency_exchange_rate_id")
    private Integer currencyExchangeRateId;

    @Column(name = "Iso_Country_Id")
    private Integer isoCountryId;

    @Column(name = "Currency_Type")
    private String currencyType;

    @Column(name = "Exchange_Rate", precision = 5, scale = 2)
    private BigDecimal exchangeRate;

    @Column(name = "Versus_Iso_Country_Id")
    private Integer versusIsoCountryId;

    @Column(name = "Versus_Country_Currency_Type")
    private String versusCountryCurrencyType;

    @Column(name = "updated_on")
    private Date updatedOn;

    @Column(name = "updated_by")
    private Integer updateUser;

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

    public Integer getUpdateUser() {
        return updateUser;
    }

    public void setUpdateUser(Integer updateUser) {
        this.updateUser = updateUser;
    }

    public Date getUpdatedOn() {
        return updatedOn;
    }

    public void setUpdatedOn(Date updatedOn) {
        this.updatedOn = updatedOn;
    }
}

