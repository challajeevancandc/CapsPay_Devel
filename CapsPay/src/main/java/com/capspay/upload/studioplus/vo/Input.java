package com.capspay.upload.studioplus.vo;

import java.util.List;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.fasterxml.jackson.annotation.JsonInclude.Include;
import com.fasterxml.jackson.annotation.JsonProperty;

@JsonInclude(Include.NON_NULL)
public class Input {
	@JsonProperty("APICode")
	private String APICode;
	private String firstName;
	private String lastName;
	private String email;
	private String permissionPreset;
	private String projectMlId;
	private String clientId;
	private String productionCompanyName;
	private String productionCompanyMlId;
	private String projectName;
	private List<Location> location;
	


	// Getter Methods
	@JsonProperty("APICode")
	public String getAPICode() {
		return APICode;
	}

	public String getFirstName() {
		return firstName;
	}

	public String getLastName() {
		return lastName;
	}

	public String getEmail() {
		return email;
	}

	public String getPermissionPreset() {
		return permissionPreset;
	}

	public String getProjectMlId() {
		return projectMlId;
	}

	// Setter Methods 
	public void setAPICode(String APICode) {
		this.APICode = APICode;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public void setPermissionPreset(String permissionPreset) {
		this.permissionPreset = permissionPreset;
	}

	public void setProjectMlId(String projectMlId) {
		this.projectMlId = projectMlId;
	}

	public String getClientId() {
		return clientId;
	}

	public void setClientId(String clientId) {
		this.clientId = clientId;
	}

	public String getProductionCompanyName() {
		return productionCompanyName;
	}

	public void setProductionCompanyName(String productionCompanyName) {
		this.productionCompanyName = productionCompanyName;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public List<Location> getLocation() {
		return location;
	}

	public void setLocation(List<Location> location) {
		this.location = location;
	}

	public String getProductionCompanyMlId() {
		return productionCompanyMlId;
	}

	public void setProductionCompanyMlId(String productionCompanyMlId) {
		this.productionCompanyMlId = productionCompanyMlId;
	}
}
