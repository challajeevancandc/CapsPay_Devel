package com.capspay.dto.common;

import java.util.ArrayList;
import java.util.List;

public class CalculateTimecardDto {
	private String source;
	private Integer updateUser;
	private Long batchId;
	List<ComputeTimecardDto> computeTimecards = new ArrayList<ComputeTimecardDto>();
	
	public String getSource() {
		return source;
	}
	public void setSource(String source) {
		this.source = source;
	}
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	public Long getBatchId() {
		return batchId;
	}
	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}
	public List<ComputeTimecardDto> getComputeTimecards() {
		return computeTimecards;
	}
	public void setComputeTimecards(List<ComputeTimecardDto> computeTimecards) {
		this.computeTimecards = computeTimecards;
	}
}
