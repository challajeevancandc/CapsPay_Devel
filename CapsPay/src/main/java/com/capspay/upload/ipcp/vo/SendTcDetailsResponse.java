package com.capspay.upload.ipcp.vo;

public class SendTcDetailsResponse {
	
	private String result;
	private String targetUrl;
    private Boolean success;
    private String error;
    private Boolean unAuthorizedRequest;
    private Boolean __abp;
	
    
    public String getResult() {
		return result;
	}
	public void setResult(String result) {
		this.result = result;
	}
	public String getTargetUrl() {
		return targetUrl;
	}
	public void setTargetUrl(String targetUrl) {
		this.targetUrl = targetUrl;
	}
	public Boolean getIsSuccess() {
		return success;
	}
	public void setSuccess(Boolean isSuccess) {
		this.success = isSuccess;
	}
	public String getError() {
		return error;
	}
	public void setError(String error) {
		this.error = error;
	}
	public Boolean getIsUnAuthorizedRequest() {
		return unAuthorizedRequest;
	}
	public void setIsUnAuthorizedRequest(Boolean isUnAuthorizedRequest) {
		this.unAuthorizedRequest = isUnAuthorizedRequest;
	}
	public Boolean get__abp() {
		return __abp;
	}
	public void set__abp(Boolean __abp) {
		this.__abp = __abp;
	}
	
    
    
}
