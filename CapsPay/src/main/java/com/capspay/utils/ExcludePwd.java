package com.capspay.utils;

public enum ExcludePwd 
{

	CAPS("CAPS"),
	CAST("CAST"),
	CREW("CREW"),
	CNC("CNC"),
	CC("C&C"),
	CANDC("CANDC");
	
	private String pwd;

	ExcludePwd(String pwd) {
		this.pwd=pwd;
	}
	public String getExcludePwd() {
		return pwd;
	}
	
	public static String getPrcessTypeStatusByType(String type) {
		return ExcludePwd.valueOf(type).name();
	}

}
