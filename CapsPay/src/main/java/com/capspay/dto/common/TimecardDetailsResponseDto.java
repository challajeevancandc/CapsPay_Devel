package com.capspay.dto.common;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

public class TimecardDetailsResponseDto {
	private Integer isSuccess;
	private String timecardDetails;
	public Integer getIsSuccess() {
		return isSuccess;
	}
	public void setIsSuccess(Integer isSuccess) {
		this.isSuccess = isSuccess;
	}
	public String getTimecardDetails() {
		return timecardDetails;
	}
	public void setTimecardDetails(String timecardDetails) {
		this.timecardDetails = timecardDetails;
	}
}
