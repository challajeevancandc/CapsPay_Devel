package com.capspay.quartz.schedule;


import com.fasterxml.jackson.annotation.JsonInclude;
import com.fasterxml.jackson.annotation.JsonProperty;

@JsonInclude(JsonInclude.Include.NON_NULL)
public class GetOrganizationDetailsVO {

	@JsonProperty("parentId")
	private Integer parentId;
	@JsonProperty("code")
	private String code;
	@JsonProperty("displayName")
	private String displayName;
	@JsonProperty("memberCount")
	private Integer memberCount;
	@JsonProperty("roleCount")
	private Integer roleCount;
	@JsonProperty("externalId")
	private String externalId;
	@JsonProperty("isDefault")
	private Boolean isDefault;
	@JsonProperty("lastModificationTime")
	private String lastModificationTime;
	@JsonProperty("lastModifierUserId")
	private Integer lastModifierUserId;
	@JsonProperty("creationTime")
	private String creationTime;
	@JsonProperty("creatorUserId")
	private Integer creatorUserId;
	@JsonProperty("id")
	private Integer id;
	public Integer getParentId() {
		return parentId;
	}
	public void setParentId(Integer parentId) {
		this.parentId = parentId;
	}
	public String getCode() {
		return code;
	}
	public void setCode(String code) {
		this.code = code;
	}
	public String getDisplayName() {
		return displayName;
	}
	public void setDisplayName(String displayName) {
		this.displayName = displayName;
	}
	public Integer getMemberCount() {
		return memberCount;
	}
	public void setMemberCount(Integer memberCount) {
		this.memberCount = memberCount;
	}
	public Integer getRoleCount() {
		return roleCount;
	}
	public void setRoleCount(Integer roleCount) {
		this.roleCount = roleCount;
	}
	public String getExternalId() {
		return externalId;
	}
	public void setExternalId(String externalId) {
		this.externalId = externalId;
	}
	public Boolean getIsDefault() {
		return isDefault;
	}
	public void setIsDefault(Boolean isDefault) {
		this.isDefault = isDefault;
	}
	public String getLastModificationTime() {
		return lastModificationTime;
	}
	public void setLastModificationTime(String lastModificationTime) {
		this.lastModificationTime = lastModificationTime;
	}
	public Integer getLastModifierUserId() {
		return lastModifierUserId;
	}
	public void setLastModifierUserId(Integer lastModifierUserId) {
		this.lastModifierUserId = lastModifierUserId;
	}
	public String getCreationTime() {
		return creationTime;
	}
	public void setCreationTime(String creationTime) {
		this.creationTime = creationTime;
	}
	public Integer getCreatorUserId() {
		return creatorUserId;
	}
	public void setCreatorUserId(Integer creatorUserId) {
		this.creatorUserId = creatorUserId;
	}
	public Integer getId() {
		return id;
	}
	public void setId(Integer id) {
		this.id = id;
	}
}