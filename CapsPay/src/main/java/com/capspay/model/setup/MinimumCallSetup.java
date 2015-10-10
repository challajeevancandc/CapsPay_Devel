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
@Table(name = "hg_min_call_assignment")
public class MinimumCallSetup implements Serializable {

	private static final long serialVersionUID = -6470610749234748043L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idhg_min_call_assignment")
	private Long hgMinCallAssignmentId;

	@Column(name = "idContract")
	private Long contractId;

	@Column(name = "day_type")
	private String dayType;

	@Column(name = "day_number")
	private String dayNumber;

	@Column(name = "day_of_week")
	private String dayOfWeek;

	@Column(name = "idUnionContract")
	private Long unionContractId;

	@Column(name = "idSchedule")
	private Long contractUnionScheduleId;

	@Column(name = "idScheduleOccupation")
	private Long contractUnionScheduleOccupationId;

	@Column(name = "idUnion_jurisdiction")
	private Long unionJurisdictionId;

	@Column(name = "contract_type")
	private String contractType;

	@Column(name = "work_zone")
	private String workZone;

	@Column(name = "prod")
	private String prod;

	@Column(name = "budget")
	private String budget;

	@Column(name = "project_category")
	private String projectCategory;

	@Column(name = "project_special_rule")
	private String projectSpecialRule;

	@Column(name = "number_of_days_worked")
	private Integer numberOfDaysWorked;

	@Column(name = "min_call_hours", precision = 9, scale = 2)
	private BigDecimal minimumCallHours;

	@Column(name = "rpv_min_call_hours", precision = 9, scale = 2)
	private BigDecimal rpvMinimumCallHours;

	@Column(name = "rpv_min_call_mult")
	private Integer rpvMinimumCallMult;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	public Long getHgMinCallAssignmentId() {
		return hgMinCallAssignmentId;
	}

	public void setHgMinCallAssignmentId(Long hgMinCallAssignmentId) {
		this.hgMinCallAssignmentId = hgMinCallAssignmentId;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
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

	public Long getUnionContractId() {
		return unionContractId;
	}

	public void setUnionContractId(Long unionContractId) {
		this.unionContractId = unionContractId;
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

	public Long getUnionJurisdictionId() {
		return unionJurisdictionId;
	}

	public void setUnionJurisdictionId(Long unionJurisdictionId) {
		this.unionJurisdictionId = unionJurisdictionId;
	}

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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
