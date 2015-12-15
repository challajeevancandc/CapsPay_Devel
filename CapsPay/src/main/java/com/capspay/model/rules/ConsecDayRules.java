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
 * 
 * @author svangara
 * 
 */
@NamedQueries({
  	@NamedQuery(name="ConsecDayRules.getConsecDayRulesComboListByRules" , 
  	                      query="SELECT cd FROM ConsecDayRules cd WHERE cd.deleted = 0 ORDER BY consecutiveDayRuleName ")
  	})

@Entity
@Table(name = "Hg_Consec_Day_Rule")
public class ConsecDayRules implements Serializable {

	private static final long serialVersionUID = 3642837262218458153L;

	public static final String GET_CONSEC_DAY_RULES_COMBO_LIST_BY_RULES = "ConsecDayRules.getConsecDayRulesComboListByRules";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Hg_Consec_Day_Rule_Id")
	private Integer consecutiveDayRuleId;

	@Column(name = "Rule_Name")
	private String consecutiveDayRuleName;

	@Column(name = "Description")
	private String description;

	@Column(name = "Is_Any_2_Idle_Days_Break_Wk")
	private Integer any2IdleDaysBreakWk;

	@Column(name = "Must_Work_Before")
	private Integer mustWorkBefore;

	@Column(name = "Is_Must_Work_After")
	private Integer mustWorkAfter;

	@Column(name = "Is_Idle_Before_After_Ok")
	private Integer idleBeforeAfterOK;

	@Column(name = "Is_Must_Be_Day_1_5")
	private Integer mustBeDay15;

	@Column(name = "Rounding_Mins")
	private Integer roundingMins;

	@Column(name = "Is_Work")
	private Integer isWork;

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

	public Integer getConsecutiveDayRuleId() {
		return consecutiveDayRuleId;
	}

	public void setConsecutiveDayRuleId(Integer consecutiveDayRuleId) {
		this.consecutiveDayRuleId = consecutiveDayRuleId;
	}

	public String getConsecutiveDayRuleName() {
		return consecutiveDayRuleName;
	}

	public void setConsecutiveDayRuleName(String consecutiveDayRuleName) {
		this.consecutiveDayRuleName = consecutiveDayRuleName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getAny2IdleDaysBreakWk() {
		return any2IdleDaysBreakWk;
	}

	public void setAny2IdleDaysBreakWk(Integer any2IdleDaysBreakWk) {
		this.any2IdleDaysBreakWk = any2IdleDaysBreakWk;
	}

	public Integer getMustWorkBefore() {
		return mustWorkBefore;
	}

	public void setMustWorkBefore(Integer mustWorkBefore) {
		this.mustWorkBefore = mustWorkBefore;
	}

	public Integer getMustWorkAfter() {
		return mustWorkAfter;
	}

	public void setMustWorkAfter(Integer mustWorkAfter) {
		this.mustWorkAfter = mustWorkAfter;
	}

	public Integer getIdleBeforeAfterOK() {
		return idleBeforeAfterOK;
	}

	public void setIdleBeforeAfterOK(Integer idleBeforeAfterOK) {
		this.idleBeforeAfterOK = idleBeforeAfterOK;
	}

	public Integer getMustBeDay15() {
		return mustBeDay15;
	}

	public void setMustBeDay15(Integer mustBeDay15) {
		this.mustBeDay15 = mustBeDay15;
	}

	public Integer getRoundingMins() {
		return roundingMins;
	}

	public void setRoundingMins(Integer roundingMins) {
		this.roundingMins = roundingMins;
	}

	public Integer getIsWork() {
		return isWork;
	}

	public void setIsWork(Integer isWork) {
		this.isWork = isWork;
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
