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
@Table(name = "hg_meal_penalty_assignment")
public class MPRuleAssignment implements Serializable {

	private static final long serialVersionUID = 2192062673849205885L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idmeal_penalty_assignment")
	private Long mealPenaltyAssignmentId;
	
	@Column(name = "idContract")
	private Long contractId;
	
	@Column(name = "effective_date")
	private Date effectiveDate;
	
	@Column(name = "idUnionContract")
	private Long contractUnionId;
	
	@Column(name = "idSchedule")
	private Long contractUnionScheduleId;
	
	@Column(name = "idScheduleOccupation")
	private Long contractUnionScheduleOccupationId;
	
	/*@Column(name = "idUnion_jurisdiction")
	private Long hireLocationId;*/
	
	@Column(name = "contract_type")
	private String contractType;
	
	@Column(name = "work_zone")
	private String workZone;
	
	@Column(name = "work_state")
	private String workState;
	
	@Column(name = "prod")
	private String prod;
	
	@Column(name = "budget")
	private String budget;
	
	@Column(name = "project_category")
	private String projectCategory;
	
	@Column(name = "project_special_rule")
	private String projectSpecialRule;
	
	@Column(name = "idMeal_penalty")
	private Long mpRuleId;
	
	@Column(name = "Deleted")
	private int deleted;
	
	@Column(name = "update_count")
	private int updateCount;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();
	
	@Column(name = "update_user")
	private Long updateUser;

	public Long getMealPenaltyAssignmentId() {
		return mealPenaltyAssignmentId;
	}

	public void setMealPenaltyAssignmentId(Long mealPenaltyAssignmentId) {
		if(mealPenaltyAssignmentId == null){
			this.mealPenaltyAssignmentId = 0L;
		}else{
			this.mealPenaltyAssignmentId = mealPenaltyAssignmentId;
		}
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Long getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Long contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Long getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Long contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public Long getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(
			Long contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	/*public Long getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Long hireLocationId) {
		this.hireLocationId = hireLocationId;
	}*/

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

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

	public String getBudget() {
		return budget;
	}

	public void setBudget(String budget) {
		this.budget = budget;
	}

	public String getProjectCategory() {
		return projectCategory;
	}

	public void setProjectCategory(String projectCategory) {
		this.projectCategory = projectCategory;
	}

	public String getProjectSpecialRule() {
		return projectSpecialRule;
	}

	public void setProjectSpecialRule(String projectSpecialRule) {
		this.projectSpecialRule = projectSpecialRule;
	}

	public Long getMpRuleId() {
		return mpRuleId;
	}

	public void setMpRuleId(Long mpRuleId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	
	
	
	
	

}
