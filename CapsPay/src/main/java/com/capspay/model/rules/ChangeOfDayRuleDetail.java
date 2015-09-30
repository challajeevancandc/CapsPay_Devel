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
	private Long changeOfDayId;
	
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
