package com.capspay.dto.combo;

import java.io.Serializable;

public class CostGroupComboDto implements Serializable {

	private static final long serialVersionUID = -6007967309530834149L;

	private Long costGroupid;
	private String costGroup;
	private String description;
	private String accountType;

	public Long getCostGroupid() {
		return costGroupid;
	}

	public void setCostGroupid(Long costGroupid) {
		this.costGroupid = costGroupid;
	}

	public String getCostGroup() {
		return costGroup;
	}

	public void setCostGroup(String costGroup) {
		this.costGroup = costGroup;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getAccountType() {
		return accountType;
	}

	public void setAccountType(String accountType) {
		this.accountType = accountType;
	}

}
