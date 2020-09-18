package com.capspay.dto.setup;

import java.util.List;

import com.capspay.model.timecard.HtgTimecardLog;

public class HTGLogCommonVO {
	
	private List<HtgTimecardLog>  htgLogsList;
	
	private Long batchId;
	
	private Long timecardHeaderId;
	
	private Integer updatedUser;

	public List<HtgTimecardLog> getHtgLogsList() {
		return htgLogsList;
	}

	public void setHtgLogsList(List<HtgTimecardLog> htgLogsList) {
		this.htgLogsList = htgLogsList;
	}

	public Long getBatchId() {
		return batchId;
	}

	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getUpdatedUser() {
		return updatedUser;
	}

	public void setUpdatedUser(Integer updatedUser) {
		this.updatedUser = updatedUser;
	}
}
