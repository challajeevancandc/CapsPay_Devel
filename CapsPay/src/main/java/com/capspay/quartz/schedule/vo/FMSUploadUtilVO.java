package com.capspay.quartz.schedule.vo;

import java.net.URI;
import java.util.Map;

import org.apache.http.HttpEntity;

public class FMSUploadUtilVO {
	
	private URI URL;
	
	private HttpEntity body;
	
	private Map<String, String> headers;

	public URI getURL() {
		return URL;
	}

	public void setURL(URI uRL) {
		URL = uRL;
	}

	public HttpEntity getBody() {
		return body;
	}

	public void setBody(HttpEntity body) {
		this.body = body;
	}

	public Map<String, String> getHeaders() {
		return headers;
	}

	public void setHeaders(Map<String, String> headers) {
		this.headers = headers;
	}

}
