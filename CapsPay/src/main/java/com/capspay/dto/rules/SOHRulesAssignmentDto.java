package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class SOHRulesAssignmentDto implements Serializable {

	private static final long serialVersionUID = 2724178848781230084L;

	private Integer sohRuleAssignmentId;
	private Integer sohRuleId;
	private Integer contractId;
	private Integer contractUnionId;
	private Date effectiveDate;
	private Integer contractUnionScheduleId;
	private Integer contractUnionScheduleOccupationId;
	private String workState;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;

	private String ruleName;
	private Integer unionLocalId;
	private String unionId;
	private String scheduleName;
	private String occupationCode;
	public Integer getSohRuleAssignmentId() {
		return sohRuleAssignmentId;
	}
	public void setSohRuleAssignmentId(Integer sohRuleAssignmentId) {
		this.sohRuleAssignmentId = sohRuleAssignmentId;
	}
	public Integer getSohRuleId() {
		return sohRuleId;
	}
	public void setSohRuleId(Integer sohRuleId) {
		this.sohRuleId = sohRuleId;
	}
	public Integer getContractId() {
		return contractId;
	}
	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}
	public Integer getContractUnionId() {
		return contractUnionId;
	}
	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}
	public Date getEffectiveDate() {
		return effectiveDate;
	}
	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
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
	public String getWorkState() {
		return workState;
	}
	public void setWorkState(String workState) {
		this.workState = workState;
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
	public String getUserId() {
		return userId;
	}
	public void setUserId(String userId) {
		this.userId = userId;
	}
	public String getRuleName() {
		return ruleName;
	}
	public void setRuleName(String ruleName) {
		this.ruleName = ruleName;
	}
	public Integer getUnionLocalId() {
		return unionLocalId;
	}
	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}
	public String getUnionId() {
		return unionId;
	}
	public void setUnionId(String unionId) {
		this.unionId = unionId;
	}
	public String getScheduleName() {
		return scheduleName;
	}
	public void setScheduleName(String scheduleName) {
		this.scheduleName = scheduleName;
	}
	public String getOccupationCode() {
		return occupationCode;
	}
	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

}