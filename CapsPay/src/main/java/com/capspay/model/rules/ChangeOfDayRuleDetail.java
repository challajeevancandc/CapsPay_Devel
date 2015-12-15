package com.capspay.model.rules;

import java.io.Serializable;
import java.math.BigDecimal;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Hg_Change_Of_Day_Rule_Detail")
public class ChangeOfDayRuleDetail implements Serializable {

	private static final long serialVersionUID = -83311764893716483L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Hg_Change_Of_Day_Rule_Detail_Id")
	private Integer changeOfDayRuleDetailId;

	@Column(name = "Hg_Change_Of_Day_Rule_Id")
	private Integer changeOfDayRuleId;

	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Is_Change_Into")
	private int isChangeInto;

	@Column(name = "In_Time_Of_Day", precision = 9, scale = 2)
	private BigDecimal inTimeOfDay;

	@Column(name = "Elapsed_Hrs")
	private int elapsedHours;

	@Column(name = "Elapsed_Hrs_Condition")
	private String elapsedHoursCondition;

	@Column(name = "Is_Affects_Current_Day")
	private int isAffectsCurrentDay;

	@Column(name = "Process_Option")
	private String processOption;

	@Column(name = "Is_Change_Out")
	private int isChangeOut;

	@Column(name = "Out_Time_Of_Day", precision = 9, scale = 2)
	private BigDecimal outTimeOfDay;

	@Column(name = "Is_Deleted")
	private int deleted;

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
