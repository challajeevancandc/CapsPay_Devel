package com.capspay.dto.timecard;

import java.io.Serializable;

public class TimecardOccupationComboDto implements Serializable {
	
	private static final long serialVersionUID = 1L;
	
	private Integer contractUnionScheduleOccupationId;
	private String occupationCode;
	private String description;
	private String jobTitle;
	private Integer isHideDriveTime;
	
	
	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}
	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}
	public String getOccupationCode() {
		return occupationCode;
	}
	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}
	public String getDescription() {
		return description;
	}
	public void setDescription(String description) {
		this.description = description;
	}
	public Integer getIsHideDriveTime() {
		return isHideDriveTime;
	}
	
	public String getJobTitle() {
		return jobTitle;
	}
	public void setJobTitle(String jobTitle) {
		this.jobTitle = jobTitle;
	}
	public void setIsHideDriveTime(Integer isHideDriveTime) {
		this.isHideDriveTime = isHideDriveTime;
	}
	
}
