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
	private String costGroup;
	private String costCode;
	private String categoryType;
	private int Deleted;
	private int updateCount;
	private Date updateDatetime;
	private Long updateUser;
	private CostCodeDto costCodeObj;
	private CategoryTypeDto categoryTypeObj;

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

	public String getCostGroup() {
		return costGroup;
	}

	public void setCostGroup(String costGroup) {
		this.costGroup = costGroup;
	}

	public String getCostCode() {
		return costCode;
	}

	public void setCostCode(String costCode) {
		this.costCode = costCode;
	}

	public String getCategoryType() {
		return categoryType;
	}

	public void setCategoryType(String categoryType) {
		this.categoryType = categoryType;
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

	public CostCodeDto getCostCodeObj() {
		return costCodeObj;
	}

	public void setCostCodeObj(CostCodeDto costCodeObj) {
		this.costCodeObj = costCodeObj;
	}

	public CategoryTypeDto getCategoryTypeObj() {
		return categoryTypeObj;
	}

	public void setCategoryTypeObj(CategoryTypeDto categoryTypeObj) {
		this.categoryTypeObj = categoryTypeObj;
	}

}
