package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

public class GtnFederalWhCertificateDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long eorEmployeeId;
	private String effectiveDate;
	private String effectiveAddressDate;

	// Federal

	private int filingStatus;
	private int numOfAllowances;
	private BigDecimal additionalWh = BigDecimal.ZERO;
	private Long eorEmployeeW4FedId;
	private int isExempt;
	private int isFwtExempt;
	private int isFwtExemptExpired;
	private int isGwtExemptExpired;
	private String exemptExpiry;
	private int isSuiResState;
	private int isSpecifySuiState;
	private String resState;
	private String suiState;
	private int isCurrentW4Federal;

	// State

	private String searchStates;
	private String stateW4EffectiveDate;
	private String stateNum;
	private String state;
	private String internalParamName;
	private String paramValue;
    private Integer includeGTLIncomeInFIT;
	public Long getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Long eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public String getEffectiveAddressDate() {
		return effectiveAddressDate;
	}

	public void setEffectiveAddressDate(String effectiveAddressDate) {
		this.effectiveAddressDate = effectiveAddressDate;
	}

	public int getFilingStatus() {
		return filingStatus;
	}

	public void setFilingStatus(int filingStatus) {
		this.filingStatus = filingStatus;
	}

	public int getNumOfAllowances() {
		return numOfAllowances;
	}

	public void setNumOfAllowances(int numOfAllowances) {
		this.numOfAllowances = numOfAllowances;
	}

	public BigDecimal getAdditionalWh() {
		return additionalWh;
	}

	public void setAdditionalWh(BigDecimal additionalWh) {
		this.additionalWh = additionalWh;
	}

	public Long getEorEmployeeW4FedId() {
		return eorEmployeeW4FedId;
	}

	public void setEorEmployeeW4FedId(Long eorEmployeeW4FedId) {
		this.eorEmployeeW4FedId = eorEmployeeW4FedId;
	}

	public int getIsExempt() {
		return isExempt;
	}

	public void setIsExempt(int isExempt) {
		this.isExempt = isExempt;
	}

	public int getIsFwtExempt() {
		return isFwtExempt;
	}

	public void setIsFwtExempt(int isFwtExempt) {
		this.isFwtExempt = isFwtExempt;
	}

	public int getIsFwtExemptExpired() {
		return isFwtExemptExpired;
	}

	public void setIsFwtExemptExpired(int isFwtExemptExpired) {
		this.isFwtExemptExpired = isFwtExemptExpired;
	}

	public int getIsGwtExemptExpired() {
		return isGwtExemptExpired;
	}

	public void setIsGwtExemptExpired(int isGwtExemptExpired) {
		this.isGwtExemptExpired = isGwtExemptExpired;
	}

	public String getExemptExpiry() {
		return exemptExpiry;
	}

	public void setExemptExpiry(String exemptExpiry) {
		this.exemptExpiry = exemptExpiry;
	}

	public int getIsSuiResState() {
		return isSuiResState;
	}

	public void setIsSuiResState(int isSuiResState) {
		this.isSuiResState = isSuiResState;
	}

	public int getIsSpecifySuiState() {
		return isSpecifySuiState;
	}

	public void setIsSpecifySuiState(int isSpecifySuiState) {
		this.isSpecifySuiState = isSpecifySuiState;
	}

	public String getResState() {
		return resState;
	}

	public void setResState(String resState) {
		this.resState = resState;
	}

	public String getSuiState() {
		return suiState;
	}

	public void setSuiState(String suiState) {
		this.suiState = suiState;
	}

	public int getIsCurrentW4Federal() {
		return isCurrentW4Federal;
	}

	public void setIsCurrentW4Federal(int isCurrentW4Federal) {
		this.isCurrentW4Federal = isCurrentW4Federal;
	}

	public String getSearchStates() {
		return searchStates;
	}

	public void setSearchStates(String searchStates) {
		this.searchStates = searchStates;
	}

	public String getStateW4EffectiveDate() {
		return stateW4EffectiveDate;
	}

	public void setStateW4EffectiveDate(String stateW4EffectiveDate) {
		this.stateW4EffectiveDate = stateW4EffectiveDate;
	}

	public String getStateNum() {
		return stateNum;
	}

	public void setStateNum(String stateNum) {
		this.stateNum = stateNum;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getInternalParamName() {
		return internalParamName;
	}

	public void setInternalParamName(String internalParamName) {
		this.internalParamName = internalParamName;
	}

	public String getParamValue() {
		return paramValue;
	}

	public void setParamValue(String paramValue) {
		this.paramValue = paramValue;
	}

	public Integer getIncludeGTLIncomeInFIT() {
		return includeGTLIncomeInFIT;
	}

	public void setIncludeGTLIncomeInFIT(Integer includeGTLIncomeInFIT) {
		this.includeGTLIncomeInFIT = includeGTLIncomeInFIT;
	}
	
	
}
