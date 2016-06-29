package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

import com.capspay.dto.rules.OtRuleMultiplierDetailDto;

public class HtgCodRule implements Serializable {

	private static final long serialVersionUID = -5298570690143999574L;

	private int changeOfDayRuleId;
	private String ruleName;

	// Details
	private String effectiveDate;
	private int isChangeInto;
	private BigDecimal inTimeOfDay = BigDecimal.ZERO;
	private BigDecimal elapsedHours = BigDecimal.ZERO;
	private String elapsedHoursCondition;
	private BigDecimal isAffectsCurrentDay;
	private String processOption;
	private String processOption2;
	private int isChangeOut;
	private BigDecimal outTimeOfDay = BigDecimal.ZERO;

	private List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailList;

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

	public BigDecimal getElapsedHours() {
		return elapsedHours;
	}

	public void setElapsedHours(BigDecimal elapsedHours) {
		this.elapsedHours = elapsedHours;
	}

	public String getElapsedHoursCondition() {
		return elapsedHoursCondition;
	}

	public void setElapsedHoursCondition(String elapsedHoursCondition) {
		this.elapsedHoursCondition = elapsedHoursCondition;
	}

	public BigDecimal getIsAffectsCurrentDay() {
		return isAffectsCurrentDay;
	}

	public void setIsAffectsCurrentDay(BigDecimal isAffectsCurrentDay) {
		this.isAffectsCurrentDay = isAffectsCurrentDay;
	}

	public String getProcessOption() {
		return processOption;
	}

	public void setProcessOption(String processOption) {
		this.processOption = processOption;
	}

	public String getProcessOption2() {
		return processOption2;
	}

	public void setProcessOption2(String processOption2) {
		this.processOption2 = processOption2;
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

	public List<OtRuleMultiplierDetailDto> getOtRuleMultiplierDetailList() {
		return otRuleMultiplierDetailList;
	}

	public void setOtRuleMultiplierDetailList(List<OtRuleMultiplierDetailDto> otRuleMultiplierDetailList) {
		this.otRuleMultiplierDetailList = otRuleMultiplierDetailList;
	}

}
