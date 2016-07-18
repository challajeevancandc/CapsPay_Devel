package com.capspay.dto.common;

import java.io.Serializable;

public class KeyValuePairDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private int sortOrder;

	private String keyField;

	private String valueField;
	
	private String account;

	public int getSortOrder() {
		return sortOrder;
	}

	public void setSortOrder(int sortOrder) {
		this.sortOrder = sortOrder;
	}

	public String getKeyField() {
		return keyField;
	}

	public void setKeyField(String keyField) {
		this.keyField = keyField;
	}

	public String getValueField() {
		return valueField;
	}

	public void setValueField(String valueField) {
		this.valueField = valueField;
	}

	public String getAccount() {
		return account;
	}

	public void setAccount(String account) {
		this.account = account;
	}
	
}
