package com.capspay.dto.eor;

import java.io.Serializable;

public class EmployeeFormDataDto implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private I9FormDto i9FormDto;
	private W4FormDto w4FormDto;
		
	public I9FormDto getI9FormDto() {
		return i9FormDto;
	}
	public void setI9FormDto(I9FormDto i9FormDto) {
		this.i9FormDto = i9FormDto;
	}
	public W4FormDto getW4FormDto() {
		return w4FormDto;
	}
	public void setW4FormDto(W4FormDto w4FormDto) {
		this.w4FormDto = w4FormDto;
	}
}