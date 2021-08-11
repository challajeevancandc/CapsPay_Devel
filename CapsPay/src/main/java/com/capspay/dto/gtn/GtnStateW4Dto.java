package com.capspay.dto.gtn;

import java.io.Serializable;

public class GtnStateW4Dto implements Serializable {

	private static final long serialVersionUID = 1L;

	private String state;
	private String stateNum;

	private String internalParmName;
	private String parmValue;
	private String stateW4EffectiveDate;
	private String w4Source;
	private String uTaxId;
	private Integer eorEmployeeId;

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getStateNum() {
		return stateNum;
	}

	public void setStateNum(String stateNum) {
		this.stateNum = stateNum;
	}

	public String getInternalParmName() {
		return internalParmName;
	}

	public void setInternalParmName(String internalParmName) {
		this.internalParmName = internalParmName;
	}

	public String getParmValue() {
		return parmValue;
	}

	public void setParmValue(String parmValue) {
		this.parmValue = parmValue;
	}

	public String getStateW4EffectiveDate() {
		return stateW4EffectiveDate;
	}

	public void setStateW4EffectiveDate(String stateW4EffectiveDate) {
		this.stateW4EffectiveDate = stateW4EffectiveDate;
	}

	public String getW4Source() {
		return w4Source;
	}

	public void setW4Source(String w4Source) {
		this.w4Source = w4Source;
	}

	public String getuTaxId() {
		return uTaxId;
	}

	public void setuTaxId(String uTaxId) {
		this.uTaxId = uTaxId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

}