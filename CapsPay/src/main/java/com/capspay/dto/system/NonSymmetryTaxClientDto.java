package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class NonSymmetryTaxClientDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Integer nonSymmetryTaxClientId;
	private Integer nonSymmetryTaxId;
	private Integer clientId;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime = new Date();
	private Integer updateUser;

	private String clientName;

	public Integer getNonSymmetryTaxClientId() {
		return nonSymmetryTaxClientId;
	}

	public void setNonSymmetryTaxClientId(Integer nonSymmetryTaxClientId) {
		this.nonSymmetryTaxClientId = nonSymmetryTaxClientId;
	}

	public Integer getNonSymmetryTaxId() {
		return nonSymmetryTaxId;
	}

	public void setNonSymmetryTaxId(Integer nonSymmetryTaxId) {
		this.nonSymmetryTaxId = nonSymmetryTaxId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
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

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

}
