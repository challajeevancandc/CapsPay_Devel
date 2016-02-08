package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

public class HtgMpRuleDetail implements Serializable {

	private static final long serialVersionUID = -2770506227149267515L;

	private Integer mealNumber;
	private BigDecimal elapsedMinHours;
	private BigDecimal elapsedMaxHours;
	private Integer numIntervals;

	private String interval1Code;
	private BigDecimal interval1Amount;

	private String interval2Code;
	private BigDecimal interval2Amount;

	private String interval3Code;
	private BigDecimal interval3Amount;

	private String interval4Code;
	private BigDecimal interval4Amount;

	private String interval5Code;
	private BigDecimal interval5Amount;

	private Integer intervalXMax;
	
	private Integer isPayHour;
	
	List<HtgMpRuleDetailIntervals> intervalList;

	public Integer getMealNumber() {
		return mealNumber;
	}

	public void setMealNumber(Integer mealNumber) {
		this.mealNumber = mealNumber;
	}

	public BigDecimal getElapsedMinHours() {
		return elapsedMinHours;
	}

	public void setElapsedMinHours(BigDecimal elapsedMinHours) {
		this.elapsedMinHours = elapsedMinHours;
	}

	public BigDecimal getElapsedMaxHours() {
		return elapsedMaxHours;
	}

	public void setElapsedMaxHours(BigDecimal elapsedMaxHours) {
		this.elapsedMaxHours = elapsedMaxHours;
	}

	public Integer getNumIntervals() {
		return numIntervals;
	}

	public void setNumIntervals(Integer numIntervals) {
		this.numIntervals = numIntervals;
	}

	public String getInterval1Code() {
		return interval1Code;
	}

	public void setInterval1Code(String interval1Code) {
		this.interval1Code = interval1Code;
	}

	public BigDecimal getInterval1Amount() {
		return interval1Amount;
	}

	public void setInterval1Amount(BigDecimal interval1Amount) {
		this.interval1Amount = interval1Amount;
	}

	public String getInterval2Code() {
		return interval2Code;
	}

	public void setInterval2Code(String interval2Code) {
		this.interval2Code = interval2Code;
	}

	public BigDecimal getInterval2Amount() {
		return interval2Amount;
	}

	public void setInterval2Amount(BigDecimal interval2Amount) {
		this.interval2Amount = interval2Amount;
	}

	public String getInterval3Code() {
		return interval3Code;
	}

	public void setInterval3Code(String interval3Code) {
		this.interval3Code = interval3Code;
	}

	public BigDecimal getInterval3Amount() {
		return interval3Amount;
	}

	public void setInterval3Amount(BigDecimal interval3Amount) {
		this.interval3Amount = interval3Amount;
	}

	public String getInterval4Code() {
		return interval4Code;
	}

	public void setInterval4Code(String interval4Code) {
		this.interval4Code = interval4Code;
	}

	public BigDecimal getInterval4Amount() {
		return interval4Amount;
	}

	public void setInterval4Amount(BigDecimal interval4Amount) {
		this.interval4Amount = interval4Amount;
	}

	public String getInterval5Code() {
		return interval5Code;
	}

	public void setInterval5Code(String interval5Code) {
		this.interval5Code = interval5Code;
	}

	public BigDecimal getInterval5Amount() {
		return interval5Amount;
	}

	public void setInterval5Amount(BigDecimal interval5Amount) {
		this.interval5Amount = interval5Amount;
	}

	public Integer getIntervalXMax() {
		return intervalXMax;
	}

	public void setIntervalXMax(Integer intervalXMax) {
		this.intervalXMax = intervalXMax;
	}

	public List<HtgMpRuleDetailIntervals> getIntervalList() {
		return intervalList;
	}

	public void setIntervalList(List<HtgMpRuleDetailIntervals> intervalList) {
		this.intervalList = intervalList;
	}

	public Integer getIsPayHour() {
		return isPayHour;
	}

	public void setIsPayHour(Integer isPayHour) {
		this.isPayHour = isPayHour;
	}

}
