package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class TaxPaymentDto implements Serializable {

	private static final long serialVersionUID = -1779443815095005715L;

	private Long taxPaymentId;
	private Long taxTypeId;
	private Long bankId;
	private Long eorId;
	private String state;
	private String taxType;
	private String description;
	private String masterTaxCode;
	private String fromPayYearMonth;
	private String toPayYearMonth;
	private BigDecimal calculatedOn;
	private BigDecimal taxWithheld;
	private BigDecimal taxPaid;
	private BigDecimal taxDue;

	private String paymentComment;
	private Integer sendToGl;
	private Integer sentToGl;
	private Integer taxYearMonth;
	private Integer paymentYearMonth;
	private String checkType;
	private String checkNumber;
	private Date settlementDate;
	private Date liabilityDate;

	public Long getTaxPaymentId() {
		return taxPaymentId;
	}

	public void setTaxPaymentId(Long taxPaymentId) {
		this.taxPaymentId = taxPaymentId;
	}

	public Long getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Long taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public Long getBankId() {
		return bankId;
	}

	public void setBankId(Long bankId) {
		this.bankId = bankId;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getTaxType() {
		return taxType;
	}

	public void setTaxType(String taxType) {
		this.taxType = taxType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getMasterTaxCode() {
		return masterTaxCode;
	}

	public void setMasterTaxCode(String masterTaxCode) {
		this.masterTaxCode = masterTaxCode;
	}

	public String getFromPayYearMonth() {
		return fromPayYearMonth;
	}

	public void setFromPayYearMonth(String fromPayYearMonth) {
		this.fromPayYearMonth = fromPayYearMonth;
	}

	public String getToPayYearMonth() {
		return toPayYearMonth;
	}

	public void setToPayYearMonth(String toPayYearMonth) {
		this.toPayYearMonth = toPayYearMonth;
	}

	public BigDecimal getCalculatedOn() {
		return calculatedOn;
	}

	public void setCalculatedOn(BigDecimal calculatedOn) {
		this.calculatedOn = calculatedOn;
	}

	public BigDecimal getTaxWithheld() {
		return taxWithheld;
	}

	public void setTaxWithheld(BigDecimal taxWithheld) {
		this.taxWithheld = taxWithheld;
	}

	public BigDecimal getTaxPaid() {
		return taxPaid;
	}

	public void setTaxPaid(BigDecimal taxPaid) {
		this.taxPaid = taxPaid;
	}

	public BigDecimal getTaxDue() {
		return taxDue;
	}

	public void setTaxDue(BigDecimal taxDue) {
		this.taxDue = taxDue;
	}

	public String getPaymentComment() {
		return paymentComment;
	}

	public void setPaymentComment(String paymentComment) {
		this.paymentComment = paymentComment;
	}

	public Integer getSendToGl() {
		return sendToGl;
	}

	public void setSendToGl(Integer sendToGl) {
		this.sendToGl = sendToGl;
	}

	public Integer getSentToGl() {
		return sentToGl;
	}

	public void setSentToGl(Integer sentToGl) {
		this.sentToGl = sentToGl;
	}

	public Integer getTaxYearMonth() {
		return taxYearMonth;
	}

	public void setTaxYearMonth(Integer taxYearMonth) {
		this.taxYearMonth = taxYearMonth;
	}

	public Integer getPaymentYearMonth() {
		return paymentYearMonth;
	}

	public void setPaymentYearMonth(Integer paymentYearMonth) {
		this.paymentYearMonth = paymentYearMonth;
	}

	public String getCheckType() {
		return checkType;
	}

	public void setCheckType(String checkType) {
		this.checkType = checkType;
	}

	public String getCheckNumber() {
		return checkNumber;
	}

	public void setCheckNumber(String checkNumber) {
		this.checkNumber = checkNumber;
	}

	public Date getSettlementDate() {
		return settlementDate;
	}

	public void setSettlementDate(Date settlementDate) {
		this.settlementDate = settlementDate;
	}

	public Date getLiabilityDate() {
		return liabilityDate;
	}

	public void setLiabilityDate(Date liabilityDate) {
		this.liabilityDate = liabilityDate;
	}

}
