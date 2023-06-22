package com.capspay.model.setup;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

@NamedQueries({
	@NamedQuery(name="ContractUnionScheduleOccupationScale.getContractUnionScheduleOccupationScaleList" , 
	                      query="SELECT s FROM ContractUnionScheduleOccupationScale s "
	                      		+ "WHERE s.contractUnionScheduleOccupationId = :contractUnionScheduleOccupationId "
	                      		+ "AND s.deleted = 0 ORDER BY s.contractTypeId, s.prod, s.effectiveDate ")  	    
})

@Entity
@Table(name = "Hg_Scale_Rate")
public class ContractUnionScheduleOccupationScale implements Serializable {

	private static final long serialVersionUID = 7676544399357183838L;

	public static final String GET_CONTRACT_UNION_SCHEDULE_OCCUPATION_SCALE_LIST = "ContractUnionScheduleOccupationScale.getContractUnionScheduleOccupationScaleList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Scale_Rate_Id")
	private Integer contractUnionScheduleOccupationScaleId;

	@Column(name = "Schedule_Occupation_Id")
	private Integer contractUnionScheduleOccupationId;

	@Column(name = "Is_Prod")
	private String prod;

	@Column(name = "Contract_Type_Id")
	private Integer contractTypeId;

	@Column(name = "Scale_Rate", precision = 20, scale = 6)
	private BigDecimal scaleRate;

	@Column(name = "Distant_Scale_Rate", precision = 20, scale = 6)
	private BigDecimal distantScaleRate;

	@Column(name = "Rate_Units")
	private String rateUnits;

	@Column(name = "Hourly_Scale_Rate", precision = 20, scale = 6)
	private BigDecimal hourlyScaleRate;

	@Column(name = "Distant_Hourly_Scale_Rate", precision = 20, scale = 6)
	private BigDecimal distantHourlyScaleRate;

	@Column(name = "Benefit_Hourly_Scale_Rate", precision = 20, scale = 6)
	private BigDecimal benefitHourlyScaleRate;

	@Column(name = "Hourly_Scale_Ot_Rate", precision = 9, scale = 2)
	private BigDecimal hourlyScaleOtRate;

	@Column(name = "Distant_Hourly_Scale_Ot_Rate", precision = 9, scale = 2)
	private BigDecimal distantHourlyScaleOtRate;

	@Column(name = "Scale_Prod_Fee", precision = 9, scale = 2)
	private BigDecimal scaleProdFee;

	@Column(name = "Distant_Scale_Prod_Fee", precision = 9, scale = 2)
	private BigDecimal distantScaleProdFee;

	@Column(name = "Scale_Prod_Fee_Units")
	private String scaleProdFeeUnits;

	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Import_Datetime")
	private Date importDatetime;

	@Column(name = "Import_File_Name")
	private String importFileName;
    
	@Column(name = "Is_Presumed_Salary")
	private Integer isPresumedSalary; 

	@Column(name ="Presumed_Salary")
	private BigDecimal presumedSalary; 
	
	@Column(name = "Is_Deleted")
	private Integer deleted;

	@Column(name = "Update_Count")
	private Integer updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getContractUnionScheduleOccupationScaleId() {
		return contractUnionScheduleOccupationScaleId;
	}

	public void setContractUnionScheduleOccupationScaleId(Integer contractUnionScheduleOccupationScaleId) {
		this.contractUnionScheduleOccupationScaleId = contractUnionScheduleOccupationScaleId;
	}

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public String getProd() {
		return prod;
	}

	public void setProd(String prod) {
		this.prod = prod;
	}

	public Integer getContractTypeId() {
		return contractTypeId;
	}

	public void setContractTypeId(Integer contractTypeId) {
		this.contractTypeId = contractTypeId;
	}

	public BigDecimal getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(BigDecimal scaleRate) {
		this.scaleRate = scaleRate;
	}

	public BigDecimal getDistantScaleRate() {
		return distantScaleRate;
	}

	public void setDistantScaleRate(BigDecimal distantScaleRate) {
		this.distantScaleRate = distantScaleRate;
	}

	public String getRateUnits() {
		return rateUnits;
	}

	public void setRateUnits(String rateUnits) {
		this.rateUnits = rateUnits;
	}

	public BigDecimal getHourlyScaleRate() {
		return hourlyScaleRate;
	}

	public void setHourlyScaleRate(BigDecimal hourlyScaleRate) {
		this.hourlyScaleRate = hourlyScaleRate;
	}

	public BigDecimal getDistantHourlyScaleRate() {
		return distantHourlyScaleRate;
	}

	public void setDistantHourlyScaleRate(BigDecimal distantHourlyScaleRate) {
		this.distantHourlyScaleRate = distantHourlyScaleRate;
	}

	public BigDecimal getBenefitHourlyScaleRate() {
		return benefitHourlyScaleRate;
	}

	public void setBenefitHourlyScaleRate(BigDecimal benefitHourlyScaleRate) {
		this.benefitHourlyScaleRate = benefitHourlyScaleRate;
	}

	public BigDecimal getHourlyScaleOtRate() {
		return hourlyScaleOtRate;
	}

	public void setHourlyScaleOtRate(BigDecimal hourlyScaleOtRate) {
		this.hourlyScaleOtRate = hourlyScaleOtRate;
	}

	public BigDecimal getDistantHourlyScaleOtRate() {
		return distantHourlyScaleOtRate;
	}

	public void setDistantHourlyScaleOtRate(BigDecimal distantHourlyScaleOtRate) {
		this.distantHourlyScaleOtRate = distantHourlyScaleOtRate;
	}

	public BigDecimal getScaleProdFee() {
		return scaleProdFee;
	}

	public void setScaleProdFee(BigDecimal scaleProdFee) {
		this.scaleProdFee = scaleProdFee;
	}

	public BigDecimal getDistantScaleProdFee() {
		return distantScaleProdFee;
	}

	public void setDistantScaleProdFee(BigDecimal distantScaleProdFee) {
		this.distantScaleProdFee = distantScaleProdFee;
	}

	public String getScaleProdFeeUnits() {
		return scaleProdFeeUnits;
	}

	public void setScaleProdFeeUnits(String scaleProdFeeUnits) {
		this.scaleProdFeeUnits = scaleProdFeeUnits;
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

}
