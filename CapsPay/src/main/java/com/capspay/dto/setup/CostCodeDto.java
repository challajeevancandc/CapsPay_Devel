package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

/**
 * @author jgosala
 * 
 */
public class CostCodeDto implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = 4864956458342279842L;

	private Long costCodeId;

	private Long eorId;

	private String tk1Val;

	private String tk2Val;

	private String tk3Val;

	private String tk4Val;

	private String tk5Val;

	private String tk6Val;

	private String tk7Val;

	private String tk8Val;

	private String tk9Val;

	private String tk10Val;

	private String description;

	private String accountType;

	private int deleted;

	private int updateCount;

	private Date updateDatetime;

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

	public String getTk1Val() {
		return tk1Val;
	}

	public void setTk1Val(String tk1Val) {
		this.tk1Val = tk1Val;
	}

	public String getTk2Val() {
		return tk2Val;
	}

	public void setTk2Val(String tk2Val) {
		this.tk2Val = tk2Val;
	}

	public String getTk3Val() {
		return tk3Val;
	}

	public void setTk3Val(String tk3Val) {
		this.tk3Val = tk3Val;
	}

	public String getTk4Val() {
		return tk4Val;
	}

	public void setTk4Val(String tk4Val) {
		this.tk4Val = tk4Val;
	}

	public String getTk5Val() {
		return tk5Val;
	}

	public void setTk5Val(String tk5Val) {
		this.tk5Val = tk5Val;
	}

	public String getTk6Val() {
		return tk6Val;
	}

	public void setTk6Val(String tk6Val) {
		this.tk6Val = tk6Val;
	}

	public String getTk7Val() {
		return tk7Val;
	}

	public void setTk7Val(String tk7Val) {
		this.tk7Val = tk7Val;
	}

	public String getTk8Val() {
		return tk8Val;
	}

	public void setTk8Val(String tk8Val) {
		this.tk8Val = tk8Val;
	}

	public String getTk9Val() {
		return tk9Val;
	}

	public void setTk9Val(String tk9Val) {
		this.tk9Val = tk9Val;
	}

	public String getTk10Val() {
		return tk10Val;
	}

	public void setTk10Val(String tk10Val) {
		this.tk10Val = tk10Val;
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
