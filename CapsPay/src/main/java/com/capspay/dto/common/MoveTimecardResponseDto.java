package com.capspay.dto.common;

public class MoveTimecardResponseDto {
	private Integer isSuccess;
	private String message;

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
}
