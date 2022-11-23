package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class EOREmployeeHandlingFeeDto implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private long eorEmployeeId;
	private BigDecimal amount = BigDecimal.ZERO;
	private BigDecimal hfByEmpLocation = BigDecimal.ZERO;
	private String workCity;
	private String workZip;
	
	public long getEorEmployeeId() {
		return eorEmployeeId;
	}
	public void setEorEmployeeId(long eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}
	public BigDecimal getAmount() {
		return amount;
	}
	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}
	public BigDecimal getHfByEmpLocation() {
		return hfByEmpLocation;
	}
	public void setHfByEmpLocation(BigDecimal hfByEmpLocation) {
		this.hfByEmpLocation = hfByEmpLocation;
	}
	public String getWorkCity() {
		return workCity;
	}
	public void setWorkCity(String workCity) {
		this.workCity = workCity;
	}
	public String getWorkZip() {
		return workZip;
	}
	public void setWorkZip(String workZip) {
		this.workZip = workZip;
	}
}