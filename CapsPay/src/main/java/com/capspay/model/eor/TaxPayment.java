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
@Table(name = "pr_tax_payment")
public class TaxPayment implements Serializable {

	private static final long serialVersionUID = 1L;

	// idtax_payment idTax_type idBank ideor amount tax_year_month
	// pmt_year_month check_type
	// check_number check_date liability_date payment_comment send_to_gl
	// sent_to_gl Deleted update_count update_datetime update_user

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idtax_payment")
	private Long taxPaymentId;
	
	@Column(name = "idTax_type")
	private Long taxTypeId;
	
	@Column(name = "idBank")
	private Long bankId;
	
	@Column(name = "ideor")
	private Long eorId;
	
	@Column(name = "amount")
	private BigDecimal taxDue;
	
	@Column(name = "tax_year_month")
	private Integer taxYearMonth;
	
	@Column(name = "pmt_year_month")
	private Integer paymentYearMonth;
	
	@Column(name = "check_type")
	private String checkType;
	
	@Column(name = "check_number")
	private String checkNumber;
	
	@Column(name = "check_date")
	private Date settlementDate;
	
	@Column(name = "liability_date")
	private Date liabilityDate;
	
	@Column(name = "payment_comment")
	private String paymentComment;
	
	@Column(name = "send_to_gl")
	private Integer sendToGl;
	
	@Column(name = "sent_to_gl")
	private Integer sentToGl;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;
	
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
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
