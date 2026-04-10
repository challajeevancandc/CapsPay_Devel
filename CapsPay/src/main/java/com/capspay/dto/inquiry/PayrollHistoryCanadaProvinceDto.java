package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;

/**
 * DTO for Canadian Provincial Tax information in Payroll History
 * CPY-3934: Support for Canadian taxes
 */
public class PayrollHistoryCanadaProvinceDto implements Serializable {

    private static final long serialVersionUID = 1L;

    private String province;
    private BigDecimal provinceTaxableGross;
    private BigDecimal provinceWH;
    private BigDecimal provinceTaxTotal;
    private String taxType;
    private String provinceDescription;

    public String getProvince() {
        return province;
    }

    public void setProvince(String province) {
        this.province = province;
    }

    public BigDecimal getProvinceTaxableGross() {
        return provinceTaxableGross;
    }

    public void setProvinceTaxableGross(BigDecimal provinceTaxableGross) {
        this.provinceTaxableGross = provinceTaxableGross;
    }

    public BigDecimal getProvinceWH() {
        return provinceWH;
    }

    public void setProvinceWH(BigDecimal provinceWH) {
        this.provinceWH = provinceWH;
    }

    public BigDecimal getProvinceTaxTotal() {
        return provinceTaxTotal;
    }

    public void setProvinceTaxTotal(BigDecimal provinceTaxTotal) {
        this.provinceTaxTotal = provinceTaxTotal;
    }

    public String getTaxType() {
        return taxType;
    }

    public void setTaxType(String taxType) {
        this.taxType = taxType;
    }

    public String getProvinceDescription() {
        return provinceDescription;
    }

    public void setProvinceDescription(String provinceDescription) {
        this.provinceDescription = provinceDescription;
    }
}