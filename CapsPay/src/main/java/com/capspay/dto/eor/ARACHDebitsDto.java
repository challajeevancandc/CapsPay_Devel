package com.capspay.dto.eor;

import java.io.Serializable;

/**
 * @author svangara
 *
 */
public class ARACHDebitsDto implements Serializable {

	private static final long serialVersionUID = -340124560544241207L;

	private Integer invoiceId;
	private Long invoiceGroupId;
	private String invoiceNumber;
	private String amCustomerNumber;
	private String clientName;
	private String creditTerms;
	private String payDate;
	private String paymentDueOn;
	private String invoiceTotal;
	private String invoiceBalance;
	private String bankRoute;
	private String bankAccount;
	private String comments;
	private String corpCode;
	private int isSelected;
	private int isPaymentOnHold;
	private String accountType;
	private String bankName;
	private int sequence;
	private String projectName;
	private Integer projectId;
	private Integer clientId;
	private Integer eorId;
	private Integer clientBankingInformationId;
	private int isACHDebitConsolidateToOneTransaction;
	private int isACHDebitSpecialRequirements;
	private String achDebitNotes;

	public Integer getInvoiceId() {
		return invoiceId;
	}

	public void setInvoiceId(Integer invoiceId) {
		this.invoiceId = invoiceId;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getInvoiceNumber() {
		return invoiceNumber;
	}

	public void setInvoiceNumber(String invoiceNumber) {
		this.invoiceNumber = invoiceNumber;
	}

	public String getAmCustomerNumber() {
		return amCustomerNumber;
	}

	public void setAmCustomerNumber(String amCustomerNumber) {
		this.amCustomerNumber = amCustomerNumber;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getCreditTerms() {
		return creditTerms;
	}

	public void setCreditTerms(String creditTerms) {
		this.creditTerms = creditTerms;
	}

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}

	public String getPaymentDueOn() {
		return paymentDueOn;
	}

	public void setPaymentDueOn(String paymentDueOn) {
		this.paymentDueOn = paymentDueOn;
	}

	public String getInvoiceTotal() {
		return invoiceTotal;
	}

	public void setInvoiceTotal(String invoiceTotal) {
		this.invoiceTotal = invoiceTotal;
	}

	public String getInvoiceBalance() {
		return invoiceBalance;
	}

	public void setInvoiceBalance(String invoiceBalance) {
		this.invoiceBalance = invoiceBalance;
	}

	public String getBankRoute() {
		return bankRoute;
	}

	public void setBankRoute(String bankRoute) {
		this.bankRoute = bankRoute;
	}

	public String getBankAccount() {
		return bankAccount;
	}

	public void setBankAccount(String bankAccount) {
		this.bankAccount = bankAccount;
	}

	public String getComments() {
		return comments;
	}

	public void setComments(String comments) {
		this.comments = comments;
	}

	public String getCorpCode() {
		return corpCode;
	}

	public void setCorpCode(String corpCode) {
		this.corpCode = corpCode;
	}

	public int getIsSelected() {
		return isSelected;
	}

	public void setIsSelected(int isSelected) {
		this.isSelected = isSelected;
	}

	public int getIsPaymentOnHold() {
		return isPaymentOnHold;
	}

	public void setIsPaymentOnHold(int isPaymentOnHold) {
		this.isPaymentOnHold = isPaymentOnHold;
	}

	public String getAccountType() {
		return accountType;
	}

	public void setAccountType(String accountType) {
		this.accountType = accountType;
	}

	public String getBankName() {
		return bankName;
	}

	public void setBankName(String bankName) {
		this.bankName = bankName;
	}

	public int getSequence() {
		return sequence;
	}

	public void setSequence(int sequence) {
		this.sequence = sequence;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
		this.eorId = eorId;
	}

	public Integer getClientBankingInformationId() {
		return clientBankingInformationId;
	}

	public void setClientBankingInformationId(Integer clientBankingInformationId) {
		this.clientBankingInformationId = clientBankingInformationId;
	}

	public int getIsACHDebitConsolidateToOneTransaction() {
		return isACHDebitConsolidateToOneTransaction;
	}

	public void setIsACHDebitConsolidateToOneTransaction(int isACHDebitConsolidateToOneTransaction) {
		this.isACHDebitConsolidateToOneTransaction = isACHDebitConsolidateToOneTransaction;
	}

	public int getIsACHDebitSpecialRequirements() {
		return isACHDebitSpecialRequirements;
	}

	public void setIsACHDebitSpecialRequirements(int isACHDebitSpecialRequirements) {
		this.isACHDebitSpecialRequirements = isACHDebitSpecialRequirements;
	}

	public String getAchDebitNotes() {
		return achDebitNotes;
	}

	public void setAchDebitNotes(String achDebitNotes) {
		this.achDebitNotes = achDebitNotes;
	}

}
