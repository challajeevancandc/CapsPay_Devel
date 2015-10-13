package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

/**
 * @author JGosala
 * 
 */
public class CostGroupDetailDto implements Serializable {

	private static final long serialVersionUID = 6311332121781492666L;

	private Long costGroupDetailId;
	private Long costGroupId;
	private Long costCodeId;
	private String description;
	private Long categoryTypeId;
	private int Deleted = 0;
	private int updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;
	
	private Long eorId;
	private String costGroup;
	private String accountType;
	
	private String tk1Value;
	private String tk2Value;
	private String tk3Value;
	private String tk4Value;
	private String tk5Value;
	
	private String categoryType;
//	private CostCodeDto costCodeObj;
//	private CategoryTypeDto categoryTypeObj;

	public Long getCostGroupDetailId() {
		return costGroupDetailId;
	}

	public void setCostGroupDetailId(Long costGroupDetailId) {
		this.costGroupDetailId = costGroupDetailId;
	}

	public Long getCostGroupId() {
		return costGroupId;
	}

	public void setCostGroupId(Long costGroupId) {
		this.costGroupId = costGroupId;
	}

	public Long getCostCodeId() {
		return costCodeId;
	}

	public void setCostCodeId(Long costCodeId) {
		this.costCodeId = costCodeId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Long getCategoryTypeId() {
		return categoryTypeId;
	}

	public void setCategoryTypeId(Long categoryTypeId) {
		this.categoryTypeId = categoryTypeId;
	}

	public int getDeleted() {
		return Deleted;
	}

	public void setDeleted(int deleted) {
		Deleted = deleted;
	}

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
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

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}

	public String getCostGroup() {
		return costGroup;
	}

	public void setCostGroup(String costGroup) {
		this.costGroup = costGroup;
	}

	public String getAccountType() {
		return accountType;
	}

	public void setAccountType(String accountType) {
		this.accountType = accountType;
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

	public String getCategoryType() {
		return categoryType;
	}

	public void setCategoryType(String categoryType) {
		this.categoryType = categoryType;
	}

//	public CostCodeDto getCostCodeObj() {
//		return costCodeObj;
//	}
//
//	public void setCostCodeObj(CostCodeDto costCodeObj) {
//		this.costCodeObj = costCodeObj;
//	}
//
//	public CategoryTypeDto getCategoryTypeObj() {
//		return categoryTypeObj;
//	}
//
//	public void setCategoryTypeObj(CategoryTypeDto categoryTypeObj) {
//		this.categoryTypeObj = categoryTypeObj;
//	}

}
