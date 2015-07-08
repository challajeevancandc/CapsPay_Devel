package com.capspay.dto.combo;

import java.io.Serializable;

public class CostGroupComboDto implements Serializable {

	private static final long serialVersionUID = -6007967309530834149L;

	private Long id;
	private String costGroup;
	private String description;
	private String acctType;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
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

	public String getAcctType() {
		return acctType;
	}

	public void setAcctType(String acctType) {
		this.acctType = acctType;
	}

}
