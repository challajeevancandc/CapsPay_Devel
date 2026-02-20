package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class ZoneWagesDto implements Serializable {

    private static final long serialVersionUID = 1L;
    private BigDecimal zone1Wages;
    private BigDecimal zone2Wages;

    public ZoneWagesDto(BigDecimal zone1Wages, BigDecimal zone2Wages) {
        this.zone1Wages = zone1Wages;
        this.zone2Wages = zone2Wages;
    }
    public BigDecimal getZone1Wages() {
        return zone1Wages;
    }
    public void setZone1Wages(BigDecimal zone1Wages) {
        this.zone1Wages = zone1Wages;
    }
    public BigDecimal getZone2Wages() {
        return zone2Wages;
    }
    public void setZone2Wages(BigDecimal zone2Wages) {
        this.zone2Wages = zone2Wages;
    }
}
