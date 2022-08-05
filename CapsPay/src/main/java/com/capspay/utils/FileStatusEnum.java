package com.capspay.utils;

public enum FileStatusEnum {
	Batch,
	Started,
	UploadedToCapspay,
	UploadedToStudioPlus,
	In_Progress,
	Submitted_to_IPCP,
	Received_from_IPCP,
	Completed,
	Errored,
	Cancelled,
	payrollInputType1("TIMECARD"),
	payrollInputType2("TIMECARD1_REVIEW"),
	source1("STUDIOPLUS"),
	source2("CAPSPAY");
	
	private Object status;
	
	FileStatusEnum(){
		
	}
	FileStatusEnum(Object status) {
		this.status=status;
	}
	
	public static String getFileStatusByType(String type) {
		return FileStatusEnum.valueOf(type).name();
	}
	
}
