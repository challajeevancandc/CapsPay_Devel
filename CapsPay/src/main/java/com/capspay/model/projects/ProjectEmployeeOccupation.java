package com.capspay.model.projects;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.Table;

import org.hibernate.annotations.ColumnDefault;

@Entity
@Table(name = "Em_Occupation")
public class ProjectEmployeeOccupation implements Serializable {

	private static final long serialVersionUID = -9188204149814174784L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Occupation_Id")
	private Integer occupationId;
	
	@Column(name = "Project_Employee_Id")
	private Integer projectEmployeeId;
	
	@Column(name = "Schedule_Occupation_Id")
	private Integer contractUnionScheduleOccupationId;
	
	@Column(name = "Effective_Date")
	private String effectiveDate;
	
	@Column(name = "Pay_Rate")
	@ColumnDefault("0.00")
	private BigDecimal payRate;
	
	@Column(name = "Distant_Pay_Rate")
	@ColumnDefault("0.00")
	private BigDecimal distantPayRate;
	
	@Column(name = "Rate_Units")
	private String rateUnits;
	
	@Column(name = "Hourly_Pay_Rate")
	@ColumnDefault("0.00")
	private BigDecimal hourlyPayRate;
	
	@Column(name = "Distant_Hourly_Pay_Rate")
	@ColumnDefault("0.00")
	private BigDecimal distantHourlyPayRate;
	
	@Column(name = "Is_Pay_Premium_Ot")
	@ColumnDefault("0")
	private Integer isPayPremiumOT;
	
	@Column(name = "Ot_Premium_Based_On")
	@ColumnDefault("0.00")
	private BigDecimal payPremiumOTBasedOn;
	
	@Column(name = "Distant_Ot_Premium_Based_On")
	@ColumnDefault("0.00")
	private BigDecimal distantPayPremiumOTBasedOn;
	
	@Column(name = "Hourly_Ot_Rate")
	@ColumnDefault("0.00")
	private BigDecimal hourlyOTRate;
	
	@Column(name = "Distant_Hourly_Ot_Rate")
	@ColumnDefault("0.00")
	private BigDecimal distantHourlyOTRate;
	
	@Column(name = "Min_Call_Hrs")
	@ColumnDefault("0.00")
	private BigDecimal minimumCallHours;
	
	@Column(name = "Guarantee_Hours")
	@ColumnDefault("0.00")
	private BigDecimal guaranteeHours;
	
	@Column(name = "Distant_Guarantee_Hours")
	@ColumnDefault("0.00")
	private BigDecimal distantGuaranteeHours;
	
	@Column(name = "Guarantee_Days")
	@ColumnDefault("0")
	private Integer guaranteeDays;
	
	@Column(name = "Distant_Guarantee_Days")
	@ColumnDefault("0")
	private Integer distantGuaranteeDays;
	
	@Column(name = "Prod_Fee")
	@ColumnDefault("0.00")
	private BigDecimal productionFee;
	
	@Column(name = "Distant_Prod_Fee")
	@ColumnDefault("0.00")
	private BigDecimal distantProductionFee;
	
	@Column(name = "Prod_Fee_Cap")
	@ColumnDefault("0.00")
	private BigDecimal productionFeeCap;
	
	@Column(name = "Distant_Prod_Fee_Cap")
	@ColumnDefault("0.00")
	private BigDecimal distantProductionFeeCap;
	
	@Column(name = "Prod_Fee_Units")
	@ColumnDefault("0.00")
	private String productionFeeUnits;
	
	@Column(name = "Tk1_Default")
	private String tk1Default;
	
	@Column(name = "Tk2_Default")
	private String tk2Default;
	
	@Column(name = "Tk3_Default")
	private String tk3Default;
	
	@Column(name = "Tk4_Default")
	private String tk4Default;
	
	@Column(name = "Tk5_Default")
	private String tk5Default;
	
	@Column(name = "Tk6_Default")
	private String tk6Default;
	
	@Column(name = "Tk7_Default")
	private String tk7Default;
	
	@Column(name = "Tk8_Default")
	private String tk8Default;
	
	@Column(name = "Tk9_Default")
	private String tk9Default;
	
	@Column(name = "Tk10_Default")
	private String tk10Default;
	
	@Column(name = "Distant_Tk1_Default")
	private String distantTk1Default;
	
	@Column(name = "Distant_Tk2_Default")
	private String distantTk2Default;
	
	@Column(name = "Distant_Tk3_Default")
	private String distantTk3Default;
	
	@Column(name = "Distant_Tk4_Default")
	private String distantTk4Default;
	
	@Column(name = "Distant_Tk5_Default")
	private String distantTk5Default;
	
	@Column(name = "Distant_Tk6_Default")
	private String distantTk6Default;
	
	@Column(name = "Distant_Tk7_Default")
	private String distantTk7Default;
	
	@Column(name = "Distant_Tk8_Default")
	private String distantTk8Default;
	
	@Column(name = "Distant_Tk9_Default")
	private String distantTk9Default;
	
	@Column(name = "Distant_Tk10_Default")
	private String distantTk10Default;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;

	public Integer getOccupationId() {
		return occupationId;
	}

	public void setOccupationId(Integer occupationId) {
		this.occupationId = occupationId;
	}

	public Integer getProjectEmployeeId() {
		return projectEmployeeId;
	}

	public void setProjectEmployeeId(Integer projectEmployeeId) {
		this.projectEmployeeId = projectEmployeeId;
	}

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(
			Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public BigDecimal getPayRate() {
		return payRate;
	}

	public void setPayRate(BigDecimal payRate) {
		this.payRate = payRate;
	}

	public BigDecimal getDistantPayRate() {
		return distantPayRate;
	}

	public void setDistantPayRate(BigDecimal distantPayRate) {
		this.distantPayRate = distantPayRate;
	}

	public String getRateUnits() {
		return rateUnits;
	}

	public void setRateUnits(String rateUnits) {
		this.rateUnits = rateUnits;
	}

	public BigDecimal getHourlyPayRate() {
		return hourlyPayRate;
	}

	public void setHourlyPayRate(BigDecimal hourlyPayRate) {
		this.hourlyPayRate = hourlyPayRate;
	}

	public BigDecimal getDistantHourlyPayRate() {
		return distantHourlyPayRate;
	}

	public void setDistantHourlyPayRate(BigDecimal distantHourlyPayRate) {
		this.distantHourlyPayRate = distantHourlyPayRate;
	}

	public Integer getIsPayPremiumOT() {
		return isPayPremiumOT;
	}

	public void setIsPayPremiumOT(Integer isPayPremiumOT) {
		this.isPayPremiumOT = isPayPremiumOT;
	}

	public BigDecimal getPayPremiumOTBasedOn() {
		return payPremiumOTBasedOn;
	}

	public void setPayPremiumOTBasedOn(BigDecimal payPremiumOTBasedOn) {
		this.payPremiumOTBasedOn = payPremiumOTBasedOn;
	}

	public BigDecimal getDistantPayPremiumOTBasedOn() {
		return distantPayPremiumOTBasedOn;
	}

	public void setDistantPayPremiumOTBasedOn(
			BigDecimal distantPayPremiumOTBasedOn) {
		this.distantPayPremiumOTBasedOn = distantPayPremiumOTBasedOn;
	}

	public BigDecimal getHourlyOTRate() {
		return hourlyOTRate;
	}

	public void setHourlyOTRate(BigDecimal hourlyOTRate) {
		this.hourlyOTRate = hourlyOTRate;
	}

	public BigDecimal getDistantHourlyOTRate() {
		return distantHourlyOTRate;
	}

	public void setDistantHourlyOTRate(BigDecimal distantHourlyOTRate) {
		this.distantHourlyOTRate = distantHourlyOTRate;
	}

	public BigDecimal getMinimumCallHours() {
		return minimumCallHours;
	}

	public void setMinimumCallHours(BigDecimal minimumCallHours) {
		this.minimumCallHours = minimumCallHours;
	}

	public BigDecimal getGuaranteeHours() {
		return guaranteeHours;
	}

	public void setGuaranteeHours(BigDecimal guaranteeHours) {
		this.guaranteeHours = guaranteeHours;
	}

	public BigDecimal getDistantGuaranteeHours() {
		return distantGuaranteeHours;
	}

	public void setDistantGuaranteeHours(BigDecimal distantGuaranteeHours) {
		this.distantGuaranteeHours = distantGuaranteeHours;
	}

	public Integer getGuaranteeDays() {
		return guaranteeDays;
	}

	public void setGuaranteeDays(Integer guaranteeDays) {
		this.guaranteeDays = guaranteeDays;
	}

	public Integer getDistantGuaranteeDays() {
		return distantGuaranteeDays;
	}

	public void setDistantGuaranteeDays(Integer distantGuaranteeDays) {
		this.distantGuaranteeDays = distantGuaranteeDays;
	}

	public BigDecimal getProductionFee() {
		return productionFee;
	}

	public void setProductionFee(BigDecimal productionFee) {
		this.productionFee = productionFee;
	}

	public BigDecimal getDistantProductionFee() {
		return distantProductionFee;
	}

	public void setDistantProductionFee(BigDecimal distantProductionFee) {
		this.distantProductionFee = distantProductionFee;
	}

	public BigDecimal getProductionFeeCap() {
		return productionFeeCap;
	}

	public void setProductionFeeCap(BigDecimal productionFeeCap) {
		this.productionFeeCap = productionFeeCap;
	}

	public BigDecimal getDistantProductionFeeCap() {
		return distantProductionFeeCap;
	}

	public void setDistantProductionFeeCap(BigDecimal distantProductionFeeCap) {
		this.distantProductionFeeCap = distantProductionFeeCap;
	}

	public String getProductionFeeUnits() {
		return productionFeeUnits;
	}

	public void setProductionFeeUnits(String productionFeeUnits) {
		this.productionFeeUnits = productionFeeUnits;
	}

	public String getTk1Default() {
		return tk1Default;
	}

	public void setTk1Default(String tk1Default) {
		this.tk1Default = tk1Default;
	}

	public String getTk2Default() {
		return tk2Default;
	}

	public void setTk2Default(String tk2Default) {
		this.tk2Default = tk2Default;
	}

	public String getTk3Default() {
		return tk3Default;
	}

	public void setTk3Default(String tk3Default) {
		this.tk3Default = tk3Default;
	}

	public String getTk4Default() {
		return tk4Default;
	}

	public void setTk4Default(String tk4Default) {
		this.tk4Default = tk4Default;
	}

	public String getTk5Default() {
		return tk5Default;
	}

	public void setTk5Default(String tk5Default) {
		this.tk5Default = tk5Default;
	}

	public String getTk6Default() {
		return tk6Default;
	}

	public void setTk6Default(String tk6Default) {
		this.tk6Default = tk6Default;
	}

	public String getTk7Default() {
		return tk7Default;
	}

	public void setTk7Default(String tk7Default) {
		this.tk7Default = tk7Default;
	}

	public String getTk8Default() {
		return tk8Default;
	}

	public void setTk8Default(String tk8Default) {
		this.tk8Default = tk8Default;
	}

	public String getTk9Default() {
		return tk9Default;
	}

	public void setTk9Default(String tk9Default) {
		this.tk9Default = tk9Default;
	}

	public String getTk10Default() {
		return tk10Default;
	}

	public void setTk10Default(String tk10Default) {
		this.tk10Default = tk10Default;
	}

	public String getDistantTk1Default() {
		return distantTk1Default;
	}

	public void setDistantTk1Default(String distantTk1Default) {
		this.distantTk1Default = distantTk1Default;
	}

	public String getDistantTk2Default() {
		return distantTk2Default;
	}

	public void setDistantTk2Default(String distantTk2Default) {
		this.distantTk2Default = distantTk2Default;
	}

	public String getDistantTk3Default() {
		return distantTk3Default;
	}

	public void setDistantTk3Default(String distantTk3Default) {
		this.distantTk3Default = distantTk3Default;
	}

	public String getDistantTk4Default() {
		return distantTk4Default;
	}

	public void setDistantTk4Default(String distantTk4Default) {
		this.distantTk4Default = distantTk4Default;
	}

	public String getDistantTk5Default() {
		return distantTk5Default;
	}

	public void setDistantTk5Default(String distantTk5Default) {
		this.distantTk5Default = distantTk5Default;
	}

	public String getDistantTk6Default() {
		return distantTk6Default;
	}

	public void setDistantTk6Default(String distantTk6Default) {
		this.distantTk6Default = distantTk6Default;
	}

	public String getDistantTk7Default() {
		return distantTk7Default;
	}

	public void setDistantTk7Default(String distantTk7Default) {
		this.distantTk7Default = distantTk7Default;
	}

	public String getDistantTk8Default() {
		return distantTk8Default;
	}

	public void setDistantTk8Default(String distantTk8Default) {
		this.distantTk8Default = distantTk8Default;
	}

	public String getDistantTk9Default() {
		return distantTk9Default;
	}

	public void setDistantTk9Default(String distantTk9Default) {
		this.distantTk9Default = distantTk9Default;
	}

	public String getDistantTk10Default() {
		return distantTk10Default;
	}

	public void setDistantTk10Default(String distantTk10Default) {
		this.distantTk10Default = distantTk10Default;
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
