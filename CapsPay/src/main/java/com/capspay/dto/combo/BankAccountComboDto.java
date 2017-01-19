package com.capspay.dto.combo;

import java.io.Serializable;

public class BankAccountComboDto implements Serializable {

	private static final long serialVersionUID = -5288711425059623054L;

	private Integer bankAccountId;
	private String bankNumber;
	private String city;
	private String bankName;
	private String bankAccountNumber;
	private String bankRouteNumber;

	public Integer getBankAccountId() {
		return bankAccountId;
	}

	public void setBankAccountId(Integer bankAccountId) {
		this.bankAccountId = bankAccountId;
	}

	public String getBankNumber() {
		return bankNumber;
	}

	public void setBankNumber(String bankNumber) {
		this.bankNumber = bankNumber;
	}

	public String getCity() {
		return city;
	}

	public void setCity(String city) {
		this.city = city;
	}

	public String getBankName() {
		return bankName;
	}

	public void setBankName(String bankName) {
		this.bankName = bankName;
	}

	public String getBankAccountNumber() {
		return bankAccountNumber;
	}

	public void setBankAccountNumber(String bankAccountNumber) {
		this.bankAccountNumber = bankAccountNumber;
	}

	public String getBankRouteNumber() {
		return bankRouteNumber;
	}

	public void setBankRouteNumber(String bankRouteNumber) {
		this.bankRouteNumber = bankRouteNumber;
	}

}
