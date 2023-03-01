package com.capspay.utils;
import java.io.Serializable;
import java.util.ArrayList;
import java.util.Map;
import com.capspay.quartz.schedule.vo.Error;

public class ResponseData implements Serializable{

	private static final long serialVersionUID = 1L;
	private Object[] result;
	private String targetUrl;
	private Boolean success;
	private Error error;
	private Boolean unAuthorizedRequest;
	private Boolean abp;

	public Object[] getResult() {
		return result;
	}
	public void setResult(Object[] result) {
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
	public Error getError() {
		return error;
	}
	public void setError(Error error) {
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
