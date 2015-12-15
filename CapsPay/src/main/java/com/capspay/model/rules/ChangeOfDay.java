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
@Table(name = "Hg_Change_Of_Day_Rule")
public class ChangeOfDay implements Serializable {

	private static final long serialVersionUID = 5718465548263712175L;

	public static final String GET_CHANGE_OF_DAY_COMBO_LIST_BY_RULES = "ChangeOfDay.getChangeOfDayComboListByRules";
	public static final String GET_CHANGE_OF_DAY_LIST = "ChangeOfDay.getChangeOfDayList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Hg_Change_Of_Day_Rule_Id")
	private Integer changeOfDayRuleId;

	@Column(name = "Rule_Name")
	private String ruleName;

	@Column(name = "Description")
	private String description = "";

	@Column(name = "Is_Active")
	private Integer isActive;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public String getRuleName() {
		return ruleName;
	}

	public Integer getChangeOfDayRuleId() {
		return changeOfDayRuleId;
	}

	public void setChangeOfDayRuleId(Integer changeOfDayRuleId) {
		this.changeOfDayRuleId = changeOfDayRuleId;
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
