package com.capspay.utils;

public enum AvoidSQLInjection {

	VERSION("@@version",""),
	EQUALS("=",""),
	SELECTFROM("SELECT "," FROM"),
	SELECTWHERE("SELECT "," WHERE "),
	SELECTUNION("SELECT ","UNION"),
	SELECTOR("SELECT " ," OR "),
	SELECTAND("SELECT " , " AND "),
	SELECTCASE("SELECT ","CASE"),	
	WAITFORDELAY("WAITFOR","DELAY"),
	WAITFORTIME("WAITFOR","TIME"),
	IIF("IIF","")
	/*SUBSTRING("SUBSTRING(",")"),
	CONCAT("CONCAT(",")"),
	SELECTONE("SELECT ",""),
	FROMWHERE(" FROM "," WHERE "),
	CASEWHEN("CASE "," WHEN "),
	WHENTHEN(" WHEN "," THEN "),
	THENELSE(" THEN "," ELSE "),	
	CASEEND(" CASE ","END"),
	WHENEND(" WHEN ","END"),
	BEGINEND("BEGIN ","END"),*/
	;
	
	
	private String comb1;
	private String comb2;
	
	AvoidSQLInjection(String comb1, String comb2)
	{
		this.comb1=comb1;
		this.comb2=comb2;
		
	}
	public String[] avoidSQLInjection()
	{	
		String[] strComb={comb1,comb2};
		return strComb;
	}
	
}
