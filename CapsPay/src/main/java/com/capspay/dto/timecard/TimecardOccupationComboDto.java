package com.capspay.dto.timecard;

import java.io.Serializable;

public class TimecardOccupationComboDto implements Serializable {
	
	private static final long serialVersionUID = 1L;
	
	private Integer occupationId;
	private String occupationCode;
	private String description;
	private Integer isHideDriveTime;
	
	public Integer getOccupationId() {
		return occupationId;
	}
	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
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
	public void setIsHideDriveTime(Integer isHideDriveTime) {
		this.isHideDriveTime = isHideDriveTime;
	}
	
}
