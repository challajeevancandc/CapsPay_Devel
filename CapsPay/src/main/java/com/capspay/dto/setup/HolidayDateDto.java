package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class HolidayDateDto implements Serializable {
	
	private static final long serialVersionUID = 4127547981449063408L;
	
//	private Date yearKey; 
	private Long holidayDateId;
	private String holidayDate;
	private Long holidayDefinitionId;
	private String holidayOrder;
	private String  holidayName;
	private int deleted = 0;
	private int updateCount = 0;
	private Long updateUser;
	private Date updateDatetime = new Date();
	private String userId;

	public Long getHolidayDateId() {
		return holidayDateId;
	}
	public void setHolidayDateId(Long holidayDateId) {
		this.holidayDateId = holidayDateId;
	}
	
	public String getHolidayDate() {
		return holidayDate;
	}
	public void setHolidayDate(String holidayDate) {
		this.holidayDate = holidayDate;
	}
	public Long getHolidayDefinitionId() {
		return holidayDefinitionId;
	}
	public void setHolidayDefinitionId(Long holidayDefinitionId) {                                 
		this.holidayDefinitionId = holidayDefinitionId;
	}
	
	public String getHolidayOrder() {
		return holidayOrder;
	}
	public void setHolidayOrder(String holidayOrder) {
		this.holidayOrder = holidayOrder;
	}
	public String getHolidayName() {
		return holidayName;
	}
	public void setHolidayName(String holidayName) {
		this.holidayName = holidayName;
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
	public String getUserId() {
		return userId;
	}
	public void setUserId(String userId) {
		this.userId = userId;
	}

}
