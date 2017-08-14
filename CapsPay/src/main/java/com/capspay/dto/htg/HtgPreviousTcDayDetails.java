package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class HtgPreviousTcDayDetails implements Serializable {

	// TODO: generate serial id
	private static final long serialVersionUID = 1L;

	private Date gridDate;

	private int dayGap;

	private int consecutiveDayNum;

	private int workDayNum;

	private BigDecimal prevTimeOut;

	private BigDecimal prevMakupWardFromOut;

	private BigDecimal prevTravelFromArrive;

	private int prevForce;

	private String prevWorkStatus;

	private String prevWorkStatusDesc;

	private int isWork;

	private int isIdle;

	private int isHoliday;

	private int isTravel;

	private BigDecimal prevGross;

	private String prevWorkZone;
	
	private BigDecimal prevMultiplier;
	
	private BigDecimal prevRate;
	
	private Long timecardDayId;
	
	private BigDecimal totalHours = BigDecimal.ZERO;
	private BigDecimal total1xHours = BigDecimal.ZERO;
	private BigDecimal totalWorkedHours = BigDecimal.ZERO;
	private BigDecimal totalWorked1xHours = BigDecimal.ZERO;
	
	private String tchStartOfWeek;

	public Date getGridDate() {
		return gridDate;
	}

	public void setGridDate(Date gridDate) {
		this.gridDate = gridDate;
	}

	public int getDayGap() {
		return dayGap;
	}

	public void setDayGap(int dayGap) {
		this.dayGap = dayGap;
	}

	public int getWorkDayNum() {
		return workDayNum;
	}

	public void setWorkDayNum(int workDayNum) {
		this.workDayNum = workDayNum;
	}

	public BigDecimal getPrevTimeOut() {
		return prevTimeOut;
	}

	public void setPrevTimeOut(BigDecimal prevTimeOut) {
		this.prevTimeOut = prevTimeOut;
	}

	public BigDecimal getPrevMakupWardFromOut() {
		return prevMakupWardFromOut;
	}

	public void setPrevMakupWardFromOut(BigDecimal prevMakupWardFromOut) {
		this.prevMakupWardFromOut = prevMakupWardFromOut;
	}

	public BigDecimal getPrevTravelFromArrive() {
		return prevTravelFromArrive;
	}

	public void setPrevTravelFromArrive(BigDecimal prevTravelFromArrive) {
		this.prevTravelFromArrive = prevTravelFromArrive;
	}

	public int getPrevForce() {
		return prevForce;
	}

	public void setPrevForce(int prevForce) {
		this.prevForce = prevForce;
	}

	public String getPrevWorkStatus() {
		return prevWorkStatus;
	}

	public void setPrevWorkStatus(String prevWorkStatus) {
		this.prevWorkStatus = prevWorkStatus;
	}

	public String getPrevWorkStatusDesc() {
		return prevWorkStatusDesc;
	}

	public void setPrevWorkStatusDesc(String prevWorkStatusDesc) {
		this.prevWorkStatusDesc = prevWorkStatusDesc;
	}

	public int getIsWork() {
		return isWork;
	}

	public void setIsWork(int isWork) {
		this.isWork = isWork;
	}

	public int getIsIdle() {
		return isIdle;
	}

	public void setIsIdle(int isIdle) {
		this.isIdle = isIdle;
	}

	public int getIsHoliday() {
		return isHoliday;
	}

	public void setIsHoliday(int isHoliday) {
		this.isHoliday = isHoliday;
	}

	public int getIsTravel() {
		return isTravel;
	}

	public void setIsTravel(int isTravel) {
		this.isTravel = isTravel;
	}

	public BigDecimal getPrevGross() {
		return prevGross;
	}

	public void setPrevGross(BigDecimal prevGross) {
		this.prevGross = prevGross;
	}

	public String getPrevWorkZone() {
		return prevWorkZone;
	}

	public void setPrevWorkZone(String prevWorkZone) {
		this.prevWorkZone = prevWorkZone;
	}

	public int getConsecutiveDayNum() {
		return consecutiveDayNum;
	}

	public void setConsecutiveDayNum(int consecutiveDayNum) {
		this.consecutiveDayNum = consecutiveDayNum;
	}

	public BigDecimal getPrevMultiplier() {
		return prevMultiplier;
	}

	public void setPrevMultiplier(BigDecimal prevMultiplier) {
		this.prevMultiplier = prevMultiplier;
	}

	public Long getTimecardDayId() {
		return timecardDayId;
	}

	public void setTimecardDayId(Long timecardDayId) {
		this.timecardDayId = timecardDayId;
	}

	public BigDecimal getPrevRate() {
		return prevRate;
	}

	public void setPrevRate(BigDecimal prevRate) {
		this.prevRate = prevRate;
	}

	public BigDecimal getTotalHours() {
		return totalHours;
	}

	public void setTotalHours(BigDecimal totalHours) {
		this.totalHours = totalHours;
	}

	public BigDecimal getTotal1xHours() {
		return total1xHours;
	}

	public void setTotal1xHours(BigDecimal total1xHours) {
		this.total1xHours = total1xHours;
	}

	public BigDecimal getTotalWorkedHours() {
		return totalWorkedHours;
	}

	public void setTotalWorkedHours(BigDecimal totalWorkedHours) {
		this.totalWorkedHours = totalWorkedHours;
	}

	public BigDecimal getTotalWorked1xHours() {
		return totalWorked1xHours;
	}

	public void setTotalWorked1xHours(BigDecimal totalWorked1xHours) {
		this.totalWorked1xHours = totalWorked1xHours;
	}

	public String getTchStartOfWeek() {
		return tchStartOfWeek;
	}

	public void setTchStartOfWeek(String tchStartOfWeek) {
		this.tchStartOfWeek = tchStartOfWeek;
	}

}
