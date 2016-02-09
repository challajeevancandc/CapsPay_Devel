package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;

public class PayrollHistoryW4InformationDto implements Serializable {

	private static final long serialVersionUID = -3335022565797752747L;

	private String maritalStatus;
	private Integer federalAllowances;
	private BigDecimal federalAdditionalWh;
	private String residentState;
	private String suiState;
	private Integer Allowances;
	private Integer additionalAllowances;

	public String getMaritalStatus() {
		return maritalStatus;
	}

	public void setMaritalStatus(String maritalStatus) {
		this.maritalStatus = maritalStatus;
	}

	public Integer getFederalAllowances() {
		return federalAllowances;
	}

	public void setFederalAllowances(Integer federalAllowances) {
		this.federalAllowances = federalAllowances;
	}

	public BigDecimal getFederalAdditionalWh() {
		return federalAdditionalWh;
	}

	public void setFederalAdditionalWh(BigDecimal federalAdditionalWh) {
		this.federalAdditionalWh = federalAdditionalWh;
	}

	public String getResidentState() {
		return residentState;
	}

	public void setResidentState(String residentState) {
		this.residentState = residentState;
	}

	public String getSuiState() {
		return suiState;
	}

	public void setSuiState(String suiState) {
		this.suiState = suiState;
	}

	public Integer getAllowances() {
		return Allowances;
	}

	public void setAllowances(Integer allowances) {
		Allowances = allowances;
	}

	public Integer getAdditionalAllowances() {
		return additionalAllowances;
	}

	public void setAdditionalAllowances(Integer additionalAllowances) {
		this.additionalAllowances = additionalAllowances;
	}
}
