package com.capspay.dto.combo;

import java.io.Serializable;

public class CostGroupComboDto implements Serializable {

	private static final long serialVersionUID = -6007967309530834149L;

	private Long costGroupid;
	private String costGroup;
	private String costGroupDescription;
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

	public String getAccountType() {
		return accountType;
	}

	public void setAccountType(String accountType) {
		this.accountType = accountType;
	}

	public String getCostGroupDescription() {
		return costGroupDescription;
	}

	public void setCostGroupDescription(String costGroupDescription) {
		this.costGroupDescription = costGroupDescription;
	}

}
