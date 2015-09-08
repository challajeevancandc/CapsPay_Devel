package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class HolidayDefinitionDto implements Serializable {
	private static final long serialVersionUID = 4958108431279550246L;

	private Long holidayDefinitionId;
	private String holidayCode;
	private String holidayName;
	private String holidayOrder;
	private String holidayGroup;
	private Integer deleted;
	private Integer updateCount = 0;
	private Date updateDatetime = new Date();
	private Long updateUser;
	private Boolean success = true;

	public Long getHolidayDefinitionId() {
		return holidayDefinitionId;
	}

	public void setHolidayDefinitionId(Long holidayDefinitionId) {
		this.holidayDefinitionId = holidayDefinitionId;
	}

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}


	public String getHolidayCode() {
		return holidayCode;
	}

	public void setHolidayCode(String holidayCode) {
		this.holidayCode = holidayCode;
	}

	public String getHolidayName() {
		return holidayName;
	}

	public void setHolidayName(String holidayName) {
		this.holidayName = holidayName;
	}

	public String getHolidayOrder() {
		return holidayOrder;
	}

	public void setHolidayOrder(String holidayOrder) {
		this.holidayOrder = holidayOrder;
	}

	public String getHolidayGroup() {
		return holidayGroup;
	}

	public void setHolidayGroup(String holidayGroup) {
		this.holidayGroup = holidayGroup;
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

}
