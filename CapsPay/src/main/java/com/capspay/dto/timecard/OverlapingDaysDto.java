package com.capspay.dto.timecard;

public class OverlapingDaysDto {
	
	private Long batchId;
	private int isAcrossProjects;
	
	
	public OverlapingDaysDto() {}
	
	public Long getBatchId() {
		return batchId;
	}
	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}
	public int getIsAcrossProjects() {
		return isAcrossProjects;
	}
	public void setIsAcrossProjects(int isAcrossProjects) {
		this.isAcrossProjects = isAcrossProjects;
	}
	
	

}
