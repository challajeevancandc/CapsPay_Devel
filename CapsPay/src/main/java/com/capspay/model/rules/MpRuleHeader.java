package com.capspay.model.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Hg_Meal_Penalty_Detail")
public class MpRuleHeader implements Serializable {

	private static final long serialVersionUID = -1972055062840691687L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Meal_Penalty_Detail_Id")
	private Integer mpRuleDetailId;

	@Column(name = "Meal_Penalty_Id")
	private Integer mpRuleId;

	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Meal_Len_Min", precision = 9, scale = 2)
	private BigDecimal mealLengthMinimum;

	@Column(name = "Meal_Len_Max", precision = 9, scale = 2)
	private BigDecimal mealLengthMaximum;

	@Column(name = "Only_1_Meal_Within_Code")
	private String only1MealWithinCode;

	@Column(name = "Only_1_Meal_Within_Amt", precision = 9, scale = 2)
	private BigDecimal only1MealWithinAmount;

	@Column(name = "Max_Meals_With_Penalty")
	private Integer maximumMealsWithPenalty;

	@Column(name = "Last_Meal_Min_Hrs_Code")
	private String lastMealMinimumHoursCode;

	@Column(name = "Last_Meal_Min_Hrs_Amt", precision = 9, scale = 2)
	private BigDecimal lastMealMinimumHoursAmount;

	@Column(name = "Last_Meal_Total_Work_Min", precision = 9, scale = 2)
	private BigDecimal lastMealTotalWorkMinimum;

	@Column(name = "Grace_Period")
	private Integer gracePeriod;

	@Column(name = "Is_Grace_Period_2_Diff")
	private Integer gracePeriod2Diff;

	@Column(name = "Grace_Period_2")
	private Integer gracePeriod2;

	@Column(name = "Wrap_Grace_Period")
	private Integer wrapGracePeriod;

	@Column(name = "Interval_Mins")
	private Integer intervalMinutes;

	@Column(name = "Interval_Mins_2")
	private Integer intervalMinutes2;

	@Column(name = "Is_Meal_2_Same_As_Meal_1")
	private Integer meal2SameAsMeal1;

	@Column(name = "Is_Allow_French_Hours")
	private Integer allowFrenchHours;

	@Column(name = "Is_Last_Meal_Walking_Allowed")
	private Integer lastMealWalkingAllowed;

	@Column(name = "Last_Meal_Walking_Grace_Period", precision = 9, scale = 2)
	private BigDecimal lastMealWalkingGracePeriod;

	@Column(name = "Pay_Last_Meal_Time_Code")
	private String payLastMealTimeCode;

	@Column(name = "Is_Meals_Nd")
	private Integer mealsNd;

	@Column(name = "Is_Meal_Nd_In_Gold_Time")
	private Integer mealNdInGoldTime;

	@Column(name = "Is_Subtract_Meal_In_Gold_Time")
	private Integer subtractMealInGoldTime;

	@Column(name = "Mp_Buyout_Amt", precision = 9, scale = 2)
	private BigDecimal mpBuyoutAmount;

	@Column(name = "Penalty_Time_Min", precision = 9, scale = 2)
	private BigDecimal penaltyTimeMinimum;

	@Column(name = "Penalty_Time_Max", precision = 9, scale = 2)
	private BigDecimal penaltyTimeMaximum;

	@Column(name = "Penalty_Increment_Mins")
	private Integer penaltyIncrementMinutes;

	@Column(name = "Penalty_Meal_1_Rate", precision = 9, scale = 2)
	private BigDecimal penaltyMeal1Rate;

	@Column(name = "Penalty_Meal_1_Code")
	private String penaltyMeal1Code;

	@Column(name = "Ndb_Cutoff_Interval", precision = 4, scale = 2)
	private BigDecimal ndbCutoffInterval;

	@Column(name = "Is_Portal_To_Portal")
	private Integer portalToPortal;

	@Column(name = "Is_Incl_Travel_Am")
	private Integer includeTravelAM;

	@Column(name = "Is_Incl_Travel_Pm")
	private Integer includeTravelPM;

	@Column(name = "Is_Incl_Mkup_Am")
	private Integer includeMakeupAM;

	@Column(name = "Is_Incl_Mkup_Pm")
	private Integer includeMakeupPM;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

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

}
