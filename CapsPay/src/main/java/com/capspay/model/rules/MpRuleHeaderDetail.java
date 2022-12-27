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
@Table(name = "Hg_Meal_Penalty_Meal")
public class MpRuleHeaderDetail implements Serializable {

	private static final long serialVersionUID = 6518951914013218270L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Meal_Penalty_Meal_Id")
	private Integer mpRuleMealId;

	@Column(name = "Meal_Penalty_Detail_Id")
	private Integer mpRuleDetailId;

	@Column(name = "Meal_Number")
	private Integer mealNumber;

	@Column(name = "Meal_Intervals")
	private Integer mealIntervals;

	@Column(name = "Meal_Interval_1_Code")
	private String mealInterval1Code;

	@Column(name = "Meal_Interval_1_Amt", precision = 9, scale = 2)
	private BigDecimal mealInterval1Amount;

	@Column(name = "Is_Meal_Interval_1_Pay_Hour")
	private Integer mealInterval1PayHour;

	@Column(name = "Meal_Interval_2_Code")
	private String mealInterval2Code;

	@Column(name = "Meal_Interval_2_Amt", precision = 9, scale = 2)
	private BigDecimal mealInterval2Amount;

	@Column(name = "Is_Meal_Interval_2_Pay_Hour")
	private Integer mealInterval2PayHour;

	@Column(name = "Meal_Interval_3_Code")
	private String mealInterval3Code;

	@Column(name = "Meal_Interval_3_Amt", precision = 9, scale = 2)
	private BigDecimal mealInterval3Amount;

	@Column(name = "Is_Meal_Interval_3_Pay_Hour")
	private Integer mealInterval3PayHour;

	@Column(name = "Meal_Interval_4_Code")
	private String mealInterval4Code;

	@Column(name = "Meal_Interval_4_Amt", precision = 9, scale = 2)
	private BigDecimal mealInterval4Amount;

	@Column(name = "Is_Meal_Interval_4_Pay_Hour")
	private Integer mealInterval4PayHour;

	@Column(name = "Meal_Interval_5_Code")
	private String mealInterval5Code;

	@Column(name = "Meal_Interval_5_Amt", precision = 9, scale = 2)
	private BigDecimal mealInterval5Amount;

	@Column(name = "Is_Meal_Interval_5_Pay_Hour")
	private Integer mealInterval5PayHour;

	@Column(name = "Meal_Interval_X_Max")
	private Integer mealIntervalXMaximum;

	@Column(name = "Meal_Elapsed_Min", precision = 9, scale = 2)
	private BigDecimal mealElapsedMinimum;

	@Column(name = "Meal_Elapsed_Max", precision = 9, scale = 2)
	private BigDecimal mealElapsedMaximum;

	@Column(name = "Meal_Late_Flat", precision = 9, scale = 2)
	private BigDecimal mealLateFlat;

	@Column(name = "Meal_Missed_Flat", precision = 9, scale = 2)
	private BigDecimal mealMissedFlat;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Is_Weekly_Meal")
	private Integer isWeeklyMeal;
	
	@Column(name = "MP_Elapsed_Min")
	private BigDecimal elapsedMinMPs;
	
	@Column(name = "MP_Elapsed_Max")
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

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getIsWeeklyMeal() {
		return isWeeklyMeal;
	}

	public void setIsWeeklyMeal(Integer isWeeklyMeal) {
		this.isWeeklyMeal = isWeeklyMeal;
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
