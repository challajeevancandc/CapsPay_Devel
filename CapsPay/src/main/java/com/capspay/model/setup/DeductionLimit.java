package com.capspay.model.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;



@Entity
@Table(name = "Pr_Deduction_Limit")
public class DeductionLimit implements Serializable {

	private static final long serialVersionUID = -1410801125067120620L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Deduction_Limit_Id")
	private Long deductionLimitId;
	
	@Column(name = "Symmetry_Tax_Id")
	private Long symmetryTaxId;
	
	@Column(name = "Year")
	private Integer year;
	
	@Column(name = "Ytd_Limit", precision = 16, scale = 2)
	private BigDecimal ytdLimit;
	
	@Column(name = "Min_Age_For_Top_Up")
	private Integer minimumAgeForCatchUp;
	
	@Column(name = "Top_Up_Limit", precision = 16, scale = 2)
	private BigDecimal catchUpLimit;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Long updateUser;
	
	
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

}
