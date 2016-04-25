package com.capspay.dto.gtn;

import java.io.Serializable;

public class StateTranslationData implements Serializable {

	private static final long serialVersionUID = 7624473668886362856L;

	private String stateNum;
	private String state;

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

}
