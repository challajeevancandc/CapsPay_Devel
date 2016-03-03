package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class GarnishmentTypeDto implements Serializable {

	private static final long serialVersionUID = -2165090290312735918L;

	private Integer garnishmentTypeId;
	private String garnishmentType;
	private String garnishmentTypeDescription;
	private BigDecimal valueNumber;
	private String glAccount;
	private Integer deleted;
	private Integer updateCount;
	private Integer updateUser;
	private Date updateDatetime;

	public Integer getGarnishmentTypeId() {
		return garnishmentTypeId;
	}

	public void setGarnishmentTypeId(Integer garnishmentTypeId) {
		this.garnishmentTypeId = garnishmentTypeId;
	}

	public String getGarnishmentType() {
		return garnishmentType;
	}

	public void setGarnishmentType(String garnishmentType) {
		this.garnishmentType = garnishmentType;
	}

	public String getGarnishmentTypeDescription() {
		return garnishmentTypeDescription;
	}

	public void setGarnishmentTypeDescription(String garnishmentTypeDescription) {
		this.garnishmentTypeDescription = garnishmentTypeDescription;
	}

	public BigDecimal getValueNumber() {
		return valueNumber;
	}

	public void setValueNumber(BigDecimal valueNumber) {
		this.valueNumber = valueNumber;
	}

	public String getGlAccount() {
		return glAccount;
	}

	public void setGlAccount(String glAccount) {
		this.glAccount = glAccount;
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

}