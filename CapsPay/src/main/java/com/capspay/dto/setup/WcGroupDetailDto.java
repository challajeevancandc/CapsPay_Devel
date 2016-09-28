package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class WcGroupDetailDto implements Serializable {

	private static final long serialVersionUID = -9155720011395391776L;

	private Integer wcGroupDetailId;
	private Integer wcGroupId;
	private Integer wcStateId;
	private Integer wcCodeId;
	private String wcCode;
	private String state;
	private String effectiveDate;
	private Date importDatetime;
	private String importFileName;
	private Integer isBasedOnHours;
	private Integer isExcludeCorporations;
	private Integer isEmployeeWorkersComp;
	private BigDecimal rate;
	private BigDecimal limit;
	private String subWorkersCompCode;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
	
	private String wcGroup;

	public Integer getWcGroupDetailId() {
		return wcGroupDetailId;
	}

	public void setWcGroupDetailId(Integer wcGroupDetailId) {
		this.wcGroupDetailId = wcGroupDetailId;
	}

	public Integer getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Integer wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public Integer getWcStateId() {
		return wcStateId;
	}

	public void setWcStateId(Integer wcStateId) {
		this.wcStateId = wcStateId;
	}

	public Integer getWcCodeId() {
		return wcCodeId;
	}

	public void setWcCodeId(Integer wcCodeId) {
		this.wcCodeId = wcCodeId;
	}

	public String getWcCode() {
		return wcCode;
	}

	public void setWcCode(String wcCode) {
		this.wcCode = wcCode;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Date getImportDatetime() {
		return importDatetime;
	}

	public void setImportDatetime(Date importDatetime) {
		this.importDatetime = importDatetime;
	}

	public String getImportFileName() {
		return importFileName;
	}

	public void setImportFileName(String importFileName) {
		this.importFileName = importFileName;
	}

	public Integer getIsBasedOnHours() {
		return isBasedOnHours;
	}

	public void setIsBasedOnHours(Integer isBasedOnHours) {
		this.isBasedOnHours = isBasedOnHours;
	}

	public Integer getIsExcludeCorporations() {
		return isExcludeCorporations;
	}

	public void setIsExcludeCorporations(Integer isExcludeCorporations) {
		this.isExcludeCorporations = isExcludeCorporations;
	}

	public Integer getIsEmployeeWorkersComp() {
		return isEmployeeWorkersComp;
	}

	public void setIsEmployeeWorkersComp(Integer isEmployeeWorkersComp) {
		this.isEmployeeWorkersComp = isEmployeeWorkersComp;
	}

	public BigDecimal getRate() {
		return rate;
	}

	public void setRate(BigDecimal rate) {
		this.rate = rate;
	}

	public BigDecimal getLimit() {
		return limit;
	}

	public void setLimit(BigDecimal limit) {
		this.limit = limit;
	}

	public String getSubWorkersCompCode() {
		return subWorkersCompCode;
	}

	public void setSubWorkersCompCode(String subWorkersCompCode) {
		this.subWorkersCompCode = subWorkersCompCode;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getWcGroup() {
		return wcGroup;
	}

	public void setWcGroup(String wcGroup) {
		this.wcGroup = wcGroup;
	}

}
