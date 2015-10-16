package com.capspay.model.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

import javax.persistence.CascadeType;
import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.OneToMany;
import javax.persistence.Table;

@Entity
@Table(name = "hg_meal_penalty_detail")
public class MpRuleHeader implements Serializable {

	private static final long serialVersionUID = -1972055062840691687L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idMeal_penalty_detail")
	private Long mpRuleDetailId;

	@Column(name = "idMeal_penalty")
	private Long mpRuleId;

	@Column(name = "effective_date")
	private Date effectiveDate;

	@Column(name = "meal_len_min", precision = 9, scale = 2)
	private BigDecimal mealLengthMinimum;

	@Column(name = "meal_len_max", precision = 9, scale = 2)
	private BigDecimal mealLengthMaximum;

	@Column(name = "only_1_meal_within_code")
	private String only1MealWithinCode;

	@Column(name = "only_1_meal_within_amt", precision = 9, scale = 2)
	private BigDecimal only1MealWithinAmount;

	@Column(name = "max_meals_with_penalty")
	private Integer maximumMealsWithPenalty;

	@Column(name = "last_meal_min_hrs_code")
	private String lastMealMinimumHoursCode;

	@Column(name = "last_meal_min_hrs_amt", precision = 9, scale = 2)
	private BigDecimal lastMealMinimumHoursAmount;

	@Column(name = "last_meal_total_work_min", precision = 9, scale = 2)
	private BigDecimal lastMealTotalWorkMinimum;

	@Column(name = "grace_period")
	private Integer gracePeriod;

	@Column(name = "grace_period_2_diff")
	private Integer gracePeriod2Diff;

	@Column(name = "grace_period_2")
	private Integer gracePeriod2;

	@Column(name = "wrap_grace_period")
	private Integer wrapGracePeriod;

	@Column(name = "interval_mins")
	private Integer intervalMinutes;

	@Column(name = "interval_mins_2")
	private Integer intervalMinutes2;

	@Column(name = "meal_2_same_as_meal_1")
	private Integer meal2SameAsMeal1;

	@Column(name = "allow_french_hours")
	private Integer allowFrenchHours;

	@Column(name = "last_meal_walking_allowed")
	private Integer lastMealWalkingAllowed;

	@Column(name = "last_meal_walking_grace_period", precision = 9, scale = 2)
	private BigDecimal lastMealWalkingGracePeriod;

	@Column(name = "pay_last_meal_time_code")
	private String payLastMealTimeCode;

	@Column(name = "meals_ND")
	private Integer mealsNd;

	@Column(name = "meal_ND_in_gold_time")
	private Integer mealNdInGoldTime;

	@Column(name = "subtract_meal_in_gold_time")
	private Integer subtractMealInGoldTime;

	@Column(name = "MP_buyout_amt", precision = 9, scale = 2)
	private BigDecimal mpBuyoutAmount;

	@Column(name = "penalty_time_min", precision = 9, scale = 2)
	private BigDecimal penaltyTimeMinimum;

	@Column(name = "penalty_time_max", precision = 9, scale = 2)
	private BigDecimal penaltyTimeMaximum;

	@Column(name = "penalty_increment_mins")
	private Integer penaltyIncrementMinutes;

	@Column(name = "penalty_meal_1_rate", precision = 9, scale = 2)
	private BigDecimal penaltyMeal1Rate;

	@Column(name = "penalty_meal_1_code")
	private String penaltyMeal1Code;

	@Column(name = "ndb_cutoff_interval", precision = 4, scale = 2)
	private BigDecimal ndbCutoffInterval;

	@Column(name = "portal_to_portal")
	private Integer portalToPortal;

	@Column(name = "incl_travel_AM")
	private Integer includeTravelAM;

	@Column(name = "incl_travel_PM")
	private Integer includeTravelPM;

	@Column(name = "incl_mkup_AM")
	private Integer includeMakeupAM;

	@Column(name = "incl_mkup_PM")
	private Integer includeMakeupPM;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;
	
	@OneToMany(orphanRemoval = true, fetch = FetchType.LAZY, cascade = CascadeType.PERSIST)
	@JoinColumn(name="mpRuleDetailId")
	List<MpRuleHeaderDetail> mpRuleHeaderDetailList;


	public Long getMpRuleDetailId() {
		return mpRuleDetailId;
	}

	public void setMpRuleDetailId(Long mpRuleDetailId) {
		this.mpRuleDetailId = mpRuleDetailId;
	}

	public Long getMpRuleId() {
		return mpRuleId;
	}

	public void setMpRuleId(Long mpRuleId) {
		this.mpRuleId = mpRuleId;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public List<MpRuleHeaderDetail> getMpRuleHeaderDetailList() {
		return mpRuleHeaderDetailList;
	}

	public void setMpRuleHeaderDetailList(List<MpRuleHeaderDetail> mpRuleHeaderDetailList) {
		this.mpRuleHeaderDetailList = mpRuleHeaderDetailList;
	}

}
