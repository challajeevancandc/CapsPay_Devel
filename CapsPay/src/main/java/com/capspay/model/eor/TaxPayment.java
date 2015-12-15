package com.capspay.model.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Pr_Tax_Payment")
public class TaxPayment implements Serializable {

	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Tax_Payment_Id")
	private Integer taxPaymentId;

	@Column(name = "Tax_Type_Id")
	private Integer taxTypeId;

	@Column(name = "Bank_Id")
	private Integer bankId;

	@Column(name = "Eor_Id")
	private Integer eorId;

	@Column(name = "Amount")
	private BigDecimal taxDue;

	@Column(name = "Tax_Year_Month")
	private Integer taxYearMonth;

	@Column(name = "Pmt_Year_Month")
	private Integer paymentYearMonth;

	@Column(name = "Check_Type")
	private String checkType;

	@Column(name = "Check_Number")
	private String checkNumber;

	@Column(name = "Check_Date")
	private Date settlementDate;

	@Column(name = "Liability_Date")
	private Date liabilityDate;

	@Column(name = "Payment_Comment")
	private String paymentComment;

	@Column(name = "Is_Send_To_Gl")
	private Integer sendToGl;

	@Column(name = "Is_Sent_To_Gl")
	private Integer sentToGl;

	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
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

	public BigDecimal getTaxDue() {
		return taxDue;
	}

	public void setTaxDue(BigDecimal taxDue) {
		this.taxDue = taxDue;
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

}
