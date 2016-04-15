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
@Table(name = "Aa_Bank_Check_Num")
public class BankCheckNumber implements Serializable {
	
	/**
	 * 
	 */
	private static final long serialVersionUID = 1051113825749177616L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Bank_Check_Num_Id")
	private Integer bankCheckNumberId;
	
	@Column(name = "Bank_Id")
	private Integer bankId;
	
	@Column(name = "Next_Check_Num")
	private Long nextCheckNumber;
	
	@Column(name = "Lock_Number")
	private Long lockNumber;
	
	@Column(name = "Lock_Datetime")
	private Date lockDatetime;
	
	@Column(name = "Lock_User")
	private Integer lockUser;

	public Integer getBankCheckNumberId() {
		return bankCheckNumberId;
	}

	public void setBankCheckNumberId(Integer bankCheckNumberId) {
		this.bankCheckNumberId = bankCheckNumberId;
	}

	public Integer getBankId() {
		return bankId;
	}

	public void setBankId(Integer bankId) {
		this.bankId = bankId;
	}

	public Long getNextCheckNumber() {
		return nextCheckNumber;
	}

	public void setNextCheckNumber(Long nextCheckNumber) {
		this.nextCheckNumber = nextCheckNumber;
	}

	public Long getLockNumber() {
		return lockNumber;
	}

	public void setLockNumber(Long lockNumber) {
		this.lockNumber = lockNumber;
	}

	public Date getLockDatetime() {
		return lockDatetime;
	}

	public void setLockDatetime(Date lockDatetime) {
		this.lockDatetime = lockDatetime;
	}

	public Integer getLockUser() {
		return lockUser;
	}

	public void setLockUser(Integer lockUser) {
		this.lockUser = lockUser;
	}
	
}
