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
	private Integer isWorkedHours;
	private BigDecimal nonWorkedHours;
	private BigDecimal nonTaxableSDIValue = BigDecimal.ZERO;
	private String stateGeoCode;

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

	public Integer getIsWorkedHours() {
		return isWorkedHours;
	}

	public void setIsWorkedHours(Integer isWorkedHours) {
		this.isWorkedHours = isWorkedHours;
	}

	public BigDecimal getNonWorkedHours() {
		return nonWorkedHours;
	}

	public void setNonWorkedHours(BigDecimal nonWorkedHours) {
		this.nonWorkedHours = nonWorkedHours;
	}

	public BigDecimal getNonTaxableSDIValue() {
		return nonTaxableSDIValue;
	}

	public void setNonTaxableSDIValue(BigDecimal nonTaxableSDIValue) {
		this.nonTaxableSDIValue = nonTaxableSDIValue;
	}

	public String getStateGeoCode() {
		return stateGeoCode;
	}

	public void setStateGeoCode(String stateGeoCode) {
		this.stateGeoCode = stateGeoCode;
	}
}
