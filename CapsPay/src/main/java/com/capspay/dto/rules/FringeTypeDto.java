package com.capspay.dto.rules;

import java.io.Serializable;
import java.util.Date;

public class FringeTypeDto implements Serializable {

	private static final long serialVersionUID = 811072856956505716L;

	private Long id;
	private String fringeType;
	private String fringeSubType;
	private String description;
	private String liaGLAcct;
	private Integer printOrder;
	private Integer calcOrder;
	private Integer isHoliday;
	private Integer isVacation;
	private Integer isPension;
	private Integer isWelfare;
	private Integer isAnnuity;
	private Integer is401k;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date updateDatetime;
	private Boolean success = false;

	public Long getId() {
		return id;
	}

	public void setId(Long id) {
		this.id = id;
	}

	public String getFringeType() {
		return fringeType;
	}

	public void setFringeType(String fringeType) {
		this.fringeType = fringeType;
	}

	public String getFringeSubType() {
		return fringeSubType;
	}

	public void setFringeSubType(String fringeSubType) {
		this.fringeSubType = fringeSubType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getLiaGLAcct() {
		return liaGLAcct;
	}

	public void setLiaGLAcct(String liaGLAcct) {
		this.liaGLAcct = liaGLAcct;
	}

	public Integer getPrintOrder() {
		return printOrder;
	}

	public void setPrintOrder(Integer printOrder) {
		this.printOrder = printOrder;
	}

	public Integer getCalcOrder() {
		return calcOrder;
	}

	public void setCalcOrder(Integer calcOrder) {
		this.calcOrder = calcOrder;
	}

	public Integer getIsHoliday() {
		return isHoliday;
	}

	public void setIsHoliday(Integer isHoliday) {
		this.isHoliday = isHoliday;
	}

	public Integer getIsVacation() {
		return isVacation;
	}

	public void setIsVacation(Integer isVacation) {
		this.isVacation = isVacation;
	}

	public Integer getIsPension() {
		return isPension;
	}

	public void setIsPension(Integer isPension) {
		this.isPension = isPension;
	}

	public Integer getIsWelfare() {
		return isWelfare;
	}

	public void setIsWelfare(Integer isWelfare) {
		this.isWelfare = isWelfare;
	}

	public Integer getIsAnnuity() {
		return isAnnuity;
	}

	public void setIsAnnuity(Integer isAnnuity) {
		this.isAnnuity = isAnnuity;
	}

	public Integer getIs401k() {
		return is401k;
	}

	public void setIs401k(Integer is401k) {
		this.is401k = is401k;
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

	public Boolean getSuccess() {
		return success;
	}

	public void setSuccess(Boolean success) {
		this.success = success;
	}

}
