package com.capspay.dto.common;

public class ComputeTimecardDto {
	private Long timecardHeaderId;
	private Integer isCompute;
	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}
	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}
	public Integer getIsCompute() {
		return isCompute;
	}
	public void setIsCompute(Integer isCompute) {
		this.isCompute = isCompute;
	}
}
