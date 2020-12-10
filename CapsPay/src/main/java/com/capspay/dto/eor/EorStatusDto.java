package com.capspay.dto.eor;

import java.io.Serializable;
import java.util.Date;

public class EorStatusDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer eorStatusId;
	private Integer eorId;
	private String eorYear;
	private String status;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private String w2PeriodLastWorkDate;

	public Integer getEorStatusId() {
		return eorStatusId;
	}

	public void setEorStatusId(Integer eorStatusId) {
		this.eorStatusId = eorStatusId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public String getW2PeriodLastWorkDate() {
		return w2PeriodLastWorkDate;
	}

	public void setW2PeriodLastWorkDate(String w2PeriodLastWorkDate) {
		this.w2PeriodLastWorkDate = w2PeriodLastWorkDate;
	}
}