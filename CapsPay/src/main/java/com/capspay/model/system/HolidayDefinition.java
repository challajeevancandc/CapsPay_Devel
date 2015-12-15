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
  	@NamedQuery(name="HolidayDefinition.getHolidayDefinitionComboList" , 
  	                      query="SELECT h FROM HolidayDefinition h WHERE h.deleted = 0 ORDER BY h.holidayOrder")	                      
})

@Entity
@Table(name = "Su_Holiday_Def")
public class HolidayDefinition implements Serializable {
	private static final long serialVersionUID = -4562945954549137454L;

	public static final String GET_HOLIDAY_DEFINITION_COMBO_LIST = "HolidayDefinition.getHolidayDefinitionComboList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Holiday_Def_Id")
	private Integer holidayDefinitionId;

	@Column(name = "Holiday_Code")
	private String holidayCode;

	@Column(name = "Holiday_Name")
	private String holidayName;

	@Column(name = "Holiday_Order")
	private String holidayOrder;

	@Column(name = "Holiday_Group")
	private String holidayGroup;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getHolidayDefinitionId() {
		return holidayDefinitionId;
	}

	public void setHolidayDefinitionId(Integer holidayDefinitionId) {
		this.holidayDefinitionId = holidayDefinitionId;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

}
