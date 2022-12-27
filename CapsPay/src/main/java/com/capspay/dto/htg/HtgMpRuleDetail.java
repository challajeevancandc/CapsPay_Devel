package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

public class HtgMpRuleDetail implements Serializable {

	private static final long serialVersionUID = -2770506227149267515L;

	private int mealNumber;
	private BigDecimal elapsedMinHours;
	private BigDecimal elapsedMaxHours;
	private int numIntervals;

	private String interval1Code;
	private BigDecimal interval1Amount;
	private int isPayHour1;

	private String interval2Code;
	private BigDecimal interval2Amount;
	private int isPayHour2;

	private String interval3Code;
	private BigDecimal interval3Amount;
	private int isPayHour3;

	private String interval4Code;
	private BigDecimal interval4Amount;
	private int isPayHour4;

	private String interval5Code;
	private BigDecimal interval5Amount;
	private int isPayHour5;

	private int intervalXMax;
	private int isWeeklyMeal;
	
	private BigDecimal elapsedMinMPs;
	private BigDecimal elapsedMaxMPs;

	List<HtgMpRuleDetailIntervals> intervalList;

	public int getMealNumber() {
		return mealNumber;
	}

	public void setMealNumber(int mealNumber) {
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

	public int getNumIntervals() {
		return numIntervals;
	}

	public void setNumIntervals(int numIntervals) {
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

	public int getIsPayHour1() {
		return isPayHour1;
	}

	public void setIsPayHour1(int isPayHour1) {
		this.isPayHour1 = isPayHour1;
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

	public int getIsPayHour2() {
		return isPayHour2;
	}

	public void setIsPayHour2(int isPayHour2) {
		this.isPayHour2 = isPayHour2;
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

	public int getIsPayHour3() {
		return isPayHour3;
	}

	public void setIsPayHour3(int isPayHour3) {
		this.isPayHour3 = isPayHour3;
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

	public int getIsPayHour4() {
		return isPayHour4;
	}

	public void setIsPayHour4(int isPayHour4) {
		this.isPayHour4 = isPayHour4;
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

	public int getIsPayHour5() {
		return isPayHour5;
	}

	public void setIsPayHour5(int isPayHour5) {
		this.isPayHour5 = isPayHour5;
	}

	public int getIntervalXMax() {
		return intervalXMax;
	}

	public void setIntervalXMax(int intervalXMax) {
		this.intervalXMax = intervalXMax;
	}

	public List<HtgMpRuleDetailIntervals> getIntervalList() {
		return intervalList;
	}

	public void setIntervalList(List<HtgMpRuleDetailIntervals> intervalList) {
		this.intervalList = intervalList;
	}

	public int getIsWeeklyMeal() {
		return isWeeklyMeal;
	}

	public void setIsWeeklyMeal(int isWeeklyMeal) {
		this.isWeeklyMeal = isWeeklyMeal;
	}

	public BigDecimal getElapsedMinMPs() {
		return elapsedMinMPs;
	}

	public void setElapsedMinMPs(BigDecimal elapsedMinMPs) {
		this.elapsedMinMPs = elapsedMinMPs;
	}

	public BigDecimal getElapsedMaxMPs() {
		return elapsedMaxMPs;
	}

	public void setElapsedMaxMPs(BigDecimal elapsedMaxMPs) {
		this.elapsedMaxMPs = elapsedMaxMPs;
	}

}
