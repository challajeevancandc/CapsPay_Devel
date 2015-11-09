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
	                      		+ "AND s.deleted = 0 ORDER BY s.contractType, s.prod, s.effectiveDate ")  	    
})

@Entity
@Table(name = "hg_scale_rate")
public class ContractUnionScheduleOccupationScale implements Serializable {

	private static final long serialVersionUID = 7676544399357183838L;

	public static final String GET_CONTRACT_UNION_SCHEDULE_OCCUPATION_SCALE_LIST = "ContractUnionScheduleOccupationScale.getContractUnionScheduleOccupationScaleList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idScale_rate")
	private Long contractUnionScheduleOccupationScaleId;
	
	@Column(name = "idScheduleOccupation")
	private Long contractUnionScheduleOccupationId;
	
	@Column(name = "prod")
	private String prod;
	
	@Column(name = "contract_type")
	private String contractType;
	
	@Column(name = "scale_rate", precision = 20, scale = 6)
	private BigDecimal scaleRate;
	
	@Column(name = "distant_scale_rate", precision = 20, scale = 6)
	private BigDecimal distantScaleRate;
	
	@Column(name = "rate_units")
	private String rateUnits;
	
	@Column(name = "hourly_scale_rate", precision = 20, scale = 6)
	private BigDecimal hourlyScaleRate;
	
	@Column(name = "distant_hourly_scale_rate", precision = 20, scale = 6)
	private BigDecimal distantHourlyScaleRate;
	
	@Column(name = "benefit_hourly_scale_rate", precision = 20, scale = 6)
	private BigDecimal benefitHourlyScaleRate;
	
	@Column(name = "hourly_scale_OT_rate", precision = 9, scale = 2)
	private BigDecimal hourlyScaleOtRate;
	
	@Column(name = "distant_hourly_scale_OT_rate", precision = 9, scale = 2)
	private BigDecimal distantHourlyScaleOtRate;
	
	@Column(name = "scale_prod_fee", precision = 9, scale = 2)
	private BigDecimal scaleProdFee;
	
	@Column(name = "distant_scale_prod_fee", precision = 9, scale = 2)
	private BigDecimal distantScaleProdFee;
	
	@Column(name = "scale_prod_fee_units")
	private String scaleProdFeeUnits;
	
	@Column(name = "effective_date")
	private String effectiveDate;
	
	@Column(name = "import_datetime")
	private Date importDatetime;
	
	@Column(name = "import_file_name")
	private String importFileName;
	
	@Column(name = "Deleted")
	private Integer deleted = 0;
	
	@Column(name = "update_count")
	private Integer updateCount = 0;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();
	
	@Column(name = "update_user")
	private Long updateUser;

	public Long getContractUnionScheduleOccupationScaleId() {
		return contractUnionScheduleOccupationScaleId;
	}

	public void setContractUnionScheduleOccupationScaleId(Long contractUnionScheduleOccupationScaleId) {
		this.contractUnionScheduleOccupationScaleId = contractUnionScheduleOccupationScaleId;
	}

	public Long getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(Long contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public String getProd() {
		return prod;
	}

	public void setProd(String prod) {
		this.prod = prod;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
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
