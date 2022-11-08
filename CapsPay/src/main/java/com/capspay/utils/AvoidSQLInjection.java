package com.capspay.utils;

public enum AvoidSQLInjection {

	EQUALS("=",""),
	SELECTUNION("SELECT ","UNION"),
	SELECTOR("SELECT " ," OR "),
	SELECTAND("SELECT " , " AND "),
	CASEWHEN("CASE"," WHEN "),
	WHENTHEN("WHEN","THEN"),
	THENELSE("THEN","ELSE"),	
	WAITFOR("WAITFOR",""),
	IIF("IIF",""),
	BEGINEND("BEGIN","END")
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
