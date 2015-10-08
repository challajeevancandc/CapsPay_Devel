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
	private Long catTypeId;
	private String costGrp;
	private String costCode;
	private String catType;
	private int Deleted;
	private int updateCount;
	private Date updateDatetime;
	private Long updateUser;
	private CostCodeDto costCodeObj;
	private CategoryTypeDto catTypeObj;
	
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
	public Long getCatTypeId() {
		return catTypeId;
	}
	public void setCatTypeId(Long catTypeId) {
		this.catTypeId = catTypeId;
	}
	public String getCostGrp() {
		return costGrp;
	}
	public void setCostGrp(String costGrp) {
		this.costGrp = costGrp;
	}
	public String getCostCode() {
		return costCode;
	}
	public void setCostCode(String costCode) {
		this.costCode = costCode;
	}
	public String getCatType() {
		return catType;
	}
	public void setCatType(String catType) {
		this.catType = catType;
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
	public CategoryTypeDto getCatTypeObj() {
		return catTypeObj;
	}
	public void setCatTypeObj(CategoryTypeDto catTypeObj) {
		this.catTypeObj = catTypeObj;
	}
}
