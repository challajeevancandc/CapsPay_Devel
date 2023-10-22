package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;

public class HtgDayPunchData implements Serializable {

	private static final long serialVersionUID = 7152758729595476860L;

	private BigDecimal punchTime = BigDecimal.ZERO;

	private String punchType;

	private int isActualWork;

	private int isTravel;
	
	private int isIaTseTravel;

	private int isGuaranteedWork;

	private BigDecimal startTime = BigDecimal.ZERO;

	private BigDecimal endTime = BigDecimal.ZERO;

	private BigDecimal multiplier = BigDecimal.ZERO;
	
	private int isOnGoldTime;
	
	private int isCalculated;
	
	private int isWorkOnGoldTime;
	
	private int isLongMeal;
	
	private int isCodGridChange;
	
	private int otGridRowIndex;
	
	private String payType = "REG";
	
	private BigDecimal amount = BigDecimal.ZERO;
	
	private int isWeeklyOt = 0;
	
	private int isSecondMeal = 0;
	
	private int isMealCancelled = 0;
	
	private int isSecondHalfMP = 0;
	
	private int standBy = 0;
	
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

	public int getIsActualWork() {
		return isActualWork;
	}

	public void setIsActualWork(int isActualWork) {
		this.isActualWork = isActualWork;
	}

	public int getIsTravel() {
		return isTravel;
	}

	public void setIsTravel(int isTravel) {
		this.isTravel = isTravel;
	}

	public int getIsGuaranteedWork() {
		return isGuaranteedWork;
	}

	public void setIsGuaranteedWork(int isGuaranteedWork) {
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

	/*public BigDecimal getRate() {
		return rate;
	}

	public void setRate(BigDecimal rate) {
		this.rate = rate;
	}*/

	public BigDecimal getMultiplier() {
		return multiplier;
	}

	public void setMultiplier(BigDecimal multiplier) {
		this.multiplier = multiplier;
	}

	public int getIsOnGoldTime() {
		return isOnGoldTime;
	}

	public void setIsOnGoldTime(int isOnGoldTime) {
		this.isOnGoldTime = isOnGoldTime;
	}

	public int getIsCalculated() {
		return isCalculated;
	}

	public void setIsCalculated(int isCalculated) {
		this.isCalculated = isCalculated;
	}

	public int getIsWorkOnGoldTime() {
		return isWorkOnGoldTime;
	}

	public void setIsWorkOnGoldTime(int isWorkOnGoldTime) {
		this.isWorkOnGoldTime = isWorkOnGoldTime;
	}

	public int getIsLongMeal() {
		return isLongMeal;
	}

	public void setIsLongMeal(int isLongMeal) {
		this.isLongMeal = isLongMeal;
	}

	public int getIsCodGridChange() {
		return isCodGridChange;
	}

	public void setIsCodGridChange(int isCodGridChange) {
		this.isCodGridChange = isCodGridChange;
	}

	public int getOtGridRowIndex() {
		return otGridRowIndex;
	}

	public void setOtGridRowIndex(int otGridRowIndex) {
		this.otGridRowIndex = otGridRowIndex;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public String getPayType() {
		return payType;
	}

	public void setPayType(String payType) {
		this.payType = payType;
	}

	public int getIsWeeklyOt() {
		return isWeeklyOt;
	}

	public void setIsWeeklyOt(int isWeeklyOt) {
		this.isWeeklyOt = isWeeklyOt;
	}

	public int getIsSecondMeal() {
		return isSecondMeal;
	}

	public void setIsSecondMeal(int isSecondMeal) {
		this.isSecondMeal = isSecondMeal;
	}

	public int getIsMealCancelled() {
		return isMealCancelled;
	}

	public void setIsMealCancelled(int isMealCancelled) {
		this.isMealCancelled = isMealCancelled;
	}

	public int getIsIaTseTravel() {
		return isIaTseTravel;
	}

	public void setIsIaTseTravel(int isIaTseTravel) {
		this.isIaTseTravel = isIaTseTravel;
	}

	public int getIsSecondHalfMP() {
		return isSecondHalfMP;
	}

	public void setIsSecondHalfMP(int isSecondHalfMP) {
		this.isSecondHalfMP = isSecondHalfMP;
	}

	public int getStandBy() {
		return standBy;
	}

	public void setStandBy(int standBy) {
		this.standBy = standBy;
	}
	
}
