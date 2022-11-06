/**
 * 
 */
package com.capspay.upload.studioplus.vo;

import com.fasterxml.jackson.annotation.JsonProperty;

/**
 * @author vyella
 *
 */
public class RemoveMemberToOrgResponse {
	
	@JsonProperty("API_removeUser")
	private APIRemoveUser apiRemoveUser;
	
	@JsonProperty("errors")
	private Error errors[];
	

	public APIRemoveUser getApiRemoveUser() {
		return apiRemoveUser;
	}

	public void setApiRemoveUser(APIRemoveUser apiRemoveUser) {
		this.apiRemoveUser = apiRemoveUser;
	}

	public Error[] getErrors() {
		return errors;
	}

	public void setErrors(Error[] errors) {
		this.errors = errors;
	}
	
	
}

class APIRemoveUser{
	
	private String status;

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}
}
