package com.capspay.dto.client;

import java.io.Serializable;

/**
 * @author apuppala
 *
 */
public class ClientExpenseCostCodeBudgetDto implements Serializable {

	private static final long serialVersionUID = -2816990058169188108L;
	
	private String lookupName;
	private String value;
	private Long lookupId;
	private int deleted;
	private int updateCount;
	private Long updateUser;
	
	
	public String getLookupName() {
		return lookupName;
	}
	public void setLookupName(String lookupName) {
		this.lookupName = lookupName;
	}
	public String getValue() {
		return value;
	}
	public void setValue(String value) {
		this.value = value;
	}
	public Long getLookupId() {
		return lookupId;
	}
	public void setLookupId(Long lookupId) {
		this.lookupId = lookupId;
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
	public Long getUpdateUser() {
		return updateUser;
	}
	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
	
}
