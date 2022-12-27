package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class MpRuleHeaderDetailDto implements Serializable {

	private static final long serialVersionUID = -6057486647987393417L;

	private Integer mpRuleMealId;
	private Integer mpRuleDetailId;
	
	private Integer mealNumber;
	private BigDecimal mealElapsedMinimum;
	private BigDecimal mealElapsedMaximum;
	private Integer mealIntervals;
	
	private String mealInterval1Code;
	private BigDecimal mealInterval1Amount;
	private Integer mealInterval1PayHour;
	private String mealInterval2Code;
	private BigDecimal mealInterval2Amount;
	private Integer mealInterval2PayHour;
	private String mealInterval3Code;
	private BigDecimal mealInterval3Amount;
	private Integer mealInterval3PayHour;
	private String mealInterval4Code;
	private BigDecimal mealInterval4Amount;
	private Integer mealInterval4PayHour;
	private String mealInterval5Code;
	private BigDecimal mealInterval5Amount;
	private Integer mealInterval5PayHour;
	private Integer mealIntervalXMaximum;
	
	private BigDecimal mealLateFlat;
	private BigDecimal mealMissedFlat;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private Integer isWeeklyMeal;
	
	private BigDecimal elapsedMinMPs;
	private BigDecimal elapsedMaxMPs;
	

	public Integer getMpRuleMealId() {
		return mpRuleMealId;
	}

	public void setMpRuleMealId(Integer mpRuleMealId) {
		this.mpRuleMealId = mpRuleMealId;
	}

	public Integer getMpRuleDetailId() {
		return mpRuleDetailId;
	}

	public void setMpRuleDetailId(Integer mpRuleDetailId) {
		this.mpRuleDetailId = mpRuleDetailId;
	}

	public Integer getMealNumber() {
		return mealNumber;
	}

	public void setMealNumber(Integer mealNumber) {
		this.mealNumber = mealNumber;
	}

	public Integer getMealIntervals() {
		return mealIntervals;
	}

	public void setMealIntervals(Integer mealIntervals) {
		this.mealIntervals = mealIntervals;
	}

	public String getMealInterval1Code() {
		return mealInterval1Code;
	}

	public void setMealInterval1Code(String mealInterval1Code) {
		this.mealInterval1Code = mealInterval1Code;
	}

	public BigDecimal getMealInterval1Amount() {
		return mealInterval1Amount;
	}

	public void setMealInterval1Amount(BigDecimal mealInterval1Amount) {
		this.mealInterval1Amount = mealInterval1Amount;
	}

	public Integer getMealInterval1PayHour() {
		return mealInterval1PayHour;
	}

	public void setMealInterval1PayHour(Integer mealInterval1PayHour) {
		this.mealInterval1PayHour = mealInterval1PayHour;
	}

	public String getMealInterval2Code() {
		return mealInterval2Code;
	}

	public void setMealInterval2Code(String mealInterval2Code) {
		this.mealInterval2Code = mealInterval2Code;
	}

	public BigDecimal getMealInterval2Amount() {
		return mealInterval2Amount;
	}

	public void setMealInterval2Amount(BigDecimal mealInterval2Amount) {
		this.mealInterval2Amount = mealInterval2Amount;
	}

	public Integer getMealInterval2PayHour() {
		return mealInterval2PayHour;
	}

	public void setMealInterval2PayHour(Integer mealInterval2PayHour) {
		this.mealInterval2PayHour = mealInterval2PayHour;
	}

	public String getMealInterval3Code() {
		return mealInterval3Code;
	}

	public void setMealInterval3Code(String mealInterval3Code) {
		this.mealInterval3Code = mealInterval3Code;
	}

	public BigDecimal getMealInterval3Amount() {
		return mealInterval3Amount;
	}

	public void setMealInterval3Amount(BigDecimal mealInterval3Amount) {
		this.mealInterval3Amount = mealInterval3Amount;
	}

	public Integer getMealInterval3PayHour() {
		return mealInterval3PayHour;
	}

	public void setMealInterval3PayHour(Integer mealInterval3PayHour) {
		this.mealInterval3PayHour = mealInterval3PayHour;
	}

	public String getMealInterval4Code() {
		return mealInterval4Code;
	}

	public void setMealInterval4Code(String mealInterval4Code) {
		this.mealInterval4Code = mealInterval4Code;
	}

	public BigDecimal getMealInterval4Amount() {
		return mealInterval4Amount;
	}

	public void setMealInterval4Amount(BigDecimal mealInterval4Amount) {
		this.mealInterval4Amount = mealInterval4Amount;
	}

	public Integer getMealInterval4PayHour() {
		return mealInterval4PayHour;
	}

	public void setMealInterval4PayHour(Integer mealInterval4PayHour) {
		this.mealInterval4PayHour = mealInterval4PayHour;
	}

	public String getMealInterval5Code() {
		return mealInterval5Code;
	}

	public void setMealInterval5Code(String mealInterval5Code) {
		this.mealInterval5Code = mealInterval5Code;
	}

	public BigDecimal getMealInterval5Amount() {
		return mealInterval5Amount;
	}

	public void setMealInterval5Amount(BigDecimal mealInterval5Amount) {
		this.mealInterval5Amount = mealInterval5Amount;
	}

	public Integer getMealInterval5PayHour() {
		return mealInterval5PayHour;
	}

	public void setMealInterval5PayHour(Integer mealInterval5PayHour) {
		this.mealInterval5PayHour = mealInterval5PayHour;
	}

	public Integer getMealIntervalXMaximum() {
		return mealIntervalXMaximum;
	}

	public void setMealIntervalXMaximum(Integer mealIntervalXMaximum) {
		this.mealIntervalXMaximum = mealIntervalXMaximum;
	}

	public BigDecimal getMealElapsedMinimum() {
		return mealElapsedMinimum;
	}

	public void setMealElapsedMinimum(BigDecimal mealElapsedMinimum) {
		this.mealElapsedMinimum = mealElapsedMinimum;
	}

	public BigDecimal getMealElapsedMaximum() {
		return mealElapsedMaximum;
	}

	public void setMealElapsedMaximum(BigDecimal mealElapsedMaximum) {
		this.mealElapsedMaximum = mealElapsedMaximum;
	}

	public BigDecimal getMealLateFlat() {
		return mealLateFlat;
	}

	public void setMealLateFlat(BigDecimal mealLateFlat) {
		this.mealLateFlat = mealLateFlat;
	}

	public BigDecimal getMealMissedFlat() {
		return mealMissedFlat;
	}

	public void setMealMissedFlat(BigDecimal mealMissedFlat) {
		this.mealMissedFlat = mealMissedFlat;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public Integer getIsWeeklyMeal() {
		return isWeeklyMeal;
	}

	public void setIsWeeklyMeal(Integer isWeeklyMeal) {
		this.isWeeklyMeal = isWeeklyMeal;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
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
