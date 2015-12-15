package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class DiskFormatDto implements Serializable {

	private static final long serialVersionUID = -6302171295992956960L;

	private Integer diskFormatId;
	private String diskFormat;
	private String amCustomerNumber;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;

	public Integer getDiskFormatId() {
		return diskFormatId;
	}

	public void setDiskFormatId(Integer diskFormatId) {
		this.diskFormatId = diskFormatId;
	}

	public String getDiskFormat() {
		return diskFormat;
	}

	public void setDiskFormat(String diskFormat) {
		this.diskFormat = diskFormat;
	}

	public String getAmCustomerNumber() {
		return amCustomerNumber;
	}

	public void setAmCustomerNumber(String amCustomerNumber) {
		this.amCustomerNumber = amCustomerNumber;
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
}
