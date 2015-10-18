package com.capspay.model.rules;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "hg_rule_long_day_detail")
public class OtLongDayRuleDetail implements Serializable {

	private static final long serialVersionUID = -2773721193672939884L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idrule_long_day_detail")
	private Long otLongDayRuleDetailId;
	
	@Column(name = "idrule_long_day")
	private Long otLongDayRuleId;
	
	@Column(name = "effective_date")
	private Date effectiveDate;
	
	@Column(name = "band_num")
	private Integer bandNumber;
	
	@Column(name = "intervals")
	private Integer intervals;
	
	@Column(name = "length_mins")
	private Integer lengthInMinutes;
	
	@Column(name = "day_5_type")
	private String day5Type;
	
	@Column(name = "day_5_penalty")
	private String day5Penalty;
	
	@Column(name = "day_6_type")
	private String day6Type;
	
	@Column(name = "day_6_penalty")
	private String day6Penalty;
	
	@Column(name = "day_7_type")
	private String day7Type;
	
	@Column(name = "day_7_penalty")
	private String day7Penalty;
	
	@Column(name = "hol_type")
	private String holidayType;
	
	@Column(name = "hol_penalty")
	private String holidayPenalty;
	
	@Column(name = "Deleted")
	private Integer deleted;

	
	public Long getOtLongDayRuleDetailId() {
		return otLongDayRuleDetailId;
	}

	public void setOtLongDayRuleDetailId(Long otLongDayRuleDetailId) {
		this.otLongDayRuleDetailId = otLongDayRuleDetailId;
	}

	public Long getOtLongDayRuleId() {
		return otLongDayRuleId;
	}

	public void setOtLongDayRuleId(Long otLongDayRuleId) {
		this.otLongDayRuleId = otLongDayRuleId;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Integer getBandNumber() {
		return bandNumber;
	}

	public void setBandNumber(Integer bandNumber) {
		this.bandNumber = bandNumber;
	}

	public Integer getIntervals() {
		return intervals;
	}

	public void setIntervals(Integer intervals) {
		this.intervals = intervals;
	}

	public Integer getLengthInMinutes() {
		return lengthInMinutes;
	}

	public void setLengthInMinutes(Integer lengthInMinutes) {
		this.lengthInMinutes = lengthInMinutes;
	}

	public String getDay5Type() {
		return day5Type;
	}

	public void setDay5Type(String day5Type) {
		this.day5Type = day5Type;
	}

	public String getDay5Penalty() {
		return day5Penalty;
	}

	public void setDay5Penalty(String day5Penalty) {
		this.day5Penalty = day5Penalty;
	}

	public String getDay6Type() {
		return day6Type;
	}

	public void setDay6Type(String day6Type) {
		this.day6Type = day6Type;
	}

	public String getDay6Penalty() {
		return day6Penalty;
	}

	public void setDay6Penalty(String day6Penalty) {
		this.day6Penalty = day6Penalty;
	}

	public String getDay7Type() {
		return day7Type;
	}

	public void setDay7Type(String day7Type) {
		this.day7Type = day7Type;
	}

	public String getDay7Penalty() {
		return day7Penalty;
	}

	public void setDay7Penalty(String day7Penalty) {
		this.day7Penalty = day7Penalty;
	}

	public String getHolidayType() {
		return holidayType;
	}

	public void setHolidayType(String holidayType) {
		this.holidayType = holidayType;
	}

	public String getHolidayPenalty() {
		return holidayPenalty;
	}

	public void setHolidayPenalty(String holidayPenalty) {
		this.holidayPenalty = holidayPenalty;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}
	
}
