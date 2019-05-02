package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class WorkStatusDto implements Serializable {

	private static final long serialVersionUID = 3878594319220171726L;

	private Integer workStatusId;
	private String contractType;
	private Integer contractTypeId;
	private Integer unionLocalId;
	private String workStatus;
	private String workStatusDescription;
	private String workStatusOrder;
	private Integer isHideFromInternalUsers;
	private Integer isHideFromExternalUsers;
	private Integer isShowPensionGross;
	private Integer isShowPensionUnits;
	private Integer isDisallowInOutTimes;
	
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;

	public Integer getWorkStatusId() {
		return workStatusId;
	}

	public void setWorkStatusId(Integer workStatusId) {
		this.workStatusId = workStatusId;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public Integer getContractTypeId() {
		return contractTypeId;
	}

	public void setContractTypeId(Integer contractTypeId) {
		this.contractTypeId = contractTypeId;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public String getWorkStatus() {
		return workStatus;
	}

	public void setWorkStatus(String workStatus) {
		this.workStatus = workStatus;
	}

	public String getWorkStatusDescription() {
		return workStatusDescription;
	}

	public void setWorkStatusDescription(String workStatusDescription) {
		this.workStatusDescription = workStatusDescription;
	}

	public String getWorkStatusOrder() {
		return workStatusOrder;
	}

	public void setWorkStatusOrder(String workStatusOrder) {
		this.workStatusOrder = workStatusOrder;
	}

	public Integer getIsHideFromInternalUsers() {
		return isHideFromInternalUsers;
	}

	public void setIsHideFromInternalUsers(Integer isHideFromInternalUsers) {
		this.isHideFromInternalUsers = isHideFromInternalUsers;
	}

	public Integer getIsHideFromExternalUsers() {
		return isHideFromExternalUsers;
	}

	public void setIsHideFromExternalUsers(Integer isHideFromExternalUsers) {
		this.isHideFromExternalUsers = isHideFromExternalUsers;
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

	public Integer getIsShowPensionGross() {
		return isShowPensionGross;
	}

	public void setIsShowPensionGross(Integer isShowPensionGross) {
		this.isShowPensionGross = isShowPensionGross;
	}

	public Integer getIsShowPensionUnits() {
		return isShowPensionUnits;
	}

	public void setIsShowPensionUnits(Integer isShowPensionUnits) {
		this.isShowPensionUnits = isShowPensionUnits;
	}

	public Integer getIsDisallowInOutTimes() {
		return isDisallowInOutTimes;
	}

	public void setIsDisallowInOutTimes(Integer isDisallowInOutTimes) {
		this.isDisallowInOutTimes = isDisallowInOutTimes;
	}

}
