package com.capspay.dto.setup;

import java.io.Serializable;
import java.util.Date;

public class WcGroupDto implements Serializable {

	private static final long serialVersionUID = -1786620535262964143L;

	private Long wcGroupId;
	private String wcGroup;
	private String description;
	private Integer isOtPremium;
	private Integer isExcludeCorp;
	private Double expRatio;
	private String expGlAcct;
	private String liaGlAcct;
	private String revGlAcct;
	private Integer isActive;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Long updateUser;
	private String wcGroupDesc;
	private Boolean success = false;

	public Long getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Long wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public String getWcGroup() {
		return wcGroup;
	}

	public void setWcGroup(String wcGroup) {
		this.wcGroup = wcGroup;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getIsOtPremium() {
		return isOtPremium;
	}

	public void setIsOtPremium(Integer isOtPremium) {
		this.isOtPremium = isOtPremium;
	}

	public Integer getIsExcludeCorp() {
		return isExcludeCorp;
	}

	public void setIsExcludeCorp(Integer isExcludeCorp) {
		this.isExcludeCorp = isExcludeCorp;
	}

	public Double getExpRatio() {
		return expRatio;
	}

	public void setExpRatio(Double expRatio) {
		this.expRatio = expRatio;
	}

	public String getExpGlAcct() {
		return expGlAcct;
	}

	public void setExpGlAcct(String expGlAcct) {
		this.expGlAcct = expGlAcct;
	}

	public String getLiaGlAcct() {
		return liaGlAcct;
	}

	public void setLiaGlAcct(String liaGlAcct) {
		this.liaGlAcct = liaGlAcct;
	}

	public String getRevGlAcct() {
		return revGlAcct;
	}

	public void setRevGlAcct(String revGlAcct) {
		this.revGlAcct = revGlAcct;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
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

	public String getWcGroupDesc() {
		return wcGroupDesc;
	}

	public void setWcGroupDesc(String wcGroupDesc) {
		this.wcGroupDesc = wcGroupDesc;
	}

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
