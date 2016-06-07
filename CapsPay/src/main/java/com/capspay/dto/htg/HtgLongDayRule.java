package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;

public class HtgLongDayRule implements Serializable {

	private static final long serialVersionUID = 1L;

	private BigDecimal numHours = BigDecimal.ZERO;

	private int isElapsed;

	private BigDecimal penaltyHours = BigDecimal.ZERO;

	private int isIncludeTravel;

	private int isReplaceHoursAfterPenalty;

	private int intervals;

	private int minutesLength;

	private String dayType;

	private String penaltyType;

	public BigDecimal getNumHours() {
		return numHours;
	}

	public void setNumHours(BigDecimal numHours) {
		this.numHours = numHours;
	}

	public int getIsElapsed() {
		return isElapsed;
	}

	public void setIsElapsed(int isElapsed) {
		this.isElapsed = isElapsed;
	}

	public BigDecimal getPenaltyHours() {
		return penaltyHours;
	}

	public void setPenaltyHours(BigDecimal penaltyHours) {
		this.penaltyHours = penaltyHours;
	}

	public int getIsIncludeTravel() {
		return isIncludeTravel;
	}

	public void setIsIncludeTravel(int isIncludeTravel) {
		this.isIncludeTravel = isIncludeTravel;
	}

	public int getIsReplaceHoursAfterPenalty() {
		return isReplaceHoursAfterPenalty;
	}

	public void setIsReplaceHoursAfterPenalty(int isReplaceHoursAfterPenalty) {
		this.isReplaceHoursAfterPenalty = isReplaceHoursAfterPenalty;
	}

	public int getIntervals() {
		return intervals;
	}

	public void setIntervals(int intervals) {
		this.intervals = intervals;
	}

	public int getMinutesLength() {
		return minutesLength;
	}

	public void setMinutesLength(int minutesLength) {
		this.minutesLength = minutesLength;
	}

	public String getDayType() {
		return dayType;
	}

	public void setDayType(String dayType) {
		this.dayType = dayType;
	}

	public String getPenaltyType() {
		return penaltyType;
	}

	public void setPenaltyType(String penaltyType) {
		this.penaltyType = penaltyType;
	}

}
