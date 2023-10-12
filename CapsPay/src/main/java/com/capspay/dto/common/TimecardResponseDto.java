package com.capspay.dto.common;

public class TimecardResponseDto {
	private Integer isSuccess;
	private String message;
	private Long timecardHeaderId;
	public Integer getIsSuccess() {
		return isSuccess;
	}
	public void setIsSuccess(Integer isSuccess) {
		this.isSuccess = isSuccess;
	}
	public String getMessage() {
		return message;
	}
	public void setMessage(String message) {
		this.message = message;
	}
	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}
	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}	
}
