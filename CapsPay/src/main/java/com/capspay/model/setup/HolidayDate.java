package com.capspay.model.setup;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.OneToOne;
import javax.persistence.Table;

import com.capspay.model.system.HolidayDefinition;

@Entity
@Table(name = "Su_Holiday_Date")
public class HolidayDate implements Serializable {

	private static final long serialVersionUID = 2132223311101434033L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Holiday_Date_Id")
	private Integer holidayDateId;

	@Column(name = "Holiday_Date")
	private String holidayDate;

	@Column(name = "Holiday_Def_Id")
	private Integer holidayDefinitionId;

	@Column(name = "Is_Deleted")
	private int deleted;

	@Column(name = "Update_Count")
	private int updateCount;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "Holiday_Def_Id", updatable = false, insertable = false)
	HolidayDefinition holidayDefinitions;

	public Integer getHolidayDateId() {
		return holidayDateId;
	}

	public void setHolidayDateId(Integer holidayDateId) {
		this.holidayDateId = holidayDateId;
	}

	public String getHolidayDate() {
		return holidayDate;
	}

	public void setHolidayDate(String holidayDate) {
		this.holidayDate = holidayDate;
	}

	public Integer getHolidayDefinitionId() {
		return holidayDefinitionId;
	}

	public void setHolidayDefinitionId(Integer holidayDefinitionId) {
		this.holidayDefinitionId = holidayDefinitionId;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public HolidayDefinition getHolidayDefinitions() {
		return holidayDefinitions;
	}

	public void setHolidayDefinitions(HolidayDefinition holidayDefinitions) {
		this.holidayDefinitions = holidayDefinitions;
	}
}
