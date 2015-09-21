package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class HolidayDateDefinitionDto implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = 2193503270823714067L;
	
	private Long holidayDefinitionId;
	private Long holidayDateId;
	private String  holidayName;
	private String  holidayOrder;
	private int deleted;
	private int updateCount;
	private Long updateUser;
	private Date updateDatetime;
	
	public Long getHolidayDefinitionId() {
		return holidayDefinitionId;
	}
	public void setHolidayDefinitionId(Long holidayDefinitionId) {
		this.holidayDefinitionId = holidayDefinitionId;
	}
	public Long getHolidayDateId() {
		return holidayDateId;
	}
	public void setHolidayDateId(Long holidayDateId) {
		this.holidayDateId = holidayDateId;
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
	public int getDeleted() {
		return deleted;
	}
	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}
	public int getUpdateCount() {
		return updateCount;
	}
	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}
	public Long getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	public Date getUpdateDatetime() {
		return updateDatetime;
	}
	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}


}
