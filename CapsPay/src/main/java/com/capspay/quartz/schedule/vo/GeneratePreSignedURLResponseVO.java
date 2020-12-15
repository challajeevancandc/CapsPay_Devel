package com.capspay.quartz.schedule.vo;

import java.util.Map;

public class GeneratePreSignedURLResponseVO {
	
	private String presignedUrl;
	
	private String fileKey;
	
	private Map<String, String> headers;

	public String getPresignedUrl() {
		return presignedUrl;
	}

	public void setPresignedUrl(String presignedUrl) {
		this.presignedUrl = presignedUrl;
	}

	public String getFileKey() {
		return fileKey;
	}

	public void setFileKey(String fileKey) {
		this.fileKey = fileKey;
	}

	public Map<String, String> getHeaders() {
		return headers;
	}

	public void setHeaders(Map<String, String> headers) {
		this.headers = headers;
	}
	
}
