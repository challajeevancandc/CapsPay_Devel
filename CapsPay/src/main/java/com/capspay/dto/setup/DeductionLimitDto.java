package com.capspay.dto.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class DeductionLimitDto implements Serializable {

	private static final long serialVersionUID = 2598576812616106994L;

	private Integer deductionLimitId;
	private Integer symmetryTaxId;
	private String description;
	private Integer year;
	private BigDecimal ytdLimit;
	private Integer minimumAgeForCatchUp;
	private BigDecimal catchUpLimit;
	private BigDecimal superCatchUpLimit;
	private Integer deleted = 0;
	private Integer updateCount = 0;
	private Date createDatetime;
	private Date updateDatetime;
	private Integer updateUser;
	private String userId;
    private Integer minimumAgeForSuperCatchUp = 0;
    private Integer maximumAgeForSuperCatchUp = 0;

	public Integer getDeductionLimitId() {
		return deductionLimitId;
	}

	public void setDeductionLimitId(Integer deductionLimitId) {
		this.deductionLimitId = deductionLimitId;
	}

	public Integer getSymmetryTaxId() {
		return symmetryTaxId;
	}

	public void setSymmetryTaxId(Integer symmetryTaxId) {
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

	public BigDecimal getSuperCatchUpLimit() {
		return superCatchUpLimit;
	}

	public void setSuperCatchUpLimit(BigDecimal superCatchUpLimit) {
		this.superCatchUpLimit = superCatchUpLimit;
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

    public Integer getMinimumAgeForSuperCatchUp() {
        return minimumAgeForSuperCatchUp;
    }

    public void setMinimumAgeForSuperCatchUp(Integer minimumAgeForSuperCatchUp) {
        this.minimumAgeForSuperCatchUp = minimumAgeForSuperCatchUp;
    }

    public Integer getMaximumAgeForSuperCatchUp() {
        return maximumAgeForSuperCatchUp;
    }

    public void setMaximumAgeForSuperCatchUp(Integer maximumAgeForSuperCatchUp) {
        this.maximumAgeForSuperCatchUp = maximumAgeForSuperCatchUp;
    }
}
