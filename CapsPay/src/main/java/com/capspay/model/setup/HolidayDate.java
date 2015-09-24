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
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToOne;
import javax.persistence.Table;

import com.capspay.model.system.HolidayDefinition;

@NamedQueries({ 
	@NamedQuery(name = "HolidayDate.getHolidayDateList", 
							query = "SELECT s FROM HolidayDate s WHERE s.deleted = 0 AND year(s.holidayDate) =:year ") 
	})

@Entity
@Table(name = "su_holiday_date")
public class HolidayDate implements Serializable{

	private static final long serialVersionUID = 2132223311101434033L;
	
	public static final String GET_HOLIDAY_DATE_LIST = "HolidayDate.getHolidayDateList";
	 
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idHoliday_date")
	private Long holidayDateId;
	
	@Column(name = "holiday_date")
	private Date holidayDate;
	
	@Column(name = "idHoliday_def")
	private Long holidayDefinitionId;
	
	@Column(name = "Deleted")
	private int deleted = 0;
	
	@Column(name = "update_count")
	private int updateCount = 0 ;
	
	@Column(name = "update_user")
	private Long updateUser;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();
	
	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "idholiday_def", updatable = false, insertable = false)
	HolidayDefinition holidayDefinitions;
	
	public Long getHolidayDateId() {
		return holidayDateId;
	}
	public void setHolidayDateId(Long holidayDateId) {
		if(holidayDateId == null){
			this.holidayDateId = 0L;
		}else{
			this.holidayDateId = holidayDateId;
		}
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
	public HolidayDefinition getHolidayDefinitions() {
		return holidayDefinitions;
	}
	public void setHolidayDefinitions(HolidayDefinition holidayDefinitions) {
		this.holidayDefinitions = holidayDefinitions;
	}
}
