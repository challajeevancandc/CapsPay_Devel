package com.capspay.model.rules;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;


/**
 * @author apuppala
 *
 */

@Entity
@Table(name = "Hg_Meal_Penalty_Assignment")
public class MPRuleAssignment implements Serializable {

	private static final long serialVersionUID = 2192062673849205885L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Meal_Penalty_Assignment_Id")
	private Integer mealPenaltyAssignmentId;
	
	@Column(name = "Contract_Id")
	private Integer contractId;
	
	@Column(name = "Effective_Date")
	private Date effectiveDate;
	
	@Column(name = "Union_Contract_Id")
	private Integer contractUnionId;
	
	@Column(name = "Schedule_Id")
	private Integer contractUnionScheduleId;
	
	@Column(name = "Schedule_Occupation_Id")
	private Integer contractUnionScheduleOccupationId;
	
	/*@Column(name = "idUnion_jurisdiction")
	private Integer hireLocationId;*/
	
	@Column(name = "Contract_Type_Id")
	private Integer contractTypeId;
	
	@Column(name = "Work_Zone")
	private String workZone;
	
	@Column(name = "Work_State")
	private String workState;
	
	@Column(name = "Is_Prod")
	private String prod;
	
	@Column(name = "Budget_Type_Id")
	private Integer budgetTypeId;
	
	@Column(name = "Project_Category_Id")
	private Integer projectCategoryId;
	
	@Column(name = "Project_Special_Rule_Id")
	private Integer projectSpecialRuleId;
	
	@Column(name = "Meal_Penalty_Id")
	private Integer mpRuleId;
	
	@Column(name = "Is_Deleted")
	private int deleted;
	
	@Column(name = "Update_Count")
	private int updateCount;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Day_Number")
	private String dayNumber;

	@Column(name = "Day_Of_Week")
	private String dayOfWeek;

	@Column(name = "Unworked_Day_Type")
	private String dayType;

	@Column(name = "Work_Status_Desc")
	private String workStatusDescription;


	public Integer getMealPenaltyAssignmentId() {
		return mealPenaltyAssignmentId;
	}

	public void setMealPenaltyAssignmentId(Integer mealPenaltyAssignmentId) {
		this.mealPenaltyAssignmentId = mealPenaltyAssignmentId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Integer getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	/*public Integer getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Integer hireLocationId) {
		this.hireLocationId = hireLocationId;
	}*/

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public String getProd() {
		return prod;
	}

	public void setProd(String prod) {
		this.prod = prod;
	}


	public Integer getMpRuleId() {
		return mpRuleId;
	}

	public void setMpRuleId(Integer mpRuleId) {
		this.mpRuleId = mpRuleId;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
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

	public Integer getContractTypeId() {
		return contractTypeId;
	}

	public void setContractTypeId(Integer contractTypeId) {
		this.contractTypeId = contractTypeId;
	}

	public Integer getBudgetTypeId() {
		return budgetTypeId;
	}

	public void setBudgetTypeId(Integer budgetTypeId) {
		this.budgetTypeId = budgetTypeId;
	}

	public Integer getProjectCategoryId() {
		return projectCategoryId;
	}

	public void setProjectCategoryId(Integer projectCategoryId) {
		this.projectCategoryId = projectCategoryId;
	}

	public Integer getProjectSpecialRuleId() {
		return projectSpecialRuleId;
	}

	public void setProjectSpecialRuleId(Integer projectSpecialRuleId) {
		this.projectSpecialRuleId = projectSpecialRuleId;
	}

	public String getDayNumber() {
		return dayNumber;
	}

	public void setDayNumber(String dayNumber) {
		this.dayNumber = dayNumber;
	}

	public String getDayOfWeek() {
		return dayOfWeek;
	}

	public void setDayOfWeek(String dayOfWeek) {
		this.dayOfWeek = dayOfWeek;
	}

	public String getDayType() {
		return dayType;
	}

	public void setDayType(String dayType) {
		this.dayType = dayType;
	}

	public String getWorkStatusDescription() {
		return workStatusDescription;
	}

	public void setWorkStatusDescription(String workStatusDescription) {
		this.workStatusDescription = workStatusDescription;
	}
}
