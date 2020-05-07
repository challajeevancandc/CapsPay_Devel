
package com.capspay.quartz.schedule.vo;

public class CreateOrgResponse {

    private Integer parentId;
    private String code;
    private String displayName;
    private Integer memberCount;
    private String lastModificationTime;
    private Integer lastModifierUserId;
    private String creationTime;
    private Integer creatorUserId;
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
