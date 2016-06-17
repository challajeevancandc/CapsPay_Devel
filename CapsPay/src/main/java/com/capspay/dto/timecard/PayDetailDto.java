package com.capspay.dto.timecard;

import java.io.Serializable;

public class PayDetailDto implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private String payDetails;
	
	private String amount;
	
	private String account;
	
	public String getPayDetails() {
		return payDetails;
	}
	public void setPayDetails(String payDetails) {
		this.payDetails = payDetails;
	}
	public String getAmount() {
		return amount;
	}
	public void setAmount(String amount) {
		this.amount = amount;
	}
	public String getAccount() {
		return account;
	}
	public void setAccount(String account) {
		this.account = account;
	}
	
	

}
