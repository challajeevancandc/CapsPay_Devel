package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

import com.symmetry.ste.CalcMethod;

public class GtnStateGrossDataDetails implements Serializable {

	private static final long serialVersionUID = -5578838613797095797L;

	private CalcMethod stateCalculationMethod;
	private BigDecimal stateWages = BigDecimal.ZERO;
	private BigDecimal stateHours = BigDecimal.ZERO;
	private String stateCode;
	

	public CalcMethod getStateCalculationMethod() {
		return stateCalculationMethod;
	}

	public void setStateCalculationMethod(CalcMethod stateCalculationMethod) {
		this.stateCalculationMethod = stateCalculationMethod;
	}

	public BigDecimal getStateWages() {
		return stateWages;
	}

	public void setStateWages(BigDecimal stateWages) {
		this.stateWages = stateWages;
	}

	public BigDecimal getStateHours() {
		return stateHours;
	}

	public void setStateHours(BigDecimal stateHours) {
		this.stateHours = stateHours;
	}

	public String getStateCode() {
		return stateCode;
	}

	public void setStateCode(String stateCode) {
		this.stateCode = stateCode;
	}

}
