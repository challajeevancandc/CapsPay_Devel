package com.capspay.dto.timecard;

import java.math.BigDecimal;

public class ImportPaytypeDto {

    private Integer units;

    private String payTypeCode;

    private String payTypeDescription;

    private BigDecimal calcRate;

    public ImportPaytypeDto() {
    }

    public ImportPaytypeDto units(Integer units) {
        this.units = units;
        return this;
    }

    public Integer getUnits() {
        return units;
    }

    public void setUnits(Integer units) {
        this.units = units;
    }

    public ImportPaytypeDto payTypeCode(String payTypeCode) {
        this.payTypeCode = payTypeCode;
        return this;
    }

    public String getPayTypeCode() {
        return payTypeCode;
    }

    public void setPayTypeCode(String payTypeCode) {
        this.payTypeCode = payTypeCode;
    }

    public ImportPaytypeDto payTypeDescription(String payTypeDescription) {
        this.payTypeDescription = payTypeDescription;
        return this;
    }

    public String getPayTypeDescription() {
        return payTypeDescription;
    }

    public void setPayTypeDescription(String payTypeDescription) {
        this.payTypeDescription = payTypeDescription;
    }

    public ImportPaytypeDto calcRate(BigDecimal calcRate) {
        this.calcRate = calcRate;
        return this;
    }

    public BigDecimal getCalcRate() {
        return calcRate;
    }

    public void setCalcRate(BigDecimal calcRate) {
        this.calcRate = calcRate;
    }
}