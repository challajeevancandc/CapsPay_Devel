package com.capspay.dto.common;

import java.io.Serializable;

public class StateDto implements Serializable {

	private static final long serialVersionUID = -7978838650764419994L;

	private Integer taxStateId;
	private String stateNum; //State_Num
	private String state; //State_Code
	private String name; //State_Name
	private int isDefaultFedW4; //Is_Default_Fed_W4
	
	public Integer getTaxStateId() {
		return taxStateId;
	}

	public void setTaxStateId(Integer taxStateId) {
		this.taxStateId = taxStateId;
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

	public String getName() {
		return this.state + " - " + name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public int getIsDefaultFedW4() {
		return isDefaultFedW4;
	}

	public void setIsDefaultFedW4(int isDefaultFedW4) {
		this.isDefaultFedW4 = isDefaultFedW4;
	}

}
