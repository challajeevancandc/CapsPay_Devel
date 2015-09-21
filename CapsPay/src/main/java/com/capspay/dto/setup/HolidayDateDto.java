package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

public class HolidayDateDto implements Serializable {
	
	private static final long serialVersionUID = 4127547981449063408L;
	
//	private Date yearKey; 
	private int holidayDateId;
	private Date holidayDate;
	private Long holidayDefinitionId;
//	private int holidayOrder;
	private String  holidayName;
	private int deleted = 0;
	private int updateCount = 0;
	private Long updateUser;
	private Date updateDatetime;
	
	private List<HolidayDateDefinitionDto> holidayDefinitionList;
	
	/*public Date getYearKey() {
		return yearKey;
	}
	public void setYearKey(Date yearKey) {
		this.yearKey = yearKey;
	}*/
	public int getHolidayDateId() {
		return holidayDateId;
	}
	public void setHolidayDateId(int holidayDateId) {
		this.holidayDateId = holidayDateId;
	}
	public Date getHolidayDate() {
		return holidayDate;
	}
	public void setHolidayDate(Date holidayDate) {
		this.holidayDate = holidayDate;
	}
	public Long getHolidayDefinitionId() {
		return holidayDefinitionId;
	}
	public void setHolidayDefinitionId(Long holidayDefinitionId) {
		this.holidayDefinitionId = holidayDefinitionId;
	}
	/*public int getHolidayOrder() {
		return holidayOrder;
	}
	public void setHolidayOrder(int holidayOrder) {
		this.holidayOrder = holidayOrder;
	}*/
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
	public List<HolidayDateDefinitionDto> getHolidayDefinitionList() {
		return holidayDefinitionList;
	}
	public void setHolidayDefinitionList(
			List<HolidayDateDefinitionDto> holidayDefinitionList) {
		this.holidayDefinitionList = holidayDefinitionList;
	}

}
