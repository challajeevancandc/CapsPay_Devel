package com.capspay.utils;

public enum Sources {
	
	CAPSPAYONE("CapsPayOne"),
	ETC("Etc"),
	FMS("Fms");

	private String source;

	Sources(String source) {
		this.source=source;
	}
	public String getSource() {
		return source;
	}
	
	public static String getPrcessTypeStatusByType(String type) {
		return BatchStatus.valueOf(type).name();
	}
}
