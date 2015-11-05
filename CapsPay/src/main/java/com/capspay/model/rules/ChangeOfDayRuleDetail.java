package com.capspay.model.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "hg_change_of_day_rule_detail")
public class ChangeOfDayRuleDetail implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = -83311764893716483L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idhg_change_of_day_rule_detail")
	private Long changeOfDayRuleDetailId;
	
	@Column(name = "idhg_change_of_day_rule")
	private Long changeOfDayRuleId;
	
	@Column(name = "effective_date")
	private Date effectiveDate;
	
	@Column(name = "change_into")
	private int isChangeInto;
	
	@Column(name = "in_time_of_day", precision = 9, scale = 2)
	private BigDecimal inTimeOfDay;
	
	@Column(name = "elapsed_hrs")
	private int elapsedHours;
	
	@Column(name = "elapsed_hrs_condition")
	private String elapsedHoursCondition;
	
	@Column(name = "affects_current_day")
	private int isAffectsCurrentDay;
	
	@Column(name = "process_option")
	private String processOption;
	
	@Column(name = "change_out")
	private int isChangeOut;
	
	@Column(name = "out_time_of_day", precision = 9, scale = 2)
	private BigDecimal outTimeOfDay;
	
	@Column(name = "Deleted")
	private int deleted = 0;

	public Long getChangeOfDayRuleDetailId() {
		return changeOfDayRuleDetailId;
	}

	public void setChangeOfDayRuleDetailId(Long changeOfDayRuleDetailId) {
		this.changeOfDayRuleDetailId = changeOfDayRuleDetailId;
	}

	public Long getChangeOfDayRuleId() {
		return changeOfDayRuleId;
	}

	public void setChangeOfDayRuleId(Long changeOfDayRuleId) {
		this.changeOfDayRuleId = changeOfDayRuleId;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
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
