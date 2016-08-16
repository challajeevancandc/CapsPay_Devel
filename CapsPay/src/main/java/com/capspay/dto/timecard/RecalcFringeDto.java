package com.capspay.dto.timecard;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.List;

import com.capspay.dto.common.KeyValuePairDto;

public class RecalcFringeDto implements Serializable {

	private static final long serialVersionUID = -4729904502036170425L;

	private List<KeyValuePairDto> totalList = new ArrayList<KeyValuePairDto>();
	boolean isFringeSuccess;
	private String errorMessage;

	public List<KeyValuePairDto> getTotalList() {
		return totalList;
	}

	public void setTotalList(List<KeyValuePairDto> totalList) {
		this.totalList = totalList;
	}

	public boolean isFringeSuccess() {
		return isFringeSuccess;
	}

	public void setFringeSuccess(boolean isFringeSuccess) {
		this.isFringeSuccess = isFringeSuccess;
	}

	public String getErrorMessage() {
		return errorMessage;
	}

	public void setErrorMessage(String errorMessage) {
		this.errorMessage = errorMessage;
	}


}
