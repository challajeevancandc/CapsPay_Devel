package com.capspay.dto.combo;

import java.io.Serializable;

public class TCWorkStatusComboDto implements Serializable {

	private static final long serialVersionUID = -3831230789659102050L;

	private Integer workStatusId;
	private String workStatus;
	private String workStatusDescription;
	private Integer WorkStatusOrder;
	private Integer isShowPensionGross;
	private Integer isShowPensionUnits;
	private Integer isDisallowInOutTimes;
	
	public Integer getWorkStatusId() {
		return workStatusId;
	}

	public void setWorkStatusId(Integer workStatusId) {
		this.workStatusId = workStatusId;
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

	public Integer getWorkStatusOrder() {
		return WorkStatusOrder;
	}

	public void setWorkStatusOrder(Integer workStatusOrder) {
		WorkStatusOrder = workStatusOrder;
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
