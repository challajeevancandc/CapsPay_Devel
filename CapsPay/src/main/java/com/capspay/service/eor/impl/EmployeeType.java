package com.capspay.service.eor.impl;

public enum EmployeeType {
	W2(1),
	CORP(2),
	NRAWV(3),
	NRASV(4),
	NRAS1(5),
	NRAXF(6),
	NRAXS(7),
	NRAXB(8),
	NRAX1(9),
	FOR(10),
	NRAS2(11),
	NRAWF(12),
	NRA30(13),
	NRACW(14);
	
	private Integer employeeTypeId;
	
	private EmployeeType(Integer employeeTypeId) {
		this.employeeTypeId=employeeTypeId;
	}

	public Integer getEmployeeTypeId() {
		return employeeTypeId;
	}
	
	public static Integer getEmployeeTypeId(String employeeType) {
		EmployeeType value = EmployeeType.valueOf(employeeType.toUpperCase());
		return value.getEmployeeTypeId();
	}
}