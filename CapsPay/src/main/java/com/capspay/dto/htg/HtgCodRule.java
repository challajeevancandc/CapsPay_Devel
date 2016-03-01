package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;

public class HtgCodRule implements Serializable {

	private static final long serialVersionUID = -5298570690143999574L;

	private int changeOfDayRuleId;
	private String ruleName;

	// Details
	private String effectiveDate;
	private int isChangeInto;
	private BigDecimal inTimeOfDay;
	private int elapsedHours;
	private String elapsedHoursCondition;
	private int isAffectsCurrentDay;
	private String processOption;
	private String processOption2;
	private int isChangeOut;
	private BigDecimal outTimeOfDay;
	
	private HtgOtRule otRuleGridRule;
	
	private int codCurrent;

	public int getChangeOfDayRuleId() {
		return changeOfDayRuleId;
	}

	public void setChangeOfDayRuleId(int changeOfDayRuleId) {
		this.changeOfDayRuleId = changeOfDayRuleId;
	}

	public String getRuleName() {
		return ruleName;
	}

	public void setRuleName(String ruleName) {
		this.ruleName = ruleName;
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

	public int getCodCurrent() {
		return codCurrent;
	}

	public void setCodCurrent(int codCurrent) {
		this.codCurrent = codCurrent;
	}

	public String getProcessOption2() {
		return processOption2;
	}

	public void setProcessOption2(String processOption2) {
		this.processOption2 = processOption2;
	}

	public HtgOtRule getOtRuleGridRule() {
		return otRuleGridRule;
	}

	public void setOtRuleGridRule(HtgOtRule otRuleGridRule) {
		this.otRuleGridRule = otRuleGridRule;
	}

}
