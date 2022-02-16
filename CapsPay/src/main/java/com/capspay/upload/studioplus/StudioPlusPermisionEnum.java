package com.capspay.upload.studioplus;

public enum StudioPlusPermisionEnum {
	CAPS_COORDINATOR(1),
	CAPS_MANAGER(2),
	CAPS_SUPERVISOR(3),
	CAPS_PAYROLL_ADMIN(4);
	
	private int value;
	
	StudioPlusPermisionEnum(int value) {
		this.value = value;
	}

	public int getValue() {
		return value;
	}

	public void setValue(int value) {
		this.value = value;
	}
	
}
