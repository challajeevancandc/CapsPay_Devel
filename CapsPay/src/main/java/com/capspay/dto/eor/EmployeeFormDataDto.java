package com.capspay.dto.eor;

import java.io.Serializable;

public class EmployeeFormDataDto implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private PackageTrackingDetailsDto packageTrackingDetailsDto;
	private I9FormDto i9FormDto;
	private W4FormDto w4FormDto;
	private W9FormDto w9FormDto;
	private OnboardingEmployeeDirectDepositFormDto ddFormDto;
	
	public PackageTrackingDetailsDto getPackageTrackingDetailsDto() {
		return packageTrackingDetailsDto;
	}
	public void setPackageTrackingDetailsDto(PackageTrackingDetailsDto packageTrackingDetailsDto) {
		this.packageTrackingDetailsDto = packageTrackingDetailsDto;
	}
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
	public W9FormDto getW9FormDto() {
		return w9FormDto;
	}
	public void setW9FormDto(W9FormDto w9FormDto) {
		this.w9FormDto = w9FormDto;
	}
	public OnboardingEmployeeDirectDepositFormDto getDdFormDto() {
		return ddFormDto;
	}
	public void setDdFormDto(OnboardingEmployeeDirectDepositFormDto ddFormDto) {
		this.ddFormDto = ddFormDto;
	}
}