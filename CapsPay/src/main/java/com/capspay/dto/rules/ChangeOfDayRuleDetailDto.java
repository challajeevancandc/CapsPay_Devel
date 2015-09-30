package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ChangeOfDayRuleDetailDto implements Serializable {

	private static final long serialVersionUID = -4620540035153088183L;
	
	private Long changeOfDayRuleDetailId;
	private Long changeOfDayId;
	private Date effectiveDate;
	private int isChangeInto;
	private BigDecimal inTimeOfDay;
	private int elapsedHours;
	private String elapsedHoursCondition;
	private int isAffectsCurrentDay;
	private String processOption;
	private int isChangeOut;
	private BigDecimal outTimeOfDay;
	private int deleted = 0;
	
	public Long getChangeOfDayRuleDetailId() {
		return changeOfDayRuleDetailId;
	}
	public Long getChangeOfDayId() {
		return changeOfDayId;
	}
	public Date getEffectiveDate() {
		return effectiveDate;
	}
	public int getIsChangeInto() {
		return isChangeInto;
	}
	public BigDecimal getInTimeOfDay() {
		return inTimeOfDay;
	}
	public int getElapsedHours() {
		return elapsedHours;
	}
	public String getElapsedHoursCondition() {
		return elapsedHoursCondition;
	}
	public int getIsAffectsCurrentDay() {
		return isAffectsCurrentDay;
	}
	public String getProcessOption() {
		return processOption;
	}
	public int getIsChangeOut() {
		return isChangeOut;
	}
	public BigDecimal getOutTimeOfDay() {
		return outTimeOfDay;
	}
	public int getDeleted() {
		return deleted;
	}
	public void setChangeOfDayRuleDetailId(Long changeOfDayRuleDetailId) {
		this.changeOfDayRuleDetailId = changeOfDayRuleDetailId;
	}
	public void setChangeOfDayId(Long changeOfDayId) {
		this.changeOfDayId = changeOfDayId;
	}
	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
	}
	public void setIsChangeInto(int isChangeInto) {
		this.isChangeInto = isChangeInto;
	}
	public void setInTimeOfDay(BigDecimal inTimeOfDay) {
		this.inTimeOfDay = inTimeOfDay;
	}
	public void setElapsedHours(int elapsedHours) {
		this.elapsedHours = elapsedHours;
	}
	public void setElapsedHoursCondition(String elapsedHoursCondition) {
		this.elapsedHoursCondition = elapsedHoursCondition;
	}
	public void setIsAffectsCurrentDay(int isAffectsCurrentDay) {
		this.isAffectsCurrentDay = isAffectsCurrentDay;
	}
	public void setProcessOption(String processOption) {
		this.processOption = processOption;
	}
	public void setIsChangeOut(int isChangeOut) {
		this.isChangeOut = isChangeOut;
	}
	public void setOutTimeOfDay(BigDecimal outTimeOfDay) {
		this.outTimeOfDay = outTimeOfDay;
	}
	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}
	
	

}
