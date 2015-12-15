package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

public class ConsecDayRulesDto implements Serializable {

	private static final long serialVersionUID = -7929505649809549754L;

	private Integer consecutiveDayRuleId;
	private String consecutiveDayRuleName;
	private String description;
	private Integer any2IdleDaysBreakWk;
	private Integer mustWorkBefore;
	private Integer mustWorkAfter;
	private Integer idleBeforeAfterOk;
	private Integer mustBeDay15;
	private BigDecimal roundingMins;
	private Integer isWork;
	private Integer isActive;
	private Integer deleted = 0;
	private Integer detailIndex;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;

	private List<ConsecDayRulesDetailDto> consecutiveDayRuleDetailList;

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

	public Integer getIdleBeforeAfterOk() {
		return idleBeforeAfterOk;
	}

	public void setIdleBeforeAfterOk(Integer idleBeforeAfterOk) {
		this.idleBeforeAfterOk = idleBeforeAfterOk;
	}

	public Integer getMustBeDay15() {
		return mustBeDay15;
	}

	public void setMustBeDay15(Integer mustBeDay15) {
		this.mustBeDay15 = mustBeDay15;
	}

	public BigDecimal getRoundingMins() {
		return roundingMins;
	}

	public void setRoundingMins(BigDecimal roundingMins) {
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

	public Integer getDetailIndex() {
		return detailIndex;
	}

	public void setDetailIndex(Integer detailIndex) {
		this.detailIndex = detailIndex;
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

	public List<ConsecDayRulesDetailDto> getConsecutiveDayRuleDetailList() {
		return consecutiveDayRuleDetailList;
	}

	public void setConsecutiveDayRuleDetailList(List<ConsecDayRulesDetailDto> consecutiveDayRuleDetailList) {
		this.consecutiveDayRuleDetailList = consecutiveDayRuleDetailList;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}
