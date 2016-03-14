package com.capspay.dto.eor;

import java.io.Serializable;

public class EorEmployeeDeleteResultDto implements Serializable {

	private static final long serialVersionUID = 4987331055703579842L;
	
	private Boolean hasExistingTimeCards;
	private Boolean deleted;
	private String message;

	public Boolean getHasExistingTimeCards() {
		return hasExistingTimeCards;
	}

	public void setHasExistingTimeCards(Boolean hasExistingTimeCards) {
		this.hasExistingTimeCards = hasExistingTimeCards;
	}

	public Boolean getDeleted() {
		return deleted;
	}

	public void setDeleted(Boolean deleted) {
		this.deleted = deleted;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

}