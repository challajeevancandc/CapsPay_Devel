package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class TaxPaymentDto implements Serializable {

	private static final long serialVersionUID = -1779443815095005715L;

	private Integer taxPaymentId;
	private Integer taxTypeId;
	private Integer bankId;
	private Integer eorId;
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
	private String settlementDate;
	private String liabilityDate;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date createDatetime;
	private Date updateDatetime = new Date();
	private Integer updateUser;

	public Integer getTaxPaymentId() {
		return taxPaymentId;
	}

	public void setTaxPaymentId(Integer taxPaymentId) {
		this.taxPaymentId = taxPaymentId;
	}

	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public Integer getBankId() {
		return bankId;
	}

	public void setBankId(Integer bankId) {
		this.bankId = bankId;
	}

	public Integer getEorId() {
		return eorId;
	}

	public void setEorId(Integer eorId) {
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

	public String getSettlementDate() {
		return settlementDate;
	}

	public void setSettlementDate(String settlementDate) {
		this.settlementDate = settlementDate;
	}

	public String getLiabilityDate() {
		return liabilityDate;
	}

	public void setLiabilityDate(String liabilityDate) {
		this.liabilityDate = liabilityDate;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}
	
}
