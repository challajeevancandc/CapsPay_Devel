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

	public APIAddCapsUser getApiAddCapsUser() {
		return apiAddCapsUser;
	}

	public void setApiAddCapsUser(APIAddCapsUser apiAddCapsUser) {
		this.apiAddCapsUser = apiAddCapsUser;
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
