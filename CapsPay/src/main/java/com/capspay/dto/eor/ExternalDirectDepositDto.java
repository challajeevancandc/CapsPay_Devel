package com.capspay.dto.eor;

import java.util.List;

public class ExternalDirectDepositDto {
	
	private Integer isDirectDepositActive;
	private List<EorEmployeeDirectDepositDto> directDeposits;

	public Integer getIsDirectDepositActive() {
		return isDirectDepositActive;
	}

	public void setIsDirectDepositActive(Integer isDirectDepositActive) {
		this.isDirectDepositActive = isDirectDepositActive;
	}

	public List<EorEmployeeDirectDepositDto> getDirectDeposits() {
		return directDeposits;
	}

	public void setDirectDeposits(List<EorEmployeeDirectDepositDto> directDeposits) {
		this.directDeposits = directDeposits;
	}
	
}
