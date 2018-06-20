package com.capspay.dto.combo;

import java.io.Serializable;

public class UnionComboDto implements Serializable {

	private static final long serialVersionUID = -2530497879448522980L;

	private Integer unionLocalId;
	private String unionId;
	private String description;
	private String parentUnion;
	private Integer contractId;
	private Integer contractUnionId;
	private Integer scheduleId;
	//extra property for timecard screen
	private Integer isNonUnion;
	private Integer isAllowOtPremium;
	private Integer isHideDriveTime;
	private Integer isHideUnpaidTravel;
	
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

	public String getDescription() {
		return unionId+" -> "+description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getParentUnion() {
		return parentUnion;
	}

	public void setParentUnion(String parentUnion) {
		this.parentUnion = parentUnion;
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

	public Integer getScheduleId() {
		return scheduleId;
	}

	public void setScheduleId(Integer scheduleId) {
		this.scheduleId = scheduleId;
	}

	public Integer getIsNonUnion() {
		return isNonUnion;
	}

	public void setIsNonUnion(Integer isNonUnion) {
		this.isNonUnion = isNonUnion;
	}

	public Integer getIsAllowOtPremium() {
		return isAllowOtPremium;
	}

	public void setIsAllowOtPremium(Integer isAllowOtPremium) {
		this.isAllowOtPremium = isAllowOtPremium;
	}

	public Integer getIsHideDriveTime() {
		return isHideDriveTime;
	}

	public void setIsHideDriveTime(Integer isHideDriveTime) {
		this.isHideDriveTime = isHideDriveTime;
	}

	public Integer getIsHideUnpaidTravel() {
		return isHideUnpaidTravel;
	}

	public void setIsHideUnpaidTravel(Integer isHideUnpaidTravel) {
		this.isHideUnpaidTravel = isHideUnpaidTravel;
	}	

}