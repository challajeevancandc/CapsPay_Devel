package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class FringeRuleDto implements Serializable {

	private static final long serialVersionUID = 2778620558566327416L;

	private Integer fringeRuleId;
	private String fringeCode;
	private String fringeDescription;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private Boolean success = false;
	private Integer originalFringeRuleId;
	private int isDuplicate = 0;

	public Integer getFringeRuleId() {
		return fringeRuleId;
	}

	public void setFringeRuleId(Integer fringeRuleId) {
		this.fringeRuleId = fringeRuleId;
	}

	public String getFringeCode() {
		return fringeCode;
	}

	public void setFringeCode(String fringeCode) {
		this.fringeCode = fringeCode;
	}

	public String getFringeDescription() {
		return fringeDescription;
	}

	public void setFringeDescription(String fringeDescription) {
		this.fringeDescription = fringeDescription;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

	public Integer getOriginalFringeRuleId() {
		return originalFringeRuleId;
	}

	public void setOriginalFringeRuleId(Integer originalFringeRuleId) {
		this.originalFringeRuleId = originalFringeRuleId;
	}

	public int getIsDuplicate() {
		return isDuplicate;
	}

	public void setIsDuplicate(int isDuplicate) {
		this.isDuplicate = isDuplicate;
	}

}
