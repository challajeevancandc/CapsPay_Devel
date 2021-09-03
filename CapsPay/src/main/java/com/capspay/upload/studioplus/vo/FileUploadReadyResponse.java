package com.capspay.upload.studioplus.vo;

import com.fasterxml.jackson.annotation.JsonProperty;

public class FileUploadReadyResponse {

	@JsonProperty("data")
	private FileUploadReadyDto data;
	@JsonProperty("errors")
	private Error errors[];
	
	
	public FileUploadReadyDto getData() {
		return data;
	}
	public void setData(FileUploadReadyDto data) {
		this.data = data;
	}
	public Error[] getErrors() {
		return errors;
	}
	public void setErrors(Error[] errors) {
		this.errors = errors;
	}
	
}

