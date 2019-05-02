package com.capspay.model.system;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

/**
 * 
 * @author svangara
 * 
 */

@Entity
@Table(name = "Su_Work_Status")
public class WorkStatus implements Serializable {

	private static final long serialVersionUID = -8682682514627003566L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Work_Status_Id")
	private Integer workStatusId;

	@Column(name = "Contract_Type_Id")
	private Integer contractTypeId;

	@Column(name = "Union_Local_Id")
	private Integer unionLocalId;

	@Column(name = "Work_Status")
	private String workStatus;

	@Column(name = "Work_Status_Desc")
	private String workStatusDescription;

	@Column(name = "Work_Status_Order")
	private String workStatusOrder;

	@Column(name = "Is_Hide_From_Internal_Users")
	private Integer isHideFromInternalUsers;
	
	@Column(name = "Is_Hide_From_External_Users")
	private Integer isHideFromExternalUsers;
	
	@Column(name = "Is_Show_Pension_Gross")
	private Integer isShowPensionGross;
	
	@Column(name = "Is_Show_Pension_Units")
	private Integer isShowPensionUnits;
	
	@Column(name = "Is_Disallow_InOut_Times")
	private Integer isDisallowInOutTimes;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getWorkStatusId() {
		return workStatusId;
	}

	public void setWorkStatusId(Integer workStatusId) {
		this.workStatusId = workStatusId;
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
