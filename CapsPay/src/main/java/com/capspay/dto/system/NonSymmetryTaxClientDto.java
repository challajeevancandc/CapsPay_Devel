package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class NonSymmetryTaxClientDto implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long nonSymmetryTaxClientId;
	private Long nonSymmetryTaxId;
	private Long clientId;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime = new Date();
	private Integer updateUser;

	private String clientName;

	public Long getNonSymmetryTaxClientId() {
		return nonSymmetryTaxClientId;
	}

	public void setNonSymmetryTaxClientId(Long nonSymmetryTaxClientId) {
		this.nonSymmetryTaxClientId = nonSymmetryTaxClientId;
	}

	public Long getNonSymmetryTaxId() {
		return nonSymmetryTaxId;
	}

	public void setNonSymmetryTaxId(Long nonSymmetryTaxId) {
		this.nonSymmetryTaxId = nonSymmetryTaxId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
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
