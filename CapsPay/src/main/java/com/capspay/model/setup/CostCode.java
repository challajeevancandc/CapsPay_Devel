package com.capspay.model.setup;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

/**
 * @author jgosala
 *
 */
@Entity
@Table(name = "cc_cost_code")
public class CostCode implements Serializable {
	
	/**
	 * 
	 */
	private static final long serialVersionUID = -4921016964897667927L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idcost_code")
	private Long costCodeId;
	
	@Column(name = "Eor_Id")
	private Long eorId;
	
	@Column(name = "Tk1_Val")
	private String tk1Value;
	
	@Column(name = "Tk2_Val")
	private String tk2Value;
	
	@Column(name = "Tk3_Val")
	private String tk3Value;
	
	@Column(name = "Tk4_Val")
	private String tk4Value;
	
	@Column(name = "Tk5_Val")
	private String tk5Value;
	
	@Column(name = "Tk6_Val")
	private String tk6Value;
	
	@Column(name = "Tk7_Val")
	private String tk7Value;
	
	@Column(name = "Tk8_Val")
	private String tk8Value;
	
	@Column(name = "Tk9_Val")
	private String tk9Value;
	
	@Column(name = "Tk10_Val")
	private String tk10Value;
	
	@Column(name = "Description")
	private String description;
	
	@Column(name = "acct_type")
	private String accountType;
	
	@Column(name = "Deleted")
	private int deleted;
	
	@Column(name = "Update_Count")
	private int updateCount;
	
	@Column(name = "update_datetime")
	private Date updateDatetime;
	
	@Column(name = "update_user")
	private Long updateUser;

	public Long getCostCodeId() {
		return costCodeId;
	}

	public void setCostCodeId(Long costCodeId) {
		this.costCodeId = costCodeId;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}

	public String getTk1Value() {
		return tk1Value;
	}

	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}

	public String getTk2Value() {
		return tk2Value;
	}

	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}

	public String getTk3Value() {
		return tk3Value;
	}

	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}

	public String getTk4Value() {
		return tk4Value;
	}

	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}

	public String getTk5Value() {
		return tk5Value;
	}

	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}

	public String getTk6Value() {
		return tk6Value;
	}

	public void setTk6Value(String tk6Value) {
		this.tk6Value = tk6Value;
	}

	public String getTk7Value() {
		return tk7Value;
	}

	public void setTk7Value(String tk7Value) {
		this.tk7Value = tk7Value;
	}

	public String getTk8Value() {
		return tk8Value;
	}

	public void setTk8Value(String tk8Value) {
		this.tk8Value = tk8Value;
	}

	public String getTk9Value() {
		return tk9Value;
	}

	public void setTk9Value(String tk9Value) {
		this.tk9Value = tk9Value;
	}

	public String getTk10Value() {
		return tk10Value;
	}

	public void setTk10Value(String tk10Value) {
		this.tk10Value = tk10Value;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getAccountType() {
		return accountType;
	}

	public void setAccountType(String accountType) {
		this.accountType = accountType;
	}

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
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
	
}
