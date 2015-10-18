package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class OtLongDayRuleDetailDto implements Serializable {

	private static final long serialVersionUID = 6791153716110457588L;
	
	private Long otLongDayRuleDetailId;
	private Long otLongDayRuleId;
	private Date effectiveDate;
	private Integer bandNumber;
	private Integer intervals;
	private Integer lengthInMinutes;
	private String day5Type;
	private String day5Penalty;
	private String day6Type;
	private String day6Penalty;
	private String day7Type;
	private String day7Penalty;
	private String holidayType;
	private String holidayPenalty;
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
