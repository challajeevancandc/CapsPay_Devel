package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;

public class HtgDayPunchData implements Serializable {

	private static final long serialVersionUID = 7152758729595476860L;

	private BigDecimal punchTime;

	private String punchType;

	private Integer isActualWork;

	private Integer isTravel;
	
	private Integer isGuaranteedWork;
	
	private BigDecimal startTime;
	
	private BigDecimal endTime;

	public BigDecimal getPunchTime() {
		return punchTime;
	}

	public void setPunchTime(BigDecimal punchTime) {
		this.punchTime = punchTime;
	}

	public String getPunchType() {
		return punchType;
	}

	public void setPunchType(String punchType) {
		this.punchType = punchType;
	}

	public Integer getIsActualWork() {
		return isActualWork;
	}

	public void setIsActualWork(Integer isActualWork) {
		this.isActualWork = isActualWork;
	}

	public Integer getIsTravel() {
		return isTravel;
	}

	public void setIsTravel(Integer isTravel) {
		this.isTravel = isTravel;
	}

	public Integer getIsGuaranteedWork() {
		return isGuaranteedWork;
	}

	public void setIsGuaranteedWork(Integer isGuaranteedWork) {
		this.isGuaranteedWork = isGuaranteedWork;
	}

	public BigDecimal getStartTime() {
		return startTime;
	}

	public void setStartTime(BigDecimal startTime) {
		this.startTime = startTime;
	}

	public BigDecimal getEndTime() {
		return endTime;
	}

	public void setEndTime(BigDecimal endTime) {
		this.endTime = endTime;
	}

}
