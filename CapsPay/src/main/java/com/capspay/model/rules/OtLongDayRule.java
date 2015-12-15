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
 * model for rules - OtLongDayRule
 * 
 * @author bpatil
 * 
 */
@NamedQueries({
  	@NamedQuery(name="OtLongDayRule.getOtLongDayRuleComboListByRules" , 
  	                      query="SELECT ot FROM OtLongDayRule ot WHERE ot.deleted = 0 ORDER BY longDayName, description ")	                      
})

@Entity
@Table(name = "Hg_Rule_Long_Day")
public class OtLongDayRule implements Serializable {

	private static final long serialVersionUID = 4224142993718574179L;

	public static final String GET_OT_LONG_DAY_RULE_COMBO_LIST_BY_RULES = "OtLongDayRule.getOtLongDayRuleComboListByRules";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Rule_Long_Day_Id")
	private Integer otLongDayRuleId;

	@Column(name = "Long_Day_Name")
	private String longDayName;

	@Column(name = "Description")
	private String description;

	@Column(name = "Number_Of_Hours")
	private Double numberOfHours;

	@Column(name = "Penalty_Start_Hours")
	private Double penaltyStartHours;

	@Column(name = "Is_Elapsed_Hours")
	private Integer elapsedHours;

	@Column(name = "Is_Include_Travel")
	private Integer includeTravel;

	@Column(name = "Is_Replace_Hours_After_Penalty")
	private Integer replaceHoursAfterPenalty;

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

	public Integer getOtLongDayRuleId() {
		return otLongDayRuleId;
	}

	public void setOtLongDayRuleId(Integer otLongDayRuleId) {
		this.otLongDayRuleId = otLongDayRuleId;
	}

	public String getLongDayName() {
		return longDayName;
	}

	public void setLongDayName(String longDayName) {
		this.longDayName = longDayName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Double getNumberOfHours() {
		return numberOfHours;
	}

	public void setNumberOfHours(Double numberOfHours) {
		this.numberOfHours = numberOfHours;
	}

	public Double getPenaltyStartHours() {
		return penaltyStartHours;
	}

	public void setPenaltyStartHours(Double penaltyStartHours) {
		this.penaltyStartHours = penaltyStartHours;
	}

	public Integer getElapsedHours() {
		return elapsedHours;
	}

	public void setElapsedHours(Integer elapsedHours) {
		this.elapsedHours = elapsedHours;
	}

	public Integer getIncludeTravel() {
		return includeTravel;
	}

	public void setIncludeTravel(Integer includeTravel) {
		this.includeTravel = includeTravel;
	}

	public Integer getReplaceHoursAfterPenalty() {
		return replaceHoursAfterPenalty;
	}

	public void setReplaceHoursAfterPenalty(Integer replaceHoursAfterPenalty) {
		this.replaceHoursAfterPenalty = replaceHoursAfterPenalty;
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
