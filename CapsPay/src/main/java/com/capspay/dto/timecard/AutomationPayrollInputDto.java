package com.capspay.dto.timecard;

import java.util.List;

import com.fasterxml.jackson.databind.PropertyNamingStrategy;
import com.fasterxml.jackson.databind.annotation.JsonNaming;


public class AutomationPayrollInputDto {
	
	private List<AutomationInputDto> capspayTimecards;
	private String capspayTrackingId;
	private List<String> fileKeys;
	
	public AutomationPayrollInputDto() {}

	public List<AutomationInputDto> getCapspayTimecards() {
		return capspayTimecards;
	}

	public void setCapspayTimecards(List<AutomationInputDto> capspayTimecards) {
		this.capspayTimecards = capspayTimecards;
	}

	public String getCapspayTrackingId() {
		return capspayTrackingId;
	}

	public void setCapspayTrackingId(String capspayTrackingId) {
		this.capspayTrackingId = capspayTrackingId;
	}

	public List<String> getFileKeys() {
		return fileKeys;
	}

	public void setFileKeys(List<String> fileKeys) {
		this.fileKeys = fileKeys;
	}
}
