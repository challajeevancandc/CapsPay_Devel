package com.capspay.dto.common;

public class TimecardCreationDto {
	
	TcPayrollInputDto tcPayrollInputDto = new TcPayrollInputDto();
	private Long batchId;
	private String packageTrackingId;
	private String source;
	private Long payrollInputId;
	private Integer payrollInputType;
	private Integer updateUser;
	private String emptyFileKey;
	
	public TcPayrollInputDto getTcPayrollInputDto() {
		return tcPayrollInputDto;
	}
	public void setTcPayrollInputDto(TcPayrollInputDto tcPayrollInputDto) {
		this.tcPayrollInputDto = tcPayrollInputDto;
	}
	public Long getBatchId() {
		return batchId;
	}
	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}
	public String getPackageTrackingId() {
		return packageTrackingId;
	}
	public void setPackageTrackingId(String packageTrackingId) {
		this.packageTrackingId = packageTrackingId;
	}
	public String getSource() {
		return source;
	}
	public void setSource(String source) {
		this.source = source;
	}
	public Long getPayrollInputId() {
		return payrollInputId;
	}
	public void setPayrollInputId(Long payrollInputId) {
		this.payrollInputId = payrollInputId;
	}
	public Integer getPayrollInputType() {
		return payrollInputType;
	}
	public void setPayrollInputType(Integer payrollInputType) {
		this.payrollInputType = payrollInputType;
	}
	public Integer getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	public String getEmptyFileKey() {
		return emptyFileKey;
	}
	public void setEmptyFileKey(String emptyFileKey) {
		this.emptyFileKey = emptyFileKey;
	}
	

}
