package com.capspay.dto.batch;

import java.io.Serializable;

import com.fasterxml.jackson.annotation.JsonProperty;

	public class UpdateBatchDto implements Serializable {

	private static final long serialVersionUID = 44461737389102606L;


	@JsonProperty("userId")
	String userId;
	@JsonProperty("batchId")
	Long batchId;
	@JsonProperty("batchStatus")
	String batchStatus;
	@JsonProperty("source")
	String source;
	@JsonProperty("packageTrackingId")
	String packageTrackingId;
	
	public String getUserId() {
		return userId;
	}
	public void setUserId(String userId) {
		this.userId = userId;
	}
	public Long getBatchId() {
		return batchId;
	}
	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}
	public String getBatchStatus() {
		return batchStatus;
	}
	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}
	public String getSource() {
		return source;
	}
	public void setSource(String source) {
		this.source = source;
	}

	public String getPackageTrackingId() {
		return packageTrackingId;
	}
	public void setPackageTrackingId(String packageTrackingId) {
		this.packageTrackingId = packageTrackingId;
	}
}
