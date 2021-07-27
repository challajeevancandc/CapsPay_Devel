package com.capspay.upload.studioplus.vo;

import com.fasterxml.jackson.annotation.JsonProperty;

public class CreateOrgResponse {

	@JsonProperty("data")
	private APICreateCapsOrgStructure data;
	@JsonProperty("errors")
	private Error errors[];

	@JsonProperty("data")
	
	public APICreateCapsOrgStructure getData() { return data; } 
	public void setData(APICreateCapsOrgStructure data) { this.data = data; }
	 
	
	@JsonProperty("errors")
	public Error[] getErrors() {
		return errors;
	}
	public void setErrors(Error[] errors) {
		this.errors = errors;
	}
	
	
}

class APICreateCapsOrgStructure {

	private String studioProjectId;

	public String getStudioProjectId() {
		return studioProjectId;
	}

	public void setStudioProjectId(String studioProjectId) {
		this.studioProjectId = studioProjectId;
	}

}
