package com.capspay.utils;

public enum ProcessTypeEnum {
	
	GTN(1),
	CHKPRINT(2),
	INVOICE(3),
	RERUNGTN(4),
	RPT(5);
	
	private int status;

	private ProcessTypeEnum(int status) {
		this.status = status;
	}
	public int getStatus() {
		return status;
	}

	public static int getPrcessTypeStatusByType(String type) {
		return ProcessTypeEnum.valueOf(type).status;
	}

}
