package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class LookupDto implements Serializable {
	private static final long serialVersionUID = 3222689464348508796L;

	private Long id;
	// private Long lookupId;
	private String lookupName;
	private String value;
	private Double valueNumber;
	private String description;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Long updateUser;
	private Boolean success = true;

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

	public Long getId() {
		return id;
	}

	public void setId(final Long id) {
		this.id = id;
	}

	/*
	 * public Long getLookupId() { return lookupId; } public void
	 * setLookupId(final Long lookupId) { this.lookupId = lookupId; }
	 */

	public String getLookupName() {
		return lookupName;
	}

	public void setLookupName(final String lookupName) {
		this.lookupName = lookupName;
	}

	public String getValue() {
		return value;
	}

	public void setValue(final String value) {
		this.value = value;
	}

	public Double getValueNumber() {
		return valueNumber;
	}

	public void setValueNumber(final Double valueNumber) {
		this.valueNumber = valueNumber;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(final String description) {
		this.description = description;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(final Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(final Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(final Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
}
