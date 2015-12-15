package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;

public class ChangeOfDayRuleDetailDto implements Serializable {

	private static final long serialVersionUID = -4620540035153088183L;

	private Integer changeOfDayRuleDetailId;
	private Integer changeOfDayRuleId;
	private String effectiveDate;
	private int isChangeInto;
	private BigDecimal inTimeOfDay;
	private int elapsedHours;
	private String elapsedHoursCondition;
	private int isAffectsCurrentDay;
	private String processOption;
	private int isChangeOut;
	private BigDecimal outTimeOfDay;
	private int deleted = 0;

	public Integer getChangeOfDayRuleDetailId() {
		return changeOfDayRuleDetailId;
	}

	public void setChangeOfDayRuleDetailId(Integer changeOfDayRuleDetailId) {
		this.changeOfDayRuleDetailId = changeOfDayRuleDetailId;
	}

	public Integer getChangeOfDayRuleId() {
		return changeOfDayRuleId;
	}

	public void setChangeOfDayRuleId(Integer changeOfDayRuleId) {
		this.changeOfDayRuleId = changeOfDayRuleId;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public int getIsChangeInto() {
		return isChangeInto;
	}

	public void setIsChangeInto(int isChangeInto) {
		this.isChangeInto = isChangeInto;
	}

	public BigDecimal getInTimeOfDay() {
		return inTimeOfDay;
	}

	public void setInTimeOfDay(BigDecimal inTimeOfDay) {
		this.inTimeOfDay = inTimeOfDay;
	}

	public int getElapsedHours() {
		return elapsedHours;
	}

	public void setElapsedHours(int elapsedHours) {
		this.elapsedHours = elapsedHours;
	}

	public String getElapsedHoursCondition() {
		return elapsedHoursCondition;
	}

	public void setElapsedHoursCondition(String elapsedHoursCondition) {
		this.elapsedHoursCondition = elapsedHoursCondition;
	}

	public int getIsAffectsCurrentDay() {
		return isAffectsCurrentDay;
	}

	public void setIsAffectsCurrentDay(int isAffectsCurrentDay) {
		this.isAffectsCurrentDay = isAffectsCurrentDay;
	}

	public String getProcessOption() {
		return processOption;
	}

	public void setProcessOption(String processOption) {
		this.processOption = processOption;
	}

	public int getIsChangeOut() {
		return isChangeOut;
	}

	public void setIsChangeOut(int isChangeOut) {
		this.isChangeOut = isChangeOut;
	}

	public BigDecimal getOutTimeOfDay() {
		return outTimeOfDay;
	}

	public void setOutTimeOfDay(BigDecimal outTimeOfDay) {
		this.outTimeOfDay = outTimeOfDay;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

}
