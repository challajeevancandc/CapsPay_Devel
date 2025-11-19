package com.capspay.model.setup;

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
@Table(name = "Hg_Min_Call_Assignment")
public class MinimumCallSetup implements Serializable {

	private static final long serialVersionUID = -6470610749234748043L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Hg_Min_Call_Assignment_Id")
	private Integer minimumCallSetupId;

	@Column(name = "Contract_Id")
	private Integer contractId;

	@Column(name = "Day_Type")
	private String dayType;

	@Column(name = "Day_Number")
	private String dayNumber;

	@Column(name = "Day_Of_Week")
	private String dayOfWeek;

	@Column(name = "Union_Contract_Id")
	private Integer contractUnionId;

	@Column(name = "Schedule_Id")
	private Integer contractUnionScheduleId;

	@Column(name = "Schedule_Occupation_Id")
	private Integer contractUnionScheduleOccupationId;

	@Column(name = "Contract_Type_Id")
	private Integer contractTypeId;

	@Column(name = "Work_Zone")
	private String workZone;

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

	@Column(name = "Min_Call_Hours", precision = 9, scale = 2)
	private BigDecimal minimumCallHours;

	@Column(name = "Rpv_Min_Call_Hours", precision = 9, scale = 2)
	private BigDecimal rpvMinimumCallHours;

	@Column(name = "Rpv_Min_Call_Mult")
	private Integer rpvMinimumCallMult;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

    @Column(name = "Work_Hours_More_Than", precision = 9, scale = 2)
    private BigDecimal workHoursMoreThan;

    @Column(name = "Min_Call", precision = 9, scale = 2)
    private BigDecimal minCall;

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public String getDayType() {
		return dayType;
	}

	public void setDayType(String dayType) {
		this.dayType = dayType;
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

	public BigDecimal getRpvMinimumCallHours() {
		return rpvMinimumCallHours;
	}

	public void setRpvMinimumCallHours(BigDecimal rpvMinimumCallHours) {
		this.rpvMinimumCallHours = rpvMinimumCallHours;
	}

	public Integer getRpvMinimumCallMult() {
		return rpvMinimumCallMult;
	}

	public void setRpvMinimumCallMult(Integer rpvMinimumCallMult) {
		this.rpvMinimumCallMult = rpvMinimumCallMult;
	}

	public String getWorkZone() {
		return workZone;
	}

	public void setWorkZone(String workZone) {
		this.workZone = workZone;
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

	public BigDecimal getMinimumCallHours() {
		return minimumCallHours;
	}

	public void setMinimumCallHours(BigDecimal minimumCallHours) {
		this.minimumCallHours = minimumCallHours;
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

	public Integer getMinimumCallSetupId() {
		return minimumCallSetupId;
	}

	public void setMinimumCallSetupId(Integer minimumCallSetupId) {
		this.minimumCallSetupId = minimumCallSetupId;
	}

    public BigDecimal getWorkHoursMoreThan() {
        return workHoursMoreThan;
    }

    public void setWorkHoursMoreThan(BigDecimal workHoursMoreThan) {
        this.workHoursMoreThan = workHoursMoreThan;
    }

    public BigDecimal getMinCall() {
        return minCall;
    }

    public void setMinCall(BigDecimal minCall) {
        this.minCall = minCall;
    }
}
