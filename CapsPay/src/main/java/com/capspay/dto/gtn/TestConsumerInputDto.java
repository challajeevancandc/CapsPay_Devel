package com.capspay.dto.gtn;

public class TestConsumerInputDto {
	
	private Long batchId;
	private Long invoiceGroupId;
	private String batchType;
	private String queueType;
	private String batchStatus;	
    private Integer eorId;	
    private Integer clientId;	
	private String payDate;	
	private String adjustmentType;	
	private String voidType;	
	private int isNetReturned;	
	private String status;
	private int updateUser;
	private Integer isPensionAdjustment;
	public Long getBatchId() {
		return batchId;
	}
	public void setBatchId(Long batchId) {
		this.batchId = batchId;
	}
	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}
	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}
	public String getBatchType() {
		return batchType;
	}
	public void setBatchType(String batchType) {
		this.batchType = batchType;
	}
	public String getBatchStatus() {
		return batchStatus;
	}
	public void setBatchStatus(String batchStatus) {
		this.batchStatus = batchStatus;
	}
	public Integer getEorId() {
		return eorId;
	}
	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}
	public Integer getClientId() {
		return clientId;
	}
	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}
	public String getPayDate() {
		return payDate;
	}
	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}
	public String getAdjustmentType() {
		return adjustmentType;
	}
	public void setAdjustmentType(String adjustmentType) {
		this.adjustmentType = adjustmentType;
	}
	public String getVoidType() {
		return voidType;
	}
	public void setVoidType(String voidType) {
		this.voidType = voidType;
	}
	public int getIsNetReturned() {
		return isNetReturned;
	}
	public void setIsNetReturned(int isNetReturned) {
		this.isNetReturned = isNetReturned;
	}
	public String getStatus() {
		return status;
	}
	public void setStatus(String status) {
		this.status = status;
	}
	public int getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(int updateUser) {
		this.updateUser = updateUser;
	}
	public Integer getIsPensionAdjustment() {
		return isPensionAdjustment;
	}
	public void setIsPensionAdjustment(Integer isPensionAdjustment) {
		this.isPensionAdjustment = isPensionAdjustment;
	}
	public String getQueueType() {
		return queueType;
	}
	public void setQueueType(String queueType) {
		this.queueType = queueType;
	}

}
