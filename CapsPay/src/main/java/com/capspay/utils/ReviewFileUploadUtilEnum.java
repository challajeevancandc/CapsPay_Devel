package com.capspay.utils;

public enum ReviewFileUploadUtilEnum {
	
	payrollInputType1("TIMECARD"),
	payrollInputType2("TIMECARD_REVIEW"),
	payrollInputType3("Batch_Upload"),
	source1("STUDIOPLUS"),
	source2("CAPSPAY");
	
	private String status;
	
	
	ReviewFileUploadUtilEnum(String status) {
		this.status=status;
	}
	public String getStatus() {
		return status;
	}
	public static String getFileStatusByType(String type) {
		return FileStatusEnum.valueOf(type).name();
	}

}
