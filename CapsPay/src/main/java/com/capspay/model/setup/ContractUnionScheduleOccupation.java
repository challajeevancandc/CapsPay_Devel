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
@Table(name = "hg_schedule_occupation")
public class ContractUnionScheduleOccupation implements Serializable {
	
	private static final long serialVersionUID = 1L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Schedule_Occupation_Id")
	private Integer contractUnionScheduleOccupationId;
	
	@Column(name = "Schedule_Id")
	private Integer contractUnionScheduleId;
	
	@Column(name = "Description")
	private String description;
	
	@Column(name = "occ_code")
	private String occupationCode;
	
	@Column(name = "guarantee_hours")
	private BigDecimal guaranteeHours;
	
	@Column(name = "guarantee_days")
	private Integer guaranteeDays;
	
	@Column(name = "distant_guarantee_hours")
	private BigDecimal distantGuaranteeHours;
	
	@Column(name = "distant_guarantee_days")
	private Integer distantGuaranteeDays;
	
	@Column(name = "am_occ_code")
	private String amOccCode;
	
	@Column(name = "Is_Calc_Prod_Fee")
	private Integer isCalcProdFee;
	
	@Column(name = "wcomp_type_code")
	private String workersCompensationTypeCode;
	
	@Column(name = "wcomp_fee_override")
	private String workersCompensationFeeOverride;
	
	@Column(name = "union_occ_code")
	private String unionOccupationCode;
	
	@Column(name = "Is_Active")
	private Integer isActive;
	
	@Column(name = "is_talent")
	private Integer isTalent;
	
	@Column(name = "is_allowed_for_corp")
	private Integer isAllowedForCorp;
	
	@Column(name = "is_executive")
	private Integer isExecutive;
	
	@Column(name = "is_NYMTF")
	private Integer isNyMtf;
	
	@Column(name = "Is_Presumed_Salary")
	private Integer isPresumedSalary; 
	
	@Column(name ="Presumed_Salary")
	private BigDecimal presumedSalary;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "EEO1_Code")
	private String eeo1Code;
	
	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(
			Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public Integer getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}

	public Integer getGuaranteeDays() {
		return guaranteeDays;
	}

	public void setGuaranteeDays(Integer guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}

	public BigDecimal getDistantGuaranteeHours() {
		return distantGuaranteeHours;
	}

	public void setDistantGuaranteeHours(BigDecimal distantGuaranteeHours) {
		this.distantGuaranteeHours = distantGuaranteeHours;
	}

	public Integer getDistantGuaranteeDays() {
		return distantGuaranteeDays;
	}

	public void setDistantGuaranteeDays(Integer distantGuaranteeDays) {
		this.distantGuaranteeDays = distantGuaranteeDays;
	}

	public String getAmOccCode() {
		return amOccCode;
	}

	public void setAmOccCode(String amOccCode) {
		this.amOccCode = amOccCode;
	}

	public Integer getIsCalcProdFee() {
		return isCalcProdFee;
	}

	public void setIsCalcProdFee(Integer isCalcProdFee) {
		this.isCalcProdFee = isCalcProdFee;
	}

	public String getWorkersCompensationTypeCode() {
		return workersCompensationTypeCode;
	}

	public void setWorkersCompensationTypeCode(String workersCompensationTypeCode) {
		this.workersCompensationTypeCode = workersCompensationTypeCode;
	}

	public String getWorkersCompensationFeeOverride() {
		return workersCompensationFeeOverride;
	}

	public void setWorkersCompensationFeeOverride(
			String workersCompensationFeeOverride) {
		this.workersCompensationFeeOverride = workersCompensationFeeOverride;
	}

	public String getUnionOccupationCode() {
		return unionOccupationCode;
	}

	public void setUnionOccupationCode(String unionOccupationCode) {
		this.unionOccupationCode = unionOccupationCode;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

	public Integer getIsTalent() {
		return isTalent;
	}

	public void setIsTalent(Integer isTalent) {
		this.isTalent = isTalent;
	}

	public Integer getIsAllowedForCorp() {
		return isAllowedForCorp;
	}

	public void setIsAllowedForCorp(Integer isAllowedForCorp) {
		this.isAllowedForCorp = isAllowedForCorp;
	}

	public Integer getIsExecutive() {
		return isExecutive;
	}

	public void setIsExecutive(Integer isExecutive) {
		this.isExecutive = isExecutive;
	}

	public Integer getIsNyMtf() {
		return isNyMtf;
	}

	public void setIsNyMtf(Integer isNyMtf) {
		this.isNyMtf = isNyMtf;
	}
	
	public Integer getIsPresumedSalary() {
		return isPresumedSalary;
	}

	public void setIsPresumedSalary(Integer isPresumedSalary) {
		this.isPresumedSalary = isPresumedSalary;
	}
    
	public BigDecimal getPresumedSalary() {
		return presumedSalary;
	}

	public void setPresumedSalary(BigDecimal presumedSalary) {
		this.presumedSalary = presumedSalary;
	}
	
	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		this.updateCount = updateCount;
	}

	public Integer getDeleted() {
		return deleted;
	}

	public void setDeleted(Integer deleted) {
		this.deleted = deleted;
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		this.updateDatetime = updateDatetime;
	}

	public String getEeo1Code() {
		return eeo1Code;
	}

	public void setEeo1Code(String eeo1Code) {
		this.eeo1Code = eeo1Code;
	}
}
