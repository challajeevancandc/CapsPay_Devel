package com.capspay.dto.combo;

import java.io.Serializable;

public class SalespersonComboDto implements Serializable {

	private static final long serialVersionUID = 6271410860412848077L;

	private Integer salespersonId;
	private String salespersonCode;
	private String name;

	public Integer getSalespersonId() {
		return salespersonId;
	}

	public void setSalespersonId(Integer salespersonId) {
		this.salespersonId = salespersonId;
	}

	public String getSalespersonCode() {
		return salespersonCode;
	}

	public void setSalespersonCode(String salespersonCode) {
		this.salespersonCode = salespersonCode;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

}
