package com.capspay.dto.inquiry;

import java.io.Serializable;
import java.math.BigDecimal;

public class PayrollHistoryEftInformationDto implements Serializable {

	private static final long serialVersionUID = 8517726727324806086L;

	private String accountNumber;
	private String routingNumber;
	private String accountType;
	private BigDecimal eftAmount;
	private String checkNumber;
	

	public String getAccountNumber() {
		return accountNumber;
	}

	public void setAccountNumber(String accountNumber) {
		this.accountNumber = accountNumber;
	}

	public String getRoutingNumber() {
		return routingNumber;
	}

	public void setRoutingNumber(String routingNumber) {
		this.routingNumber = routingNumber;
	}

	public String getAccountType() {
		return accountType;
	}

	public void setAccountType(String accountType) {
		this.accountType = accountType;
	}

	public BigDecimal getEftAmount() {
		return eftAmount;
	}

	public void setEftAmount(BigDecimal eftAmount) {
		this.eftAmount = eftAmount;
	}

	public String getCheckNumber() {
		return checkNumber;
	}

	public void setCheckNumber(String checkNumber) {
		this.checkNumber = checkNumber;
	}

}
