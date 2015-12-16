package com.capspay.dto.client;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class ClientSalespersonDto implements Serializable {

	private static final long serialVersionUID = -5783515211242570887L;

	private Integer clientSalespersonId;
	private Integer clientId;
	private Integer salespersonId;
	private String salespersonName;
	private String salespersonCode;
	private String customerNumber;
	private BigDecimal rateYear1;
	private BigDecimal rateYear2;
	private BigDecimal rateYear3;
	private String effectiveDate;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date createDatetime;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;

	public Integer getClientSalespersonId() {
		return clientSalespersonId;
	}

	public void setClientSalespersonId(Integer clientSalespersonId) {
		this.clientSalespersonId = clientSalespersonId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getSalespersonId() {
		return salespersonId;
	}

	public void setSalespersonId(Integer salespersonId) {
		this.salespersonId = salespersonId;
	}

	public String getSalespersonName() {
		return salespersonName;
	}

	public void setSalespersonName(String salespersonName) {
		this.salespersonName = salespersonName;
	}

	public String getSalespersonCode() {
		return salespersonCode;
	}

	public void setSalespersonCode(String salespersonCode) {
		this.salespersonCode = salespersonCode;
	}

	public String getCustomerNumber() {
		return customerNumber;
	}

	public void setCustomerNumber(String customerNumber) {
		this.customerNumber = customerNumber;
	}

	public BigDecimal getRateYear1() {
		return rateYear1;
	}

	public void setRateYear1(BigDecimal rateYear1) {
		this.rateYear1 = rateYear1;
	}

	public BigDecimal getRateYear2() {
		return rateYear2;
	}

	public void setRateYear2(BigDecimal rateYear2) {
		this.rateYear2 = rateYear2;
	}

	public BigDecimal getRateYear3() {
		return rateYear3;
	}

	public void setRateYear3(BigDecimal rateYear3) {
		this.rateYear3 = rateYear3;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}
