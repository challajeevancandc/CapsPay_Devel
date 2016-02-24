package com.capspay.dto.timecard;

import java.io.Serializable;

public class TimecardExpenseComboDto implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private Integer expenseDefinitionId;
	
	private String expenseName;
	
	private String expenseCode;
	
	private Integer isShowLocation;

	public Integer getExpenseDefinitionId() {
		return expenseDefinitionId;
	}

	public void setExpenseDefinitionId(Integer expenseDefinitionId) {
		this.expenseDefinitionId = expenseDefinitionId;
	}

	public String getExpenseName() {
		return expenseName;
	}

	public void setExpenseName(String expenseName) {
		this.expenseName = expenseName;
	}

	public String getExpenseCode() {
		return expenseCode;
	}

	public void setExpenseCode(String expenseCode) {
		this.expenseCode = expenseCode;
	}

	public Integer getIsShowLocation() {
		return isShowLocation;
	}

	public void setIsShowLocation(Integer isShowLocation) {
		this.isShowLocation = isShowLocation;
	}
	
	
	

}
