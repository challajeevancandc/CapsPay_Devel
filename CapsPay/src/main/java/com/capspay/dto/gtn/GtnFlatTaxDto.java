package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnFlatTaxDto implements Serializable {

	private static final long serialVersionUID = 7476275433269063557L;

	private Integer taxTypeId;
	private Integer eorEmployeeId;
	private String startOfWeek;
	private BigDecimal taxAmount;

	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getStartOfWeek() {
		return startOfWeek;
	}

	public void setStartOfWeek(String startOfWeek) {
		this.startOfWeek = startOfWeek;
	}

	public BigDecimal getTaxAmount() {
		return taxAmount;
	}

	public void setTaxAmount(BigDecimal taxAmount) {
		this.taxAmount = taxAmount;
	}

}
