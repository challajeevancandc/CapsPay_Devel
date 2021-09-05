package com.capspay.upload.studioplus.vo;

import com.fasterxml.jackson.annotation.JsonProperty;

public class FileUploadFinishResponse {
	
	@JsonProperty("data")
	private FileUploadFinishResponseDto data;
	@JsonProperty("errors")
	private Error errors[];
	
	
	public FileUploadFinishResponseDto getData() {
		return data;
	}
	public void setData(FileUploadFinishResponseDto data) {
		this.data = data;
	}
	public Error[] getErrors() {
		return errors;
	}
	public void setErrors(Error[] errors) {
		this.errors = errors;
	}

}
