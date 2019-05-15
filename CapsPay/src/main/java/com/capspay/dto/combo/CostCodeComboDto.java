package com.capspay.dto.combo;

import java.io.Serializable;

public class CostCodeComboDto implements Serializable {

	private static final long serialVersionUID = 6007967309530834149L;

	private Integer costCodeId;
	private String tk1Value;
	private String tk2Value;
	private String tk3Value;
	private String tk4Value;
	private String tk5Value;
	private String description;
	private Integer categoryTypeId;
	private Integer updateCount;
	private Integer costGroupDetailId;

	public Integer getCostCodeId() {
		return costCodeId;
	}

	public void setCostCodeId(Integer costCodeId) {
		this.costCodeId = costCodeId;
	}

	public String getTk1Value() {
		return tk1Value;
	}

	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}

	public String getTk2Value() {
		return tk2Value;
	}

	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}

	public String getTk3Value() {
		return tk3Value;
	}

	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}

	public String getTk4Value() {
		return tk4Value;
	}

	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}

	public String getTk5Value() {
		return tk5Value;
	}

	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getCategoryTypeId() {
		return categoryTypeId;
	}

	public void setCategoryTypeId(Integer categoryTypeId) {
		this.categoryTypeId = categoryTypeId;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getCostGroupDetailId() {
		return costGroupDetailId;
	}

	public void setCostGroupDetailId(Integer costGroupDetailId) {
		this.costGroupDetailId = costGroupDetailId;
	}
	
}