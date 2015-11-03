package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class DeductionLimitDto implements Serializable {

	private static final long serialVersionUID = 2598576812616106994L;

	private Long deductionLimitId;
	private Long symmetryTaxId;
	private String description;
	private Integer year;
	private BigDecimal ytdLimit;
	private Integer minimumAgeForCatchUp;
	private BigDecimal catchUpLimit;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date createDatetime;
	private Date updateDatetime;
	private Long updateUser;
	private String userId;

	public Long getDeductionLimitId() {
		return deductionLimitId;
	}

	public void setDeductionLimitId(Long deductionLimitId) {
		this.deductionLimitId = deductionLimitId;
	}

	public Long getSymmetryTaxId() {
		return symmetryTaxId;
	}

	public void setSymmetryTaxId(Long symmetryTaxId) {
		this.symmetryTaxId = symmetryTaxId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getYear() {
		return year;
	}

	public void setYear(Integer year) {
		this.year = year;
	}

	public BigDecimal getYtdLimit() {
		return ytdLimit;
	}

	public void setYtdLimit(BigDecimal ytdLimit) {
		this.ytdLimit = ytdLimit;
	}

	public Integer getMinimumAgeForCatchUp() {
		return minimumAgeForCatchUp;
	}

	public void setMinimumAgeForCatchUp(Integer minimumAgeForCatchUp) {
		this.minimumAgeForCatchUp = minimumAgeForCatchUp;
	}

	public BigDecimal getCatchUpLimit() {
		return catchUpLimit;
	}

	public void setCatchUpLimit(BigDecimal catchUpLimit) {
		this.catchUpLimit = catchUpLimit;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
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

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

}
