package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

public class MpRuleHeaderDto implements Serializable {

	private static final long serialVersionUID = 3696564948588812864L;

	private Integer mpRuleDetailId;
	private Integer mpRuleId;
	private String effectiveDate;
	private BigDecimal mealLengthMinimum;
	private BigDecimal mealLengthMaximum;
	private String only1MealWithinCode;
	private BigDecimal only1MealWithinAmount;
	private Integer maximumMealsWithPenalty;
	private String lastMealMinimumHoursCode;
	private BigDecimal lastMealMinimumHoursAmount;
	private BigDecimal lastMealTotalWorkMinimum;
	private Integer gracePeriod;
	private Integer gracePeriod2Diff;
	private Integer gracePeriod2;
	private Integer wrapGracePeriod;
	private Integer intervalMinutes;
	private Integer intervalMinutes2;
	private Integer meal2SameAsMeal1;
	private Integer allowFrenchHours;
	private Integer lastMealWalkingAllowed;
	private BigDecimal lastMealWalkingGracePeriod;
	private String payLastMealTimeCode;
	private Integer mealsNd;
	private Integer mealNdInGoldTime;
	private Integer subtractMealInGoldTime;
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
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private List<MpRuleHeaderDetailDto> mpRuleHeaderDetailDtoList;

	public Integer getMpRuleDetailId() {
		return mpRuleDetailId;
	}

	public void setMpRuleDetailId(Integer mpRuleDetailId) {
		this.mpRuleDetailId = mpRuleDetailId;
	}

	public Integer getMpRuleId() {
		return mpRuleId;
	}

	public void setMpRuleId(Integer mpRuleId) {
		this.mpRuleId = mpRuleId;
	}
	
	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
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

	public Integer getGracePeriod2Diff() {
		return gracePeriod2Diff;
	}

	public void setGracePeriod2Diff(Integer gracePeriod2Diff) {
		this.gracePeriod2Diff = gracePeriod2Diff;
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

	public Integer getMeal2SameAsMeal1() {
		return meal2SameAsMeal1;
	}

	public void setMeal2SameAsMeal1(Integer meal2SameAsMeal1) {
		this.meal2SameAsMeal1 = meal2SameAsMeal1;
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

	public Integer getSubtractMealInGoldTime() {
		return subtractMealInGoldTime;
	}

	public void setSubtractMealInGoldTime(Integer subtractMealInGoldTime) {
		this.subtractMealInGoldTime = subtractMealInGoldTime;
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

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public List<MpRuleHeaderDetailDto> getMpRuleHeaderDetailDtoList() {
		return mpRuleHeaderDetailDtoList;
	}

	public void setMpRuleHeaderDetailDtoList(
			List<MpRuleHeaderDetailDto> mpRuleHeaderDetailDtoList) {
		this.mpRuleHeaderDetailDtoList = mpRuleHeaderDetailDtoList;
	}

}
