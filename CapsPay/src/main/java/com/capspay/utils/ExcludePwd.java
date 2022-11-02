package com.capspay.utils;

public enum ExcludePwd 
{

	CAPS("CAPS"),
	CASTANDCREW("CAST&CREW"),
	CASTNCREW("CASTNCREW"),
	CASTCREW("CASTANDCREW"),
	CREWANDCAST("CREW&CAST"),
	CREWCAST("CREWANDCAST"),
	CNC("CNC");
	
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
