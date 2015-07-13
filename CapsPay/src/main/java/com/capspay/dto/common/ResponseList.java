package com.capspay.dto.common;

import java.io.Serializable;
import java.util.List;

import com.capspay.dto.system.LookupDto;

public class ResponseList implements Serializable {

	private static final long serialVersionUID = 5561074953987078850L;

	private List<LookupDto> contractTypeList;
	private List<LookupDto> timeRoundingDayMinsList;
	private List<LookupDto> timeRoundingPunchMinsList;
	private List<LookupDto> otRoundingMinsList;

	public List<LookupDto> getContractTypeList() {
		return contractTypeList;
	}

	public void setContractTypeList(List<LookupDto> contractTypeList) {
		this.contractTypeList = contractTypeList;
	}

	public List<LookupDto> getTimeRoundingDayMinsList() {
		return timeRoundingDayMinsList;
	}

	public void setTimeRoundingDayMinsList(
			List<LookupDto> timeRoundingDayMinsList) {
		this.timeRoundingDayMinsList = timeRoundingDayMinsList;
	}

	public List<LookupDto> getTimeRoundingPunchMinsList() {
		return timeRoundingPunchMinsList;
	}

	public void setTimeRoundingPunchMinsList(
			List<LookupDto> timeRoundingPunchMinsList) {
		this.timeRoundingPunchMinsList = timeRoundingPunchMinsList;
	}

	public List<LookupDto> getOtRoundingMinsList() {
		return otRoundingMinsList;
	}

	public void setOtRoundingMinsList(List<LookupDto> otRoundingMinsList) {
		this.otRoundingMinsList = otRoundingMinsList;
	}

	public ResponseList() {
	}

	public ResponseList(List<LookupDto> contractTypeList,
			List<LookupDto> timeRoundingDayMinsList,
			List<LookupDto> timeRoundingPunchMinsList,
			List<LookupDto> otRoundingMinsList) {
		this.contractTypeList = contractTypeList;
		this.timeRoundingDayMinsList = timeRoundingDayMinsList;
		this.timeRoundingPunchMinsList = timeRoundingPunchMinsList;
		this.otRoundingMinsList = otRoundingMinsList;
	}

}
