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
	
	@JsonProperty("API_addUser")
	private APIAddUser apiAddUser;

	public APIAddUser getApiAddUser() {
		return apiAddUser;
	}

	public void setApiAddUser(APIAddUser apiAddUser) {
		this.apiAddUser = apiAddUser;
	}
	
	

}

class APIAddUser{
	
	private String status;

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}
}
