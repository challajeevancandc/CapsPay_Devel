package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

/**
 * model for System Holiday Definition
 * 
 * @author svangara
 * 
 */

@NamedQueries({
	@NamedQuery(name="HolidayDefinition.getAllHolidayDetails" , 
	                      query="SELECT h FROM HolidayDefinition h WHERE h.deleted = 0"),
  	@NamedQuery(name="HolidayDefinition.getHolidayDefinitionComboList" , 
  	                      query="SELECT h FROM HolidayDefinition h WHERE h.deleted = 0 ORDER BY h.holidayOrder")	                      
})

@Entity
@Table(name = "su_holiday_def")
public class HolidayDefinition implements Serializable {
	private static final long serialVersionUID = -4562945954549137454L;
	
	public static final String GET_HOLIDAY_DEFINITION_LIST = "HolidayDefinition.getAllHolidayDetails";
	public static final String GET_HOLIDAY_DEFINITION_COMBO_LIST = "HolidayDefinition.getHolidayDefinitionComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idHoliday_def")
	private Long holidayDefinitionId;

	@Column(name = "holiday_code")
	private String holidayCode;

	@Column(name = "holiday_name")
	private String holidayName;

	@Column(name = "holiday_order")
	private String holidayOrder;

	@Column(name = "holiday_group")
	private String holidayGroup;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getHolidayDefinitionId() {
		return holidayDefinitionId;
	}

	public void setHolidayDefinitionId(Long holidayDefinitionId) {
		if (holidayDefinitionId == null) {
			this.holidayDefinitionId = 0L;
		} else {
			this.holidayDefinitionId = holidayDefinitionId;
		}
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
		if (deleted == null) {
			this.deleted = 0;
		} else {
			this.deleted = deleted;
		}
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		if (updateCount == null) {
			this.updateCount = 0;
		} else {
			this.updateCount = updateCount + 1;
		}
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		if (updateDatetime == null) {
			this.updateDatetime = new Date();
		} else {
			this.updateDatetime = updateDatetime;
		}
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
