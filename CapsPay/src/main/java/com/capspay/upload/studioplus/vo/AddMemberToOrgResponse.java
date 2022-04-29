/**
 * 
 */
package com.capspay.upload.studioplus.vo;

import com.fasterxml.jackson.annotation.JsonProperty;

/**
 * @author vyella
 *
 */
public class AddMemberToOrgResponse {
	
	@JsonProperty("API_addCapsUser")
	private APIAddCapsUser apiAddCapsUser;
	
	@JsonProperty("errors")
	private Error errors[];

	public APIAddCapsUser getApiAddCapsUser() {
		return apiAddCapsUser;
	}

	public void setApiAddCapsUser(APIAddCapsUser apiAddCapsUser) {
		this.apiAddCapsUser = apiAddCapsUser;
	}
	
	@JsonProperty("errors")
	public Error[] getErrors() {
		return errors;
	}

	public void setErrors(Error[] errors) {
		this.errors = errors;
	}
	
	

}

class APIAddCapsUser{
	
	private String status;

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}
}
