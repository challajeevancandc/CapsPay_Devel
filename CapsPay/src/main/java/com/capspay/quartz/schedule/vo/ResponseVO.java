package com.capspay.quartz.schedule.vo;

import java.io.Serializable;

public class ResponseVO implements Serializable {
	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;
	private Object result;
	private String targetUrl;
	private Boolean success;
	private String error;
	private Boolean unAuthorizedRequest;
	private Boolean abp;
	
	
	
	public Object getResult() {
		return result;
	}
	public void setResult(Object result) {
		this.result = result;
	}
	public String getTargetUrl() {
		return targetUrl;
	}
	public void setTargetUrl(String targetUrl) {
		this.targetUrl = targetUrl;
	}
	public Boolean getSuccess() {
		return success;
	}
	public void setSuccess(Boolean success) {
		this.success = success;
	}
	public String getError() {
		return error;
	}
	public void setError(String error) {
		this.error = error;
	}
	public Boolean getUnAuthorizedRequest() {
		return unAuthorizedRequest;
	}
	public void setUnAuthorizedRequest(Boolean unAuthorizedRequest) {
		this.unAuthorizedRequest = unAuthorizedRequest;
	}
	public Boolean getAbp() {
		return abp;
	}
	public void setAbp(Boolean abp) {
		this.abp = abp;
	}
}



