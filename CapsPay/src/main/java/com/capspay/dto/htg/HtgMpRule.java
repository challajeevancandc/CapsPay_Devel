package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

public class HtgMpRule implements Serializable {

	private static final long serialVersionUID = -9079818123468229541L;

	private Integer mpRuleId;
	private Integer mpRuleHeaderId;

	private BigDecimal mealLengthMinimum;

	private BigDecimal mealLengthMaximum;

	private String only1MealWithinCode;

	private BigDecimal only1MealWithinAmount;

	private Integer maximumMealsWithPenalty;

	private String lastMealMinimumHoursCode;

	private BigDecimal lastMealMinimumHoursAmount;

	private BigDecimal lastMealTotalWorkMinimum;

	private Integer gracePeriod;

	private Integer isGracePeriod2Diff;

	private Integer gracePeriod2;

	private Integer wrapGracePeriod;

	private Integer intervalMinutes;

	private Integer intervalMinutes2;

	private Integer isMeal2SameAsMeal1;

	private Integer allowFrenchHours;

	private Integer lastMealWalkingAllowed;

	private BigDecimal lastMealWalkingGracePeriod;

	private String payLastMealTimeCode;

	private Integer mealsNd;

	private Integer mealNdInGoldTime;

	private Integer isSubtractMealInGoldTime;

	private BigDecimal mpBuyoutAmount;

	private BigDecimal penaltyTimeMinimum;

	private BigDecimal penaltyTimeMaximum;

	private Integer penaltyIncrementMinutes;

	private BigDecimal penaltyMeal1Rate;

	private String penaltyMeal1Code;

	private BigDecimal ndbCutoffInterval;

	private Integer portalToPortal;

	private Integer includeTravelAM;

	private Integer includeTravelPM;

	private Integer includeMakeupAM;

	private Integer includeMakeupPM;
	
	List<HtgMpRuleDetail> mealDetailList;

	public Integer getMpRuleId() {
		return mpRuleId;
	}

	public void setMpRuleId(Integer mpRuleId) {
		this.mpRuleId = mpRuleId;
	}

	public Integer getMpRuleHeaderId() {
		return mpRuleHeaderId;
	}

	public void setMpRuleHeaderId(Integer mpRuleHeaderId) {
		this.mpRuleHeaderId = mpRuleHeaderId;
	}

	public BigDecimal getMealLengthMinimum() {
		return mealLengthMinimum;
	}

	public void setMealLengthMinimum(BigDecimal mealLengthMinimum) {
		this.mealLengthMinimum = mealLengthMinimum;
	}

	public BigDecimal getMealLengthMaximum() {
		return mealLengthMaximum;
	}

	public void setMealLengthMaximum(BigDecimal mealLengthMaximum) {
		this.mealLengthMaximum = mealLengthMaximum;
	}

	public String getOnly1MealWithinCode() {
		return only1MealWithinCode;
	}

	public void setOnly1MealWithinCode(String only1MealWithinCode) {
		this.only1MealWithinCode = only1MealWithinCode;
	}

	public BigDecimal getOnly1MealWithinAmount() {
		return only1MealWithinAmount;
	}

	public void setOnly1MealWithinAmount(BigDecimal only1MealWithinAmount) {
		this.only1MealWithinAmount = only1MealWithinAmount;
	}

	public Integer getMaximumMealsWithPenalty() {
		return maximumMealsWithPenalty;
	}

	public void setMaximumMealsWithPenalty(Integer maximumMealsWithPenalty) {
		this.maximumMealsWithPenalty = maximumMealsWithPenalty;
	}

	public String getLastMealMinimumHoursCode() {
		return lastMealMinimumHoursCode;
	}

	public void setLastMealMinimumHoursCode(String lastMealMinimumHoursCode) {
		this.lastMealMinimumHoursCode = lastMealMinimumHoursCode;
	}

	public BigDecimal getLastMealMinimumHoursAmount() {
		return lastMealMinimumHoursAmount;
	}

	public void setLastMealMinimumHoursAmount(
			BigDecimal lastMealMinimumHoursAmount) {
		this.lastMealMinimumHoursAmount = lastMealMinimumHoursAmount;
	}

	public BigDecimal getLastMealTotalWorkMinimum() {
		return lastMealTotalWorkMinimum;
	}

	public void setLastMealTotalWorkMinimum(BigDecimal lastMealTotalWorkMinimum) {
		this.lastMealTotalWorkMinimum = lastMealTotalWorkMinimum;
	}

	public Integer getGracePeriod() {
		return gracePeriod;
	}

	public void setGracePeriod(Integer gracePeriod) {
		this.gracePeriod = gracePeriod;
	}

	public Integer getIsGracePeriod2Diff() {
		return isGracePeriod2Diff;
	}

	public void setIsGracePeriod2Diff(Integer isGracePeriod2Diff) {
		this.isGracePeriod2Diff = isGracePeriod2Diff;
	}

	public Integer getGracePeriod2() {
		return gracePeriod2;
	}

	public void setGracePeriod2(Integer gracePeriod2) {
		this.gracePeriod2 = gracePeriod2;
	}

	public Integer getWrapGracePeriod() {
		return wrapGracePeriod;
	}

	public void setWrapGracePeriod(Integer wrapGracePeriod) {
		this.wrapGracePeriod = wrapGracePeriod;
	}

	public Integer getIntervalMinutes() {
		return intervalMinutes;
	}

	public void setIntervalMinutes(Integer intervalMinutes) {
		this.intervalMinutes = intervalMinutes;
	}

	public Integer getIntervalMinutes2() {
		return intervalMinutes2;
	}

	public void setIntervalMinutes2(Integer intervalMinutes2) {
		this.intervalMinutes2 = intervalMinutes2;
	}

	public Integer getIsMeal2SameAsMeal1() {
		return isMeal2SameAsMeal1;
	}

	public void setIsMeal2SameAsMeal1(Integer isMeal2SameAsMeal1) {
		this.isMeal2SameAsMeal1 = isMeal2SameAsMeal1;
	}

	public Integer getAllowFrenchHours() {
		return allowFrenchHours;
	}

	public void setAllowFrenchHours(Integer allowFrenchHours) {
		this.allowFrenchHours = allowFrenchHours;
	}

	public Integer getLastMealWalkingAllowed() {
		return lastMealWalkingAllowed;
	}

	public void setLastMealWalkingAllowed(Integer lastMealWalkingAllowed) {
		this.lastMealWalkingAllowed = lastMealWalkingAllowed;
	}

	public BigDecimal getLastMealWalkingGracePeriod() {
		return lastMealWalkingGracePeriod;
	}

	public void setLastMealWalkingGracePeriod(
			BigDecimal lastMealWalkingGracePeriod) {
		this.lastMealWalkingGracePeriod = lastMealWalkingGracePeriod;
	}

	public String getPayLastMealTimeCode() {
		return payLastMealTimeCode;
	}

	public void setPayLastMealTimeCode(String payLastMealTimeCode) {
		this.payLastMealTimeCode = payLastMealTimeCode;
	}

	public Integer getMealsNd() {
		return mealsNd;
	}

	public void setMealsNd(Integer mealsNd) {
		this.mealsNd = mealsNd;
	}

	public Integer getMealNdInGoldTime() {
		return mealNdInGoldTime;
	}

	public void setMealNdInGoldTime(Integer mealNdInGoldTime) {
		this.mealNdInGoldTime = mealNdInGoldTime;
	}

	public Integer getIsSubtractMealInGoldTime() {
		return isSubtractMealInGoldTime;
	}

	public void setIsSubtractMealInGoldTime(Integer isSubtractMealInGoldTime) {
		this.isSubtractMealInGoldTime = isSubtractMealInGoldTime;
	}

	public BigDecimal getMpBuyoutAmount() {
		return mpBuyoutAmount;
	}

	public void setMpBuyoutAmount(BigDecimal mpBuyoutAmount) {
		this.mpBuyoutAmount = mpBuyoutAmount;
	}

	public BigDecimal getPenaltyTimeMinimum() {
		return penaltyTimeMinimum;
	}

	public void setPenaltyTimeMinimum(BigDecimal penaltyTimeMinimum) {
		this.penaltyTimeMinimum = penaltyTimeMinimum;
	}

	public BigDecimal getPenaltyTimeMaximum() {
		return penaltyTimeMaximum;
	}

	public void setPenaltyTimeMaximum(BigDecimal penaltyTimeMaximum) {
		this.penaltyTimeMaximum = penaltyTimeMaximum;
	}

	public Integer getPenaltyIncrementMinutes() {
		return penaltyIncrementMinutes;
	}

	public void setPenaltyIncrementMinutes(Integer penaltyIncrementMinutes) {
		this.penaltyIncrementMinutes = penaltyIncrementMinutes;
	}

	public BigDecimal getPenaltyMeal1Rate() {
		return penaltyMeal1Rate;
	}

	public void setPenaltyMeal1Rate(BigDecimal penaltyMeal1Rate) {
		this.penaltyMeal1Rate = penaltyMeal1Rate;
	}

	public String getPenaltyMeal1Code() {
		return penaltyMeal1Code;
	}

	public void setPenaltyMeal1Code(String penaltyMeal1Code) {
		this.penaltyMeal1Code = penaltyMeal1Code;
	}

	public BigDecimal getNdbCutoffInterval() {
		return ndbCutoffInterval;
	}

	public void setNdbCutoffInterval(BigDecimal ndbCutoffInterval) {
		this.ndbCutoffInterval = ndbCutoffInterval;
	}

	public Integer getPortalToPortal() {
		return portalToPortal;
	}

	public void setPortalToPortal(Integer portalToPortal) {
		this.portalToPortal = portalToPortal;
	}

	public Integer getIncludeTravelAM() {
		return includeTravelAM;
	}

	public void setIncludeTravelAM(Integer includeTravelAM) {
		this.includeTravelAM = includeTravelAM;
	}

	public Integer getIncludeTravelPM() {
		return includeTravelPM;
	}

	public void setIncludeTravelPM(Integer includeTravelPM) {
		this.includeTravelPM = includeTravelPM;
	}

	public Integer getIncludeMakeupAM() {
		return includeMakeupAM;
	}

	public void setIncludeMakeupAM(Integer includeMakeupAM) {
		this.includeMakeupAM = includeMakeupAM;
	}

	public Integer getIncludeMakeupPM() {
		return includeMakeupPM;
	}

	public void setIncludeMakeupPM(Integer includeMakeupPM) {
		this.includeMakeupPM = includeMakeupPM;
	}

	public List<HtgMpRuleDetail> getMealDetailList() {
		return mealDetailList;
	}

	public void setMealDetailList(List<HtgMpRuleDetail> mealDetailList) {
		this.mealDetailList = mealDetailList;
	}

}
