package com.capspay.model.eor;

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
@Table(name = "Eo_Eor_Employee_Deduction")
public class EorEmployeeDeduction implements Serializable {

	private static final long serialVersionUID = 4960998797139744751L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Eor_Employee_Deduction_Id")
	private Integer eorEmployeeDeductionId;
	
	@Column(name = "Eor_Employee_Id")
	private Integer eorEmployeeId;
	
	@Column(name = "Deduction_Type_Id")
	private Integer deductionTypeId;
	
	@Column(name = "Union_Contract_Id")
	private Integer contractUnionId;
	
	@Column(name = "Union_Local_Id")
	private Integer unionLocalId;
	
	@Column(name = "Description")
	private String description;
	
	@Column(name = "Is_Billable_Deduction")
	private Integer isBillableDeduction;
	
	@Column(name = "Client_Id")
	private Integer clientId;
	
	@Column(name = "Is_Restrict_To_Client_Parent")
	private Integer isRestrictToClientParent;
	
	@Column(name = "Invoice_Group_Id")
	private Long invoiceGroupId;
	
	@Column(name = "Tk1_Val")
	private String tk1Value;
	
	@Column(name = "Tk2_Val")
	private String tk2Value;
	
	@Column(name = "Tk3_Val")
	private String tk3Value;
	
	@Column(name = "Tk4_Val")
	private String tk4Value;
	
	@Column(name = "Tk5_Val")
	private String tk5Value;
	
	@Column(name = "Tk6_Val")
	private String tk6Value;
	
	@Column(name = "Tk7_Val")
	private String tk7Value;
	
	@Column(name = "Tk8_Val")
	private String tk8Value;
	
	@Column(name = "Tk9_Val")
	private String tk9Value;
	
	@Column(name = "Tk10_Val")
	private String tk10Value;
	
	@Column(name = "Calc_By")
	private String calculateBy;
	
	@Column(name = "Calc_On")
	private String calculateOn;
	
	@Column(name = "Calc_Rate")
	private BigDecimal calculateRate;
	
	@Column(name = "Pay_Cycle")
	private String payCycle;
	
	@Column(name = "Cap_Lifetime_Amt")
	private BigDecimal capLifetimeAmount;
	
	@Column(name = "Cap_Ytd_Amt")
	private BigDecimal capYtdAmount;
	
	@Column(name = "Cap_Work_Period_Amt")
	private BigDecimal capWorkPeriodAmount;
	
	@Column(name = "Cap_Month_Amt")
	private BigDecimal capMonthAmount;
	
	@Column(name = "Cap_Check_Amt")
	private BigDecimal capCheckAmount;
	
	@Column(name = "Pr_Vendor_Id")
	private Integer vendorId;
	
	@Column(name = "bank_route")
	private String bankRoute;
	
	@Column(name = "Net_Check_Min")
	private BigDecimal netCheckMinimum;
	
	@Column(name = "Inactive_Reason")
	private String inActiveReason;
	
	@Column(name = "Priority")
	private Integer priority;
	
	@Column(name = "Effective_Date")
	private String effectiveDate;
	
	@Column(name = "Cap_Ytd_Catchup_Amt")
	private BigDecimal capYtdCatchupAmount;
	
	@Column(name = "Is_Zero_Net")
	private Integer isZeroNet;
	
	@Column(name = "Emp_Match_Pct")
	private BigDecimal employeeMatchPercent;
	
	@Column(name = "Emp_Match_Amt")
	private BigDecimal employeeMatchAmount;
	
	@Column(name = "Is_Active")
	private Integer isActive;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Last_Payroll_Input_Id")
	private Long lastPayrollInputId;

	@Column(name = "Wire_Template_Id")
    private String wireTemplateId;

	@Column(name = "Is_Allow_401K_CatchUp")
	private Integer isAllow401KCatchUp;

	@Column(name = "Is_Highly_Compensated")
	private Integer isHighlyCompensated;

	public Integer getEorEmployeeDeductionId() {
		return eorEmployeeDeductionId;
	}

	public void setEorEmployeeDeductionId(Integer eorEmployeeDeductionId) {
		this.eorEmployeeDeductionId = eorEmployeeDeductionId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public Integer getDeductionTypeId() {
		return deductionTypeId;
	}

	public void setDeductionTypeId(Integer deductionTypeId) {
		this.deductionTypeId = deductionTypeId;
	}

	public Integer getContractUnionId() {
		return contractUnionId;
	}

	public void setContractUnionId(Integer contractUnionId) {
		this.contractUnionId = contractUnionId;
	}

	public Integer getUnionLocalId() {
		return unionLocalId;
	}

	public void setUnionLocalId(Integer unionLocalId) {
		this.unionLocalId = unionLocalId;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public Integer getIsBillableDeduction() {
		return isBillableDeduction;
	}

	public void setIsBillableDeduction(Integer isBillableDeduction) {
		this.isBillableDeduction = isBillableDeduction;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getTk1Value() {
		return tk1Value;
	}

	public void setTk1Value(String tk1Value) {
		this.tk1Value = tk1Value;
	}

	public String getTk2Value() {
		return tk2Value;
	}

	public void setTk2Value(String tk2Value) {
		this.tk2Value = tk2Value;
	}

	public String getTk3Value() {
		return tk3Value;
	}

	public void setTk3Value(String tk3Value) {
		this.tk3Value = tk3Value;
	}

	public String getTk4Value() {
		return tk4Value;
	}

	public void setTk4Value(String tk4Value) {
		this.tk4Value = tk4Value;
	}

	public String getTk5Value() {
		return tk5Value;
	}

	public void setTk5Value(String tk5Value) {
		this.tk5Value = tk5Value;
	}

	public String getTk6Value() {
		return tk6Value;
	}

	public void setTk6Value(String tk6Value) {
		this.tk6Value = tk6Value;
	}

	public String getTk7Value() {
		return tk7Value;
	}

	public void setTk7Value(String tk7Value) {
		this.tk7Value = tk7Value;
	}

	public String getTk8Value() {
		return tk8Value;
	}

	public void setTk8Value(String tk8Value) {
		this.tk8Value = tk8Value;
	}

	public String getTk9Value() {
		return tk9Value;
	}

	public void setTk9Value(String tk9Value) {
		this.tk9Value = tk9Value;
	}

	public String getTk10Value() {
		return tk10Value;
	}

	public void setTk10Value(String tk10Value) {
		this.tk10Value = tk10Value;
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

	public String getPayCycle() {
		return payCycle;
	}

	public void setPayCycle(String payCycle) {
		this.payCycle = payCycle;
	}

	public BigDecimal getCapLifetimeAmount() {
		return capLifetimeAmount;
	}

	public void setCapLifetimeAmount(BigDecimal capLifetimeAmount) {
		this.capLifetimeAmount = capLifetimeAmount;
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

	public Integer getVendorId() {
		return vendorId;
	}

	public void setVendorId(Integer vendorId) {
		this.vendorId = vendorId;
	}

	public String getBankRoute() {
		return bankRoute;
	}

	public void setBankRoute(String bankRoute) {
		this.bankRoute = bankRoute;
	}

	public BigDecimal getNetCheckMinimum() {
		return netCheckMinimum;
	}

	public void setNetCheckMinimum(BigDecimal netCheckMinimum) {
		this.netCheckMinimum = netCheckMinimum;
	}

	public String getInActiveReason() {
		return inActiveReason;
	}

	public void setInActiveReason(String inActiveReason) {
		this.inActiveReason = inActiveReason;
	}

	public Integer getPriority() {
		return priority;
	}

	public void setPriority(Integer priority) {
		this.priority = priority;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public BigDecimal getCapYtdCatchupAmount() {
		return capYtdCatchupAmount;
	}

	public void setCapYtdCatchupAmount(BigDecimal capYtdCatchupAmount) {
		this.capYtdCatchupAmount = capYtdCatchupAmount;
	}

	public Integer getIsZeroNet() {
		return isZeroNet;
	}

	public void setIsZeroNet(Integer isZeroNet) {
		this.isZeroNet = isZeroNet;
	}

	public BigDecimal getEmployeeMatchPercent() {
		return employeeMatchPercent;
	}

	public void setEmployeeMatchPercent(BigDecimal employeeMatchPercent) {
		this.employeeMatchPercent = employeeMatchPercent;
	}

	public BigDecimal getEmployeeMatchAmount() {
		return employeeMatchAmount;
	}

	public void setEmployeeMatchAmount(BigDecimal employeeMatchAmount) {
		this.employeeMatchAmount = employeeMatchAmount;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getIsRestrictToClientParent() {
		return isRestrictToClientParent;
	}

	public void setIsRestrictToClientParent(Integer isRestrictToClientParent) {
		this.isRestrictToClientParent = isRestrictToClientParent;
	}

	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}

	public String getWireTemplateId() {return wireTemplateId;}

	public void setWireTemplateId(String wireTemplateId) {this.wireTemplateId = wireTemplateId;}

	public Integer getIsAllow401KCatchUp() {
		return isAllow401KCatchUp;
	}

	public void setIsAllow401KCatchUp(Integer isAllow401KCatchUp) {
		this.isAllow401KCatchUp = isAllow401KCatchUp;
	}

	public Integer getIsHighlyCompensated() {
		return isHighlyCompensated;
	}

	public void setIsHighlyCompensated(Integer isHighlyCompensated) {
		this.isHighlyCompensated = isHighlyCompensated;
	}

}