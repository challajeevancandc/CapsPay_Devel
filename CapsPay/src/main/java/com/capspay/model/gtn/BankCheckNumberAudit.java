package com.capspay.model.gtn;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

@Entity
@Table(name = "Aa_Bank_Check_Num_Audit")
public class BankCheckNumberAudit implements Serializable {

	private static final long serialVersionUID = 1051113825749177616L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Bank_Check_Num_Audit_Id")
	private Integer bankCheckNumberAuditId;

	@Column(name = "Bank_Id")
	private Integer bankId;
	
	@Column(name = "Invoice_Group_Id")
	private Long invoiceGroupId;


	@Column(name = "From_Check_Num")
	private Long fromCheckNumber;

	@Column(name = "To_Check_Num")
	private Long toCheckNumber;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Created_On")
	private Date createdOn;

	@Column(name = "Is_Deleted")
	private Integer isDleted;

	public Integer getBankCheckNumberAuditId() {
		return bankCheckNumberAuditId;
	}

	public void setBankCheckNumberAuditId(Integer bankCheckNumberAuditId) {
		this.bankCheckNumberAuditId = bankCheckNumberAuditId;
	}

	public Integer getBankId() {
		return bankId;
	}

	public void setBankId(Integer bankId) {
		this.bankId = bankId;
	}

	public Long getFromCheckNumber() {
		return fromCheckNumber;
	}

	public void setFromCheckNumber(Long fromCheckNumber) {
		this.fromCheckNumber = fromCheckNumber;
	}

	public Long getToCheckNumber() {
		return toCheckNumber;
	}

	public void setToCheckNumber(Long toCheckNumber) {
		this.toCheckNumber = toCheckNumber;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Date getCreatedOn() {
		return createdOn;
	}

	public void setCreatedOn(Date createdOn) {
		this.createdOn = createdOn;
	}

	public Integer getIsDleted() {
		return isDleted;
	}

	public void setIsDleted(Integer isDleted) {
		this.isDleted = isDleted;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

}
