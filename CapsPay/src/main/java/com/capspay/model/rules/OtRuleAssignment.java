package com.capspay.model.rules;

import javax.persistence.*;
import java.io.Serializable;
import java.util.Date;

/**
 * @author apuppala
 * 
 */
@Entity
@Table(name = "Hg_Ot_Rule_Assignment")
public class OtRuleAssignment implements Serializable {

	private static final long serialVersionUID = -1163330242889049604L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Ot_Rule_Assignment_Id")
	private Integer otRuleAssignmentId;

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

	@Column(name = "Contract_Type_Id")
	private Integer contractTypeId;

	@Column(name = "Holiday_Code")
	private String holidayCode;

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

	@Column(name = "Number_Of_Days_Worked")
	private Integer numberOfDaysWorked;

	@Column(name = "Day_Number")
	private String dayNumber;

	@Column(name = "Day_Of_Week")
	private String dayOfWeek;

	@Column(name = "Day_Type")
	private String dayType;

	@Column(name = "Work_Status_Desc")
	private String workStatusDescription;

	@Column(name = "Ot_Rule_Id")
	private Integer otRuleId;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Hourly_Pay_Rate")
	private String hourlyPayRate;

    @Column(name = "Is_111_Line_Producer_OT_Approved")
    private Integer is111LineProducerOtApproved;

	public Integer getOtRuleAssignmentId() {
		return otRuleAssignmentId;
	}

	public void setOtRuleAssignmentId(Integer otRuleAssignmentId) {
		this.otRuleAssignmentId = otRuleAssignmentId;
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

	public String getHolidayCode() {
		return holidayCode;
	}

	public void setHolidayCode(String holidayCode) {
		this.holidayCode = holidayCode;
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

	public Integer getNumberOfDaysWorked() {
		return numberOfDaysWorked;
	}

	public void setNumberOfDaysWorked(Integer numberOfDaysWorked) {
		this.numberOfDaysWorked = numberOfDaysWorked;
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

	public Integer getOtRuleId() {
		return otRuleId;
	}

	public void setOtRuleId(Integer otRuleId) {
		this.otRuleId = otRuleId;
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

	public String getHourlyPayRate() {
		return hourlyPayRate;
	}

	public void setHourlyPayRate(String hourlyPayRate) {
		this.hourlyPayRate = hourlyPayRate;
	}

    public Integer getIs111LineProducerOtApproved() {
        return is111LineProducerOtApproved;
    }

    public void setIs111LineProducerOtApproved(Integer is111LineProducerOtApproved) {
        this.is111LineProducerOtApproved = is111LineProducerOtApproved;
    }
}
