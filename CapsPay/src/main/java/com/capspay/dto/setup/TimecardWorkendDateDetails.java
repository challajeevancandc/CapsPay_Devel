/**
 * 
 */
package com.capspay.dto.setup;

/**
 * @author vyella
 *
 */
public class TimecardWorkendDateDetails {
	
	private String workEndDate;
	
	private Long timcardHeaderId;

	/**
	 * @return the workEndDate
	 */
	public String getWorkEndDate() {
		return workEndDate;
	}

	/**
	 * @param workEndDate the workEndDate to set
	 */
	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}

	/**
	 * @return the timcardHeaderId
	 */
	public Long getTimcardHeaderId() {
		return timcardHeaderId;
	}

	/**
	 * @param timcardHeaderId the timcardHeaderId to set
	 */
	public void setTimcardHeaderId(Long timcardHeaderId) {
		this.timcardHeaderId = timcardHeaderId;
	}

}
