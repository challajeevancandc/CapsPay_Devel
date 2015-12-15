package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class ExpenseScaleRateDto implements Serializable {

	private static final long serialVersionUID = -5811659349652012847L;

	private Integer expenseScaleRateId;
	private Integer expenseDefinitionId;
	private Integer contractId;
	private Double scaleRate;
	private Integer deleted;
	private Integer updateCount;
	private Date updateDatetime;
	private Integer updateUser;

	public Integer getExpenseScaleRateId() {
		return expenseScaleRateId;
	}

	public void setExpenseScaleRateId(Integer expenseScaleRateId) {
		this.expenseScaleRateId = expenseScaleRateId;
	}

	public Integer getExpenseDefinitionId() {
		return expenseDefinitionId;
	}

	public void setExpenseDefinitionId(Integer expenseDefinitionId) {
		this.expenseDefinitionId = expenseDefinitionId;
	}

	public Integer getContractId() {
		return contractId;
	}

	public void setContractId(Integer contractId) {
		this.contractId = contractId;
	}

	public Double getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(Double scaleRate) {
		this.scaleRate = scaleRate;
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
}
