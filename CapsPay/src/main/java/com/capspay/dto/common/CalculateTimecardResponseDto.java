package com.capspay.dto.common;

public class CalculateTimecardResponseDto {
	private String message;
	private Integer isSuccess;
	public String getMessage() {
		return message;
	}
	public void setMessage(String message) {
		this.message = message;
	}
	public Integer getIsSuccess() {
		return isSuccess;
	}
	public void setIsSuccess(Integer isSuccess) {
		this.isSuccess = isSuccess;
	}	
}
