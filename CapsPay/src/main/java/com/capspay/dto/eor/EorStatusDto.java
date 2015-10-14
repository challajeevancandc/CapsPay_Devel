package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class EorStatusDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long eorStatusId;
	private Long eorId;
	private String eorYear;
	private String status;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;

	public Long getEorStatusId() {
		return eorStatusId;
	}

	public void setEorStatusId(Long eorStatusId) {
		this.eorStatusId = eorStatusId;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}

	public String getEorYear() {
		return eorYear;
	}

	public void setEorYear(String eorYear) {
		this.eorYear = eorYear;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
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

}
