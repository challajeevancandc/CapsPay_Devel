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

	public APIRemoveUser getApiRemoveUser() {
		return apiRemoveUser;
	}

	public void setApiRemoveUser(APIRemoveUser apiRemoveUser) {
		this.apiRemoveUser = apiRemoveUser;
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
