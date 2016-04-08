package com.capspay.dto.htg;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.List;

public class HtgMpRule implements Serializable {

	private static final long serialVersionUID = -9079818123468229541L;

	private int mpRuleId;
	private String ruleName;
	private int mpRuleDetailId;

	private BigDecimal mealLengthMinimum = BigDecimal.ZERO;

	private BigDecimal mealLengthMaximum = BigDecimal.ZERO;

	private String only1MealWithinCode;

	private BigDecimal only1MealWithinAmount = BigDecimal.ZERO;

	private int maximumMealsWithPenalty;

	private String lastMealMinimumHoursCode;

	private BigDecimal lastMealMinimumHoursAmount = BigDecimal.ZERO;

	private BigDecimal lastMealTotalWorkMinimum = BigDecimal.ZERO;

	private int gracePeriod;

	private int isGracePeriod2Diff;

	private int gracePeriod2;

	private int wrapGracePeriod;

	private int intervalMinutes;

	private int intervalMinutes2;

	private int isMeal2SameAsMeal1;

	private int allowFrenchHours;

	private int lastMealWalkingAllowed;

	private BigDecimal lastMealWalkingGracePeriod = BigDecimal.ZERO;

	private String payLastMealTimeCode;

	private int mealsNd;

	private int mealNdInGoldTime;

	private int isSubtractMealInGoldTime;

	private BigDecimal mpBuyoutAmount = BigDecimal.ZERO;

	private BigDecimal penaltyTimeMinimum = BigDecimal.ZERO;

	private BigDecimal penaltyTimeMaximum = BigDecimal.ZERO;

	private int penaltyIncrementMinutes;

	private BigDecimal penaltyMeal1Rate = BigDecimal.ZERO;

	private String penaltyMeal1Code;

	private BigDecimal ndbCutoffInterval = BigDecimal.ZERO;

	private int isPortalToPortal;

	private int isIncludeTravelAM;

	private int isIncludeTravelPM;

	private int isIncludeMakeupAM;

	private int isIncludeMakeupPM;

	List<HtgMpRuleDetail> mealDetailList;

	public int getMpRuleId() {
		return mpRuleId;
	}

	public void setMpRuleId(int mpRuleId) {
		this.mpRuleId = mpRuleId;
	}

	public String getRuleName() {
		return ruleName;
	}

	public void setRuleName(String ruleName) {
		this.ruleName = ruleName;
	}

	public int getMpRuleDetailId() {
		return mpRuleDetailId;
	}

	public void setMpRuleDetailId(int mpRuleDetailId) {
		this.mpRuleDetailId = mpRuleDetailId;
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

	public int getMaximumMealsWithPenalty() {
		return maximumMealsWithPenalty;
	}

	public void setMaximumMealsWithPenalty(int maximumMealsWithPenalty) {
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

	public void setLastMealMinimumHoursAmount(BigDecimal lastMealMinimumHoursAmount) {
		this.lastMealMinimumHoursAmount = lastMealMinimumHoursAmount;
	}

	public BigDecimal getLastMealTotalWorkMinimum() {
		return lastMealTotalWorkMinimum;
	}

	public void setLastMealTotalWorkMinimum(BigDecimal lastMealTotalWorkMinimum) {
		this.lastMealTotalWorkMinimum = lastMealTotalWorkMinimum;
	}

	public int getGracePeriod() {
		return gracePeriod;
	}

	public void setGracePeriod(int gracePeriod) {
		this.gracePeriod = gracePeriod;
	}

	public int getIsGracePeriod2Diff() {
		return isGracePeriod2Diff;
	}

	public void setIsGracePeriod2Diff(int isGracePeriod2Diff) {
		this.isGracePeriod2Diff = isGracePeriod2Diff;
	}

	public int getGracePeriod2() {
		return gracePeriod2;
	}

	public void setGracePeriod2(int gracePeriod2) {
		this.gracePeriod2 = gracePeriod2;
	}

	public int getWrapGracePeriod() {
		return wrapGracePeriod;
	}

	public void setWrapGracePeriod(int wrapGracePeriod) {
		this.wrapGracePeriod = wrapGracePeriod;
	}

	public int getIntervalMinutes() {
		return intervalMinutes;
	}

	public void setIntervalMinutes(int intervalMinutes) {
		this.intervalMinutes = intervalMinutes;
	}

	public int getIntervalMinutes2() {
		return intervalMinutes2;
	}

	public void setIntervalMinutes2(int intervalMinutes2) {
		this.intervalMinutes2 = intervalMinutes2;
	}

	public int getIsMeal2SameAsMeal1() {
		return isMeal2SameAsMeal1;
	}

	public void setIsMeal2SameAsMeal1(int isMeal2SameAsMeal1) {
		this.isMeal2SameAsMeal1 = isMeal2SameAsMeal1;
	}

	public int getAllowFrenchHours() {
		return allowFrenchHours;
	}

	public void setAllowFrenchHours(int allowFrenchHours) {
		this.allowFrenchHours = allowFrenchHours;
	}

	public int getLastMealWalkingAllowed() {
		return lastMealWalkingAllowed;
	}

	public void setLastMealWalkingAllowed(int lastMealWalkingAllowed) {
		this.lastMealWalkingAllowed = lastMealWalkingAllowed;
	}

	public BigDecimal getLastMealWalkingGracePeriod() {
		return lastMealWalkingGracePeriod;
	}

	public void setLastMealWalkingGracePeriod(BigDecimal lastMealWalkingGracePeriod) {
		this.lastMealWalkingGracePeriod = lastMealWalkingGracePeriod;
	}

	public String getPayLastMealTimeCode() {
		return payLastMealTimeCode;
	}

	public void setPayLastMealTimeCode(String payLastMealTimeCode) {
		this.payLastMealTimeCode = payLastMealTimeCode;
	}

	public int getMealsNd() {
		return mealsNd;
	}

	public void setMealsNd(int mealsNd) {
		this.mealsNd = mealsNd;
	}

	public int getMealNdInGoldTime() {
		return mealNdInGoldTime;
	}

	public void setMealNdInGoldTime(int mealNdInGoldTime) {
		this.mealNdInGoldTime = mealNdInGoldTime;
	}

	public int getIsSubtractMealInGoldTime() {
		return isSubtractMealInGoldTime;
	}

	public void setIsSubtractMealInGoldTime(int isSubtractMealInGoldTime) {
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

	public int getPenaltyIncrementMinutes() {
		return penaltyIncrementMinutes;
	}

	public void setPenaltyIncrementMinutes(int penaltyIncrementMinutes) {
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

	public int getIsPortalToPortal() {
		return isPortalToPortal;
	}

	public void setIsPortalToPortal(int isPortalToPortal) {
		this.isPortalToPortal = isPortalToPortal;
	}

	public int getIsIncludeTravelAM() {
		return isIncludeTravelAM;
	}

	public void setIsIncludeTravelAM(int isIncludeTravelAM) {
		this.isIncludeTravelAM = isIncludeTravelAM;
	}

	public int getIsIncludeTravelPM() {
		return isIncludeTravelPM;
	}

	public void setIsIncludeTravelPM(int isIncludeTravelPM) {
		this.isIncludeTravelPM = isIncludeTravelPM;
	}

	public int getIsIncludeMakeupAM() {
		return isIncludeMakeupAM;
	}

	public void setIsIncludeMakeupAM(int isIncludeMakeupAM) {
		this.isIncludeMakeupAM = isIncludeMakeupAM;
	}

	public int getIsIncludeMakeupPM() {
		return isIncludeMakeupPM;
	}

	public void setIsIncludeMakeupPM(int isIncludeMakeupPM) {
		this.isIncludeMakeupPM = isIncludeMakeupPM;
	}

	public List<HtgMpRuleDetail> getMealDetailList() {
		return mealDetailList;
	}

	public void setMealDetailList(List<HtgMpRuleDetail> mealDetailList) {
		this.mealDetailList = mealDetailList;
	}

}
