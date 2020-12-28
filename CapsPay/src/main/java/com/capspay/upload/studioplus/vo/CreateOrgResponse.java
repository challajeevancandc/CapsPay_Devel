package com.capspay.upload.studioplus.vo;

import com.fasterxml.jackson.annotation.JsonProperty;

public class CreateOrgResponse {

	@JsonProperty("API_createCapsOrgStructure")
	private APICreateCapsOrgStructure aPICreateCapsOrgStructure;

	@JsonProperty("API_createCapsOrgStructure")
	public APICreateCapsOrgStructure getAPICreateCapsOrgStructure() {
		return aPICreateCapsOrgStructure;
	}

	public void setAPICreateCapsOrgStructure(APICreateCapsOrgStructure aPICreateCapsOrgStructure) {
		this.aPICreateCapsOrgStructure = aPICreateCapsOrgStructure;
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