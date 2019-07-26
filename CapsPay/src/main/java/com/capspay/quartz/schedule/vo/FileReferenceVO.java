package com.capspay.quartz.schedule.vo;

public class FileReferenceVO {
	 private String result;
	 private String targetUrl = null;
	 private boolean success;
	 private String error = null;
	 private boolean unAuthorizedRequest;
	 private boolean __abp;


	 // Getter Methods 

	 public String getResult() {
	  return result;
	 }

	 public String getTargetUrl() {
	  return targetUrl;
	 }

	 public boolean getSuccess() {
	  return success;
	 }

	 public String getError() {
	  return error;
	 }

	 public boolean getUnAuthorizedRequest() {
	  return unAuthorizedRequest;
	 }

	 public boolean get__abp() {
	  return __abp;
	 }

	 // Setter Methods 

	 public void setResult(String result) {
	  this.result = result;
	 }

	 public void setTargetUrl(String targetUrl) {
	  this.targetUrl = targetUrl;
	 }

	 public void setSuccess(boolean success) {
	  this.success = success;
	 }

	 public void setError(String error) {
	  this.error = error;
	 }

	 public void setUnAuthorizedRequest(boolean unAuthorizedRequest) {
	  this.unAuthorizedRequest = unAuthorizedRequest;
	 }

	 public void set__abp(boolean __abp) {
	  this.__abp = __abp;
	 }
	}