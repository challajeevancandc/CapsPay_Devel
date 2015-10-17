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
 * model for rules - ConsecDayRules
 * 
 * @author svangara
 * 
 */
@NamedQueries({
  	@NamedQuery(name="ConsecDayRules.getConsecDayRulesComboListByRules" , 
  	                      query="SELECT cd FROM ConsecDayRules cd WHERE cd.deleted = 0 ORDER BY consecutiveDayRuleName "),
  	@NamedQuery(name="ConsecDayRules.getConsecDayRuleList" , 
	                      query="SELECT cd FROM ConsecDayRules cd WHERE cd.deleted = 0 ORDER BY consecutiveDayRuleName ")
})


@Entity
@Table(name = "hg_consec_day_rule")
public class ConsecDayRules implements Serializable {

	private static final long serialVersionUID = 3642837262218458153L;

	public static final String GET_CONSEC_DAY_RULES_COMBO_LIST_BY_RULES = "ConsecDayRules.getConsecDayRulesComboListByRules";
	
	public static final String GET_CONSEC_DAY_RULE_LIST = "ConsecDayRules.getConsecDayRuleList";
	
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idhg_consec_day_rule")
	private Long consecutiveDayRuleId;
	
	@Column(name = "rule_name")
	private String consecutiveDayRuleName;
	
	@Column(name = "description")
	private String description;
	
	@Column(name = "any_2_idle_days_break_wk")
	private Integer any2IdleDaysBreakWk;
	
	@Column(name = "must_work_before")
	private Integer mustWorkBefore;
	
	@Column(name = "must_work_after")
	private Integer mustWorkAfter;
	
	@Column(name = "idle_before_after_ok")
	private Integer idleBeforeAfterOK;
	
	@Column(name = "must_be_day_1_5")
	private Integer mustBeDay15;
	
	@Column(name = "rounding_mins")
	private Integer roundingMins;
	
	@Column(name = "is_work")
	private Integer isWork;
	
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

	public Long getConsecutiveDayRuleId() {
		return consecutiveDayRuleId;
	}

	public void setConsecutiveDayRuleId(Long consecutiveDayRuleId) {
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
