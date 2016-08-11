package com.capspay.dto.batch;

import java.io.Serializable;
import java.util.List;

import com.capspay.utils.ResponseList;

public class ComputeBatchDto implements Serializable {

	private static final long serialVersionUID = -8823988339269407495L;

	private ResponseList<List<TimecardDto>> responseList;
	private String batchErrorStatus;

	public ResponseList<List<TimecardDto>> getResponseList() {
		return responseList;
	}

	public void setResponseList(ResponseList<List<TimecardDto>> responseList) {
		this.responseList = responseList;
	}

	public String getBatchErrorStatus() {
		return batchErrorStatus;
	}

	public void setBatchErrorStatus(String batchErrorStatus) {
		this.batchErrorStatus = batchErrorStatus;
	}

}
