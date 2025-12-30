package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnNonSymmetryTaxWageDetailsDto implements Serializable {

	private static final long serialVersionUID = -3125775552729085807L;

	private Integer taxTypeId;
    private String taxId;
    private BigDecimal wageBaseAnnual;
    private BigDecimal remainingWageBase;


	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

    public String getTaxId() {
        return taxId;
    }

    public void setTaxId(String taxId) {
        this.taxId = taxId;
    }

    public BigDecimal getWageBaseAnnual() {
        return wageBaseAnnual;
    }
    public void setWageBaseAnnual(BigDecimal wageBaseAnnual) {
        this.wageBaseAnnual = wageBaseAnnual;
    }
    public BigDecimal getRemainingWageBase() {
        return remainingWageBase;
    }
    public void setRemainingWageBase(BigDecimal remainingWageBase) {
        this.remainingWageBase = remainingWageBase;
    }
}
