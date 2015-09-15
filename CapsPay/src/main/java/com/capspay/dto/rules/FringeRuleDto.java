package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class FringeRuleDto implements Serializable {

	private static final long serialVersionUID = 2778620558566327416L;

	private Long fringeRuleId;
	private String fringeCode;
	private String fringeDescription;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;
	private Boolean success = false;

	public Long getFringeRuleId() {
		return fringeRuleId;
	}

	public void setFringeRuleId(Long fringeRuleId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
