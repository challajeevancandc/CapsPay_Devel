package com.capspay.dto.etc;

import java.io.Serializable;

public class EtcTimecardDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private String batchId;
	
	private String timecardHeaderId;
	
	private String isHideGross;
	
	private String cardType;

	public String getBatchId() {
		return batchId;
	}

	public void setBatchId(String batchId) {
		this.batchId = batchId;
	}

	public String getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(String timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public String getIsHideGross() {
		return isHideGross;
	}

	public void setIsHideGross(String isHideGross) {
		this.isHideGross = isHideGross;
	}

	public String getCardType() {
		return cardType;
	}

	public void setCardType(String cardType) {
		this.cardType = cardType;
	}
}
