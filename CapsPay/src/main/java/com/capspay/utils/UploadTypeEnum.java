package com.capspay.utils;

public enum UploadTypeEnum {
	
	INVOICE, PREINVOICE, CLIENTBEA, TCRPT, CLIENTUPLOADS;
	
	public static UploadTypeEnum getUploadTypeEnumByName(String name) {
		return UploadTypeEnum.valueOf(name);
	}
}
