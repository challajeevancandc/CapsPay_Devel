package com.capspay.dto.combo;

import java.io.Serializable;

public class SalespersonComboDto implements Serializable {

	private static final long serialVersionUID = 6271410860412848077L;
	
	private Long salesPersonId;
	private String salespersonCode;
	private String name;
	
	public Long getSalesPersonId() {
		return salesPersonId;
	}
	public void setSalesPersonId(Long salesPersonId) {
		this.salesPersonId = salesPersonId;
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
