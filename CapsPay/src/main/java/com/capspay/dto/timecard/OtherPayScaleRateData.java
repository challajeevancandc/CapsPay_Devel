package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class OtherPayScaleRateData implements Serializable {

	private static final long serialVersionUID = -7159721543349802134L;

	private BigDecimal contractScaleRate;
	private int isAffectsOtRate;
	private String amPayCode;
	private int isPayUsingOccScaleRate;
	private Integer otherPayAssignmentId;
	private String tk1Value;
	private String tk2Value;
	private String tk3Value;
	private String tk4Value;
	private String tk5Value;
	private String tk6Value;
	private String tk7Value;
	private String tk8Value;
	private String tk9Value;
	private String tk10Value;
	

	public BigDecimal getContractScaleRate() {
		return contractScaleRate;
	}

	public void setContractScaleRate(BigDecimal contractScaleRate) {
		this.contractScaleRate = contractScaleRate;
	}

	public int getIsAffectsOtRate() {
		return isAffectsOtRate;
	}

	public void setIsAffectsOtRate(int isAffectsOtRate) {
		this.isAffectsOtRate = isAffectsOtRate;
	}

	public String getAmPayCode() {
		return amPayCode;
	}

	public void setAmPayCode(String amPayCode) {
		this.amPayCode = amPayCode;
	}

	public int getIsPayUsingOccScaleRate() {
		return isPayUsingOccScaleRate;
	}

	public void setIsPayUsingOccScaleRate(int isPayUsingOccScaleRate) {
		this.isPayUsingOccScaleRate = isPayUsingOccScaleRate;
	}

	public Integer getOtherPayAssignmentId() {
		return otherPayAssignmentId;
	}

	public void setOtherPayAssignmentId(Integer otherPayAssignmentId) {
		this.otherPayAssignmentId = otherPayAssignmentId;
	}

	public String getTk1Value() {
		return tk1Value;
	}

	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}

	public String getTk2Value() {
		return tk2Value;
	}

	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}

	public String getTk3Value() {
		return tk3Value;
	}

	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}

	public String getTk4Value() {
		return tk4Value;
	}

	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}

	public String getTk5Value() {
		return tk5Value;
	}

	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}

	public String getTk6Value() {
		return tk6Value;
	}

	public void setTk6Value(String tk6Value) {
		this.tk6Value = tk6Value;
	}

	public String getTk7Value() {
		return tk7Value;
	}

	public void setTk7Value(String tk7Value) {
		this.tk7Value = tk7Value;
	}

	public String getTk8Value() {
		return tk8Value;
	}

	public void setTk8Value(String tk8Value) {
		this.tk8Value = tk8Value;
	}

	public String getTk9Value() {
		return tk9Value;
	}

	public void setTk9Value(String tk9Value) {
		this.tk9Value = tk9Value;
	}

	public String getTk10Value() {
		return tk10Value;
	}

	public void setTk10Value(String tk10Value) {
		this.tk10Value = tk10Value;
	}

}
