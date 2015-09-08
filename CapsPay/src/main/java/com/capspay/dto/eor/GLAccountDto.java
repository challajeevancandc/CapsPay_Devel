package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class GLAccountDto implements Serializable {

	private static final long serialVersionUID = 4178503375072272763L;

	private Long glAccountId;
	private Long eorId;
	private String glAccount;
	private String description;
	private Long overheadTypeId;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;
	private String glAccountName;
	private Boolean success = false;

	public Long getGlAccountId() {
		return glAccountId;
	}

	public void setGlAccountId(Long glAccountId) {
		this.glAccountId = glAccountId;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}

	public String getGlAccount() {
		return glAccount;
	}

	public void setGlAccount(String glAccount) {
		this.glAccount = glAccount;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Long getOverheadTypeId() {
		return overheadTypeId;
	}

	public void setOverheadTypeId(Long overheadTypeId) {
		this.overheadTypeId = overheadTypeId;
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

	public String getGlAccountName() {
		return glAccountName;
	}

	public void setGlAccountName(String glAccountName) {
		this.glAccountName = glAccountName;
	}

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
