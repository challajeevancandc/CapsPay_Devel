package com.capspay.dto.system;

import java.io.Serializable;
import java.util.Date;

public class ExpenseScaleRateDto implements Serializable {
	
	private static final long serialVersionUID = -5811659349652012847L;
	
	private Long	expenseScaleRateId;	
	private Long	expenseDefinitionId;	
	private Long 	contractId;	
	private Double	scaleRate;	
	private Integer deleted;
	private Integer updateCount;
	private Date 	updateDatetime;
	private Long 	updateUser;

	public Long getExpenseScaleRateId() {
		return expenseScaleRateId;
	}

	public void setExpenseScaleRateId(Long expenseScaleRateId) {
		this.expenseScaleRateId = expenseScaleRateId;
	}

	public Long getExpenseDefinitionId() {
		return expenseDefinitionId;
	}

	public void setExpenseDefinitionId(Long expenseDefinitionId) {
		this.expenseDefinitionId = expenseDefinitionId;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}
}
