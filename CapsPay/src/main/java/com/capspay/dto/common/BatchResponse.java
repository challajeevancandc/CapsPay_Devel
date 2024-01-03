package com.capspay.dto.common;

public class BatchResponse {
	private Integer isSuccess;
	private String message;
	private Long BatchId;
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
	public Long getBatchId() {
		return BatchId;
	}
	public void setBatchId(Long batchId) {
		BatchId = batchId;
	}
}
