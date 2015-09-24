package com.capspay.model.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.FetchType;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.JoinColumn;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.OneToOne;
import javax.persistence.Table;

import com.capspay.model.common.DeductionClass;


@NamedQueries({
	@NamedQuery(name="DeductionLimit.getDeductionLimitList" , 
	                      query="SELECT dl FROM DeductionLimit dl WHERE dl.deleted = 0 ORDER BY dl.year, dl.ytdLimit ")
})

@Entity
@Table(name = "pr_deduction_limit")
public class DeductionLimit implements Serializable {

	private static final long serialVersionUID = -1410801125067120620L;

	public static final String GET_DEDUCTION_LIMIT_LIST = "DeductionLimit.getDeductionLimitList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "iddeduction_limit")
	private Long deductionLimitId;
	
	@Column(name = "symmetry_tax_id")
	private Long symmetryTaxId;
	
	@Column(name = "year")
	private Integer year;
	
	@Column(name = "ytd_limit", precision = 16, scale = 2)
	private BigDecimal ytdLimit;
	
	@Column(name = "min_age_for_top_up")
	private Integer minimumAgeForCatchUp;
	
	@Column(name = "top_up_limit", precision = 16, scale = 2)
	private BigDecimal catchUpLimit;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;
	
	@OneToOne(orphanRemoval = true, fetch = FetchType.EAGER)
	@JoinColumn(name = "symmetry_tax_id", updatable = false, insertable = false)
	DeductionClass deductionClassObj;
	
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

	public DeductionClass getDeductionClassObj() {
		return deductionClassObj;
	}

	public void setDeductionClassObj(DeductionClass deductionClassObj) {
		this.deductionClassObj = deductionClassObj;
	}

}
