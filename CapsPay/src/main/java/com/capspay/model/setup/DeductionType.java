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
import javax.persistence.OneToOne;
import javax.persistence.Table;

import com.capspay.model.common.DeductionClass;

@Entity
@Table(name = "pr_deduction_type")
public class DeductionType implements Serializable {

	private static final long serialVersionUID = -4308153829848450977L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idDeduction_type")
	private Long deductionTypeId;

	@Column(name = "iddeduction_class")
	private Long deductionClassId;

	@Column(name = "deduction_type")
	private String deductionType;

	@Column(name = "description")
	private String description;

	@Column(name = "short_description")
	private String shortDescription;

	@Column(name = "calc_by")
	private String calculateBy;

	@Column(name = "calc_on")
	private String calculateOn;

	@Column(name = "calc_rate", precision = 16, scale = 4)
	private BigDecimal calculateRate;

	@Column(name = "gl_acct")
	private String payableAccount;

	@Column(name = "cap_lifetime_amt", precision = 16, scale = 2)
	private BigDecimal capLifeTimeAmount;

	@Column(name = "cap_ytd_amt", precision = 16, scale = 2)
	private BigDecimal capYtdAmount;

	@Column(name = "cap_work_period_amt", precision = 16, scale = 2)
	private BigDecimal capWorkPeriodAmount;

	@Column(name = "cap_month_amt", precision = 16, scale = 2)
	private BigDecimal capMonthAmount;

	@Column(name = "cap_check_amt", precision = 16, scale = 2)
	private BigDecimal capCheckAmount;

	@Column(name = "is_union_deduction")
	private Integer isUnionDeduction;

	@Column(name = "is_allow_for_batch")
	private Integer isAllowForBatch;

	@Column(name = "is_allow_for_tc")
	private Integer isAllowForTc;

	@Column(name = "is_billable_deduction")
	private Integer isBillableDeduction;

	@Column(name = "is_dga_ee_pension")
	private Integer isDgaEmployeePension;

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
	@JoinColumn(name = "iddeduction_class", updatable = false, insertable = false)
	DeductionClass deductionClassObj;

	public Long getDeductionTypeId() {
		return deductionTypeId;
	}

	public void setDeductionTypeId(Long deductionTypeId) {
		this.deductionTypeId = deductionTypeId;
	}

	public Long getDeductionClassId() {
		return deductionClassId;
	}

	public void setDeductionClassId(Long deductionClassId) {
		this.deductionClassId = deductionClassId;
	}

	public String getDeductionType() {
		return deductionType;
	}

	public void setDeductionType(String deductionType) {
		this.deductionType = deductionType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getShortDescription() {
		return shortDescription;
	}

	public void setShortDescription(String shortDescription) {
		this.shortDescription = shortDescription;
	}

	public String getCalculateBy() {
		return calculateBy;
	}

	public void setCalculateBy(String calculateBy) {
		this.calculateBy = calculateBy;
	}

	public String getCalculateOn() {
		return calculateOn;
	}

	public void setCalculateOn(String calculateOn) {
		this.calculateOn = calculateOn;
	}

	public BigDecimal getCalculateRate() {
		return calculateRate;
	}

	public void setCalculateRate(BigDecimal calculateRate) {
		this.calculateRate = calculateRate;
	}

	public String getPayableAccount() {
		return payableAccount;
	}

	public void setPayableAccount(String payableAccount) {
		this.payableAccount = payableAccount;
	}

	public BigDecimal getCapLifeTimeAmount() {
		return capLifeTimeAmount;
	}

	public void setCapLifeTimeAmount(BigDecimal capLifeTimeAmount) {
		this.capLifeTimeAmount = capLifeTimeAmount;
	}

	public BigDecimal getCapYtdAmount() {
		return capYtdAmount;
	}

	public void setCapYtdAmount(BigDecimal capYtdAmount) {
		this.capYtdAmount = capYtdAmount;
	}

	public BigDecimal getCapWorkPeriodAmount() {
		return capWorkPeriodAmount;
	}

	public void setCapWorkPeriodAmount(BigDecimal capWorkPeriodAmount) {
		this.capWorkPeriodAmount = capWorkPeriodAmount;
	}

	public BigDecimal getCapMonthAmount() {
		return capMonthAmount;
	}

	public void setCapMonthAmount(BigDecimal capMonthAmount) {
		this.capMonthAmount = capMonthAmount;
	}

	public BigDecimal getCapCheckAmount() {
		return capCheckAmount;
	}

	public void setCapCheckAmount(BigDecimal capCheckAmount) {
		this.capCheckAmount = capCheckAmount;
	}

	public Integer getIsUnionDeduction() {
		return isUnionDeduction;
	}

	public void setIsUnionDeduction(Integer isUnionDeduction) {
		this.isUnionDeduction = isUnionDeduction;
	}

	public Integer getIsAllowForBatch() {
		return isAllowForBatch;
	}

	public void setIsAllowForBatch(Integer isAllowForBatch) {
		this.isAllowForBatch = isAllowForBatch;
	}

	public Integer getIsAllowForTc() {
		return isAllowForTc;
	}

	public void setIsAllowForTc(Integer isAllowForTc) {
		this.isAllowForTc = isAllowForTc;
	}

	public Integer getIsBillableDeduction() {
		return isBillableDeduction;
	}

	public void setIsBillableDeduction(Integer isBillableDeduction) {
		this.isBillableDeduction = isBillableDeduction;
	}

	public Integer getIsDgaEmployeePension() {
		return isDgaEmployeePension;
	}

	public void setIsDgaEmployeePension(Integer isDgaEmployeePension) {
		this.isDgaEmployeePension = isDgaEmployeePension;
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
