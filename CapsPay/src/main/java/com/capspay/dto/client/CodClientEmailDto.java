package com.capspay.dto.client;

import java.math.BigDecimal;

public class CodClientEmailDto {

	private String clientName;
	private String projectName;
	private String batchId;
	private String workPeriod;
	private String invoiceNumber;
	private BigDecimal invoiceAmount;
	private String frFirstFollowedUpOn;
	private Integer frFollowedUpCount;
	private Integer frFirstFollowUpHours;
	private Integer frFollowUpHours;
	private Integer firstFollowUpHours;
	private String emailRecipients;
	private Integer achDebitedHours;
	private Integer frFirstFollowedUpOnHours;
	private String clientId;
	private Integer officeId;
	private Long invoiceGroupId;
	private String coEmail;
	
	public String getClientName() {
		return clientName;
	}
	public void setClientName(String clientName) {
		this.clientName = clientName;
	}
	public String getProjectName() {
		return projectName;
	}
	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}
	public String getBatchId() {
		return batchId;
	}
	public void setBatchId(String batchId) {
		this.batchId = batchId;
	}
	public String getWorkPeriod() {
		return workPeriod;
	}
	public void setWorkPeriod(String workPeriod) {
		this.workPeriod = workPeriod;
	}
	public String getInvoiceNumber() {
		return invoiceNumber;
	}
	public void setInvoiceNumber(String invoiceNumber) {
		this.invoiceNumber = invoiceNumber;
	}
	public BigDecimal getInvoiceAmount() {
		return invoiceAmount;
	}
	public void setInvoiceAmount(BigDecimal invoiceAmount) {
		this.invoiceAmount = invoiceAmount;
	}
	public String getFrFirstFollowedUpOn() {
		return frFirstFollowedUpOn;
	}
	public void setFrFirstFollowedUpOn(String frFirstFollowedUpOn) {
		this.frFirstFollowedUpOn = frFirstFollowedUpOn;
	}
	public Integer getFrFollowedUpCount() {
		return frFollowedUpCount;
	}
	public void setFrFollowedUpCount(Integer frFollowedUpCount) {
		this.frFollowedUpCount = frFollowedUpCount;
	}
	public Integer getFrFirstFollowUpHours() {
		return frFirstFollowUpHours;
	}
	public void setFrFirstFollowUpHours(Integer frFirstFollowUpHours) {
		this.frFirstFollowUpHours = frFirstFollowUpHours;
	}
	public Integer getFrFollowUpHours() {
		return frFollowUpHours;
	}
	public void setFrFollowUpHours(Integer frFollowUpHours) {
		this.frFollowUpHours = frFollowUpHours;
	}
	public Integer getFirstFollowUpHours() {
		return firstFollowUpHours;
	}
	public void setFirstFollowUpHours(Integer firstFollowUpHours) {
		this.firstFollowUpHours = firstFollowUpHours;
	}
	public String getEmailRecipients() {
		return emailRecipients;
	}
	public void setEmailRecipients(String emailRecipients) {
		this.emailRecipients = emailRecipients;
	}
	public Integer getAchDebitedHours() {
		return achDebitedHours;
	}
	public void setAchDebitedHours(Integer achDebitedHours) {
		this.achDebitedHours = achDebitedHours;
	}
	public Integer getFrFirstFollowedUpOnHours() {
		return frFirstFollowedUpOnHours;
	}
	public void setFrFirstFollowedUpOnHours(Integer frFirstFollowedUpOnHours) {
		this.frFirstFollowedUpOnHours = frFirstFollowedUpOnHours;
	}
	public String getClientId() {
		return clientId;
	}
	public void setClientId(String clientId) {
		this.clientId = clientId;
	}
	public Integer getOfficeId() {
		return officeId;
	}
	public void setOfficeId(Integer officeId) {
		this.officeId = officeId;
	}
	public Long getinvoiceGroupId() {
		return invoiceGroupId;
	}
	public void setinvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}
	public String getCoEmail() {
		return coEmail;
	}
	public void setCoEmail(String coEmail) {
		this.coEmail = coEmail;
	}
}
