package com.capspay.dto.common;

public class TimecardResponseDto {
	private Integer isSuccess;
	private String message;
	private Long payrollInputId;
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
	public Long getPayrollInputId() {
		return payrollInputId;
	}
	public void setPayrollInputId(Long payrollInputId) {
		this.payrollInputId = payrollInputId;
	}
	
}
