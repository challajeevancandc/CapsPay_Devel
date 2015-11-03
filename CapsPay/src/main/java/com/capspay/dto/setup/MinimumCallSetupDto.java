package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class MinimumCallSetupDto implements Serializable {

	private static final long serialVersionUID = 4274533111796656670L;
	
	private Long hgMinCallAssignmentId;
	private Long contractId;
	private String dayType;
	private String dayNumber;
	private String dayOfWeek;
	private Long unionContractId;
	private String unionId;
	private Long contractUnionScheduleId;
	private String scheduleCode;
	private Long contractUnionScheduleOccupationId;
	private String occupationCode;
//	private Long unionJurisdictionId;
//	private String contractType;
	private String workZone;
	private String prod;
	private String budget;
	private String projectCategory;
	private String projectSpecialRule;
	private Integer numberOfDaysWorked;
	private BigDecimal minimumCallHours;
	private BigDecimal rpvMinimumCallHours;
	private Integer rpvMinimumCallMult;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime = new Date();
	private Long updateUser;
	private String scheduleName;
	private String userId;
	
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
	public String getUnionId() {
		return unionId;
	}
	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}
	public Long getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}
	public void setContractUnionScheduleId(Long contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}
	public String getScheduleCode() {
		return scheduleCode;
	}
	public void setScheduleCode(String scheduleCode) {
		this.scheduleCode = scheduleCode;
	}
	public Long getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}
	public void setContractUnionScheduleOccupationId(Long contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}
	public String getOccupationCode() {
		return occupationCode;
	}
	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}
	/*public String getContractType() {
		return contractType;
	}
	public void setContractType(String contractType) {
		this.contractType = contractType;
	}*/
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
	/*public Long getUnionJurisdictionId() {
		return unionJurisdictionId;
	}
	public void setUnionJurisdictionId(Long unionJurisdictionId) {
		this.unionJurisdictionId = unionJurisdictionId;
	}*/
	public String getScheduleName() {
		return scheduleName;
	}
	public void setScheduleName(String scheduleName) {
		this.scheduleName = scheduleName;
	}
	public String getUserId() {
		return userId;
	}
	public void setUserId(String userId) {
		this.userId = userId;
	}
	
}
