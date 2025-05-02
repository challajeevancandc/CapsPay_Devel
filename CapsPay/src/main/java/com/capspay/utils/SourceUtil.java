package com.capspay.utils;

public enum SourceUtil {
	CAPSPAY(1),
	FMS(2),
	ETC(3),
	IPCP(4),
	MYCNC(5),
	TTCO(6),
	CAPSPAYONE(7),
	VENUE(8),
	COPYBATCH(9),
	PROJEMP(10),
	BATCHDEFAULT(11),
	CAPSPAYEXT(12),
	EXCELIMPORTS(13);

	private Integer source;

	SourceUtil(Integer source) {
		this.source=source;
	}
	public Integer getSource() {
		return source;
	}
	public static String getSourceByValue(Integer sourceNumber) {
		String sourceName="";
		for(SourceUtil su:SourceUtil.values()) {
	    	   if(su.getSource()==sourceNumber) {
	    		   sourceName = su.name();
	    	   }
		}
		return sourceName;
	}

	
	  public static Integer getValueBySource(String sourceStr){
		  Integer sourceNum=0;
	       for(SourceUtil su:SourceUtil.values()) {
	    	   if(su.name().equalsIgnoreCase(sourceStr)) {
	    		   sourceNum = su.getSource();
	    	   }
	       }
	        return sourceNum;
	    }

	  public static Boolean checkSource(String sourceStr){
		  Boolean exists=false;
	       for(SourceUtil su:SourceUtil.values()) {
	    	   if(su.name().equalsIgnoreCase(sourceStr)) {
	    		   exists=true;
	    	   }
	       }
	        return exists;
	    }
	  
}
