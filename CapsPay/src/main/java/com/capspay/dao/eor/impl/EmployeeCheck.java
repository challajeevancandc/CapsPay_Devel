package com.capspay.dao.eor.impl;

import java.sql.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Ps_Stop_Payment_Detail")
public class EmployeeCheck {
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Stop_Payment_Detail_Id")
	private Long paymentDetailId;
	@Column(name = "Stop_Payment_Header_Id")
	private Long paymentHeaderId;
	@Column(name = "Ps_Payment_Id")  
	private Long paymentId;
	@Column(name = "Check_Number")	  
	private   Long checkNumber;
	@Column(name = "Request_Date")	
	private   Date requestDate;
	@Column(name = "Stop_Payment_Action_Type")
	private 	String stopPaymentActionType;
	@Column(name = "Expire_Date")   
	private    Date expireDate;
	@Column(name = "Status_Out")
	private Integer statusOut;
	@Column(name = "Status_Description")	
	private String statusDescription;
	@Column(name = "Created_On")	 
	private Date createdOn;
	@Column(name = "Created_By")
	private Integer createdBy;
	@Column(name = "Updated_On")	
	private Date updatedOn;
	@Column(name = "Updated_By")
	private Long updatedBy		;	
	@Column(name = "Update_Count")
	private Integer updateCount;
	@Column(name = "Is_Deleted")		
	private Integer isDeleted;
	public Long getPaymentDetailId() {
		return paymentDetailId;
	}
	public void setPaymentDetailId(Long paymentDetailId) {
		this.paymentDetailId = paymentDetailId;
	}
	public Long getPaymentHeaderId() {
		return paymentHeaderId;
	}
	public void setPaymentHeaderId(Long paymentHeaderId) {
		this.paymentHeaderId = paymentHeaderId;
	}
	public Long getPaymentId() {
		return paymentId;
	}
	public void setPaymentId(Long paymentId) {
		this.paymentId = paymentId;
	}
	public Long getCheckNumber() {
		return checkNumber;
	}
	public void setCheckNumber(Long checkNumber) {
		this.checkNumber = checkNumber;
	}
	public Date getRequestDate() {
		return requestDate;
	}
	public void setRequestDate(Date requestDate) {
		this.requestDate = requestDate;
	}
	public String getStopPaymentActionType() {
		return stopPaymentActionType;
	}
	public void setStopPaymentActionType(String stopPaymentActionType) {
		this.stopPaymentActionType = stopPaymentActionType;
	}
	public Date getExpireDate() {
		return expireDate;
	}
	public void setExpireDate(Date expireDate) {
		this.expireDate = expireDate;
	}
	public Integer getStatusOut() {
		return statusOut;
	}
	public void setStatusOut(Integer statusOut) {
		this.statusOut = statusOut;
	}
	public String getStatusDescription() {
		return statusDescription;
	}
	public void setStatusDescription(String statusDescription) {
		this.statusDescription = statusDescription;
	}
	public Date getCreatedOn() {
		return createdOn;
	}
	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}
	public Integer getCreatedBy() {
		return createdBy;
	}
	public void setCreatedBy(Integer createdBy) {
		this.createdBy = createdBy;
	}
	public Date getUpdatedOn() {
		return updatedOn;
	}
	public void setUpdatedOn(Date updatedOn) {
		this.updatedOn = updatedOn;
	}
	public Long getUpdatedBy() {
		return updatedBy;
	}
	public void setUpdatedBy(Long updatedBy) {
		this.updatedBy = updatedBy;
	}
	public Integer getUpdateCount() {
		return updateCount;
	}
	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}
	public Integer getIsDeleted() {
		return isDeleted;
	}
	public void setIsDeleted(Integer isDeleted) {
		this.isDeleted = isDeleted;
	}
	
	
	
}
