package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class WcGroupDetailDto implements Serializable {

	private static final long serialVersionUID = -9155720011395391776L;

	private Long wcGroupDetailId;
	private Long wcGroupId;
	private Long wcCodeId;
	private String wcGroup;
	private String wcCode;
	private String state;
	private Date effectiveDate;
	private Date importDatetime;
	private String importFileName;
	private Integer isBasedOnHours;
	private Integer isExcludeCorporations;
	private BigDecimal rate;
	private BigDecimal limit;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;

	public Long getWcGroupDetailId() {
		return wcGroupDetailId;
	}

	public void setWcGroupDetailId(Long wcGroupDetailId) {
		this.wcGroupDetailId = wcGroupDetailId;
	}

	public Long getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Long wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public Long getWcCodeId() {
		return wcCodeId;
	}

	public void setWcCodeId(Long wcCodeId) {
		this.wcCodeId = wcCodeId;
	}

	public String getWcGroup() {
		return wcGroup;
	}

	public void setWcGroup(String wcGroup) {
		this.wcGroup = wcGroup;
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

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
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
