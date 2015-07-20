package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class ConsecDayRulesDto implements Serializable {

	private static final long serialVersionUID = -7929505649809549754L;

	private Long id;
	private String ruleName;
	private String description;
	private Integer any2IdleDaysBreakWk;
	private Integer mustWorkBefore;
	private Integer mustWorkAfter;
	private Integer idleBeforeAfterOK;
	private Integer mustBeDay15;
	private Integer roundingMins;
	private Integer isWork;
	private Integer isActive;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;
	private Boolean success = false;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
