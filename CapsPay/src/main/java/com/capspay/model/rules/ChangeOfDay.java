package com.capspay.model.rules;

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
 * model for rules - Change Of Day
 * 
 * @author svangara
 * 
 */
@NamedQueries({
  	@NamedQuery(name="ChangeOfDay.getChangeOfDayComboListByRules" , 
  	                      query="SELECT c FROM ChangeOfDay c WHERE c.deleted = 0 ORDER BY c.ruleName, c.description "),
  	@NamedQuery(name="ChangeOfDay.getChangeOfDayList" , 
	                      query="SELECT c FROM ChangeOfDay c WHERE c.deleted = 0 ORDER BY c.ruleName, c.description ")
})


@Entity
@Table(name = "hg_change_of_day_rule")
public class ChangeOfDay implements Serializable {

	private static final long serialVersionUID = 5718465548263712175L;

	public static final String GET_CHANGE_OF_DAY_COMBO_LIST_BY_RULES = "ChangeOfDay.getChangeOfDayComboListByRules";
	public static final String GET_CHANGE_OF_DAY_LIST = "ChangeOfDay.getChangeOfDayList";
	
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idhg_change_of_day_rule")
	private Long changeOfDayId;

	@Column(name = "rule_name")
	private String ruleName;

	@Column(name = "description")
	private String description = "";

	@Column(name = "is_active")
	private Integer isActive;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getChangeOfDayId() {
		return changeOfDayId;
	}

	public void setChangeOfDayId(Long changeOfDayId) {
		if(changeOfDayId == null){
			this.changeOfDayId = 0L;
		}else{
			this.changeOfDayId = changeOfDayId;
		}
	}

	public String getRuleName() {
		return ruleName;
	}

	public void setRuleName(String ruleName) {
		this.ruleName = ruleName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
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
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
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
