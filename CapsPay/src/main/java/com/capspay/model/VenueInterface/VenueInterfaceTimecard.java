package com.capspay.model.VenueInterface;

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
@Table(name = "Vi_Interface_Timecard")
public class VenueInterfaceTimecard implements Serializable {

	private static final long serialVersionUID = -107205588556249412L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Interface_Timecard_Id")
	private Long interfaceTimecardId;

	@Column(name = "Interface_Batch_Id")
	private Long interfaceBatchId;
	
	@Column(name = "Work_Address_1")
	private String workAddress1;
	
	@Column(name = "Work_City")
	private String workCity;
	
	@Column(name = "Work_State")
	private String workState;
	
	@Column(name = "Work_Zip")
	private String workZip;
	
	@Column(name = "Work_Country")
	private String workCountry;
	
	@Column(name = "Work_Start_Date")
	private Date workStartDate;
	
	@Column(name = "Work_End_Date")
	private Date workEndDate;
	
	@Column(name = "Week_Start_Date")
	private Date weekStartDate;
	
	@Column(name = "Ssn")
	private String ssn;
	
	@Column(name = "Work_Department")
	private String workDepartment;
	
	@Column(name = "Work_Division")
	private String workDivision;
	
	@Column(name = "Project_Gl")
	private String projectGl;

	@Column(name = "Job_Gl")
	private String jobGl;
	
	@Column(name = "Client_Prod_Job_Num")
	private Long clientProdJobNumber;
	
	@Column(name = "Union_Code")
	private String unionCode;
	
	@Column(name = "Earnings_Code")
	private String earningsCode;
	
	@Column(name = "Performance_Type")
	private String performanceType;
	
	@Column(name = "Contract_Name")
	private String contractName;
	
	@Column(name = "Contract_Id")
	private Long contractId;
	
	@Column(name = "Worker_Comp_Type")
	private String workerCompType;
	
	@Column(name = "Paid_Rate")
	private BigDecimal paidRate;
	
	@Column(name = "Scale_Rate")
	private BigDecimal scaleRate;
	
	@Column(name = "Cost_Code")
	private String costCode;
	
	@Column(name = "Pay_Period")
	private String payPeriod;
	
	@Column(name = "Work_Units")
	private BigDecimal workUnits;
	
	@Column(name = "Time_In")
	private BigDecimal timeIn;
	
	@Column(name = "Meal1_Out")
	private BigDecimal meal1Out;
	
	@Column(name = "Meal1_In")
	private BigDecimal meal1In;
	
	@Column(name = "Meal2_Out")
	private BigDecimal meal2Out;
	
	@Column(name = "Meal2_In")
	private BigDecimal meal2In;
	
	@Column(name = "Time_Out")
	private BigDecimal timeOut;
	
	@Column(name = "Num_100_Hrs")
	private BigDecimal num100Hrs;
	
	@Column(name = "Num_150_Hrs")
	private BigDecimal num150Hrs;
	
	@Column(name = "Num_200_Hrs")
	private BigDecimal num200Hrs;
	
	@Column(name = "Num_Oth_Hrs")
	private BigDecimal numberOtherHours;
	
	@Column(name = "Oth_Multiplier")
	private BigDecimal otherMultiplier;
	
	@Column(name = "Per_Diem_Amount")
	private BigDecimal perDiemAmount;
	
	@Column(name = "Misc_Amount")
	private BigDecimal miscAmount;
	
	@Column(name = "Status")
	private String status;
	
	@Column(name = "Msg")
	private String message;
	
	@Column(name = "Is_Deduction")
	private Integer isDeduction;
	
	@Column(name = "Timecard_Header_Id")
	private Long timecardHeaderId;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Created_On")
	private Date createdDatetime;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;

	public Long getInterfaceTimecardId() {
		return interfaceTimecardId;
	}

	public void setInterfaceTimecardId(Long interfaceTimecardId) {
		this.interfaceTimecardId = interfaceTimecardId;
	}

	public Long getInterfaceBatchId() {
		return interfaceBatchId;
	}

	public void setInterfaceBatchId(Long interfaceBatchId) {
		this.interfaceBatchId = interfaceBatchId;
	}

	public String getWorkAddress1() {
		return workAddress1;
	}

	public void setWorkAddress1(String workAddress1) {
		this.workAddress1 = workAddress1;
	}

	public String getWorkCity() {
		return workCity;
	}

	public void setWorkCity(String workCity) {
		this.workCity = workCity;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public String getWorkZip() {
		return workZip;
	}

	public void setWorkZip(String workZip) {
		this.workZip = workZip;
	}

	public String getWorkCountry() {
		return workCountry;
	}

	public void setWorkCountry(String workCountry) {
		this.workCountry = workCountry;
	}

	public Date getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(Date workStartDate) {
		this.workStartDate = workStartDate;
	}

	public Date getWorkEndDate() {
		return workEndDate;
	}

	public void setWorkEndDate(Date workEndDate) {
		this.workEndDate = workEndDate;
	}

	public Date getWeekStartDate() {
		return weekStartDate;
	}

	public void setWeekStartDate(Date weekStartDate) {
		this.weekStartDate = weekStartDate;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getWorkDepartment() {
		return workDepartment;
	}

	public void setWorkDepartment(String workDepartment) {
		this.workDepartment = workDepartment;
	}

	public String getWorkDivision() {
		return workDivision;
	}

	public void setWorkDivision(String workDivision) {
		this.workDivision = workDivision;
	}

	public String getProjectGl() {
		return projectGl;
	}

	public void setProjectGl(String projectGl) {
		this.projectGl = projectGl;
	}

	public String getJobGl() {
		return jobGl;
	}

	public void setJobGl(String jobGl) {
		this.jobGl = jobGl;
	}

	public Long getClientProdJobNumber() {
		return clientProdJobNumber;
	}

	public void setClientProdJobNumber(Long clientProdJobNumber) {
		this.clientProdJobNumber = clientProdJobNumber;
	}

	public String getUnionCode() {
		return unionCode;
	}

	public void setUnionCode(String unionCode) {
		this.unionCode = unionCode;
	}

	public String getEarningsCode() {
		return earningsCode;
	}

	public void setEarningsCode(String earningsCode) {
		this.earningsCode = earningsCode;
	}

	public String getPerformanceType() {
		return performanceType;
	}

	public void setPerformanceType(String performanceType) {
		this.performanceType = performanceType;
	}

	public String getContractName() {
		return contractName;
	}

	public void setContractName(String contractName) {
		this.contractName = contractName;
	}

	public Long getContractId() {
		return contractId;
	}

	public void setContractId(Long contractId) {
		this.contractId = contractId;
	}

	public String getWorkerCompType() {
		return workerCompType;
	}

	public void setWorkerCompType(String workerCompType) {
		this.workerCompType = workerCompType;
	}

	public BigDecimal getPaidRate() {
		return paidRate;
	}

	public void setPaidRate(BigDecimal paidRate) {
		this.paidRate = paidRate;
	}

	public BigDecimal getScaleRate() {
		return scaleRate;
	}

	public void setScaleRate(BigDecimal scaleRate) {
		this.scaleRate = scaleRate;
	}

	public String getCostCode() {
		return costCode;
	}

	public void setCostCode(String costCode) {
		this.costCode = costCode;
	}

	public String getPayPeriod() {
		return payPeriod;
	}

	public void setPayPeriod(String payPeriod) {
		this.payPeriod = payPeriod;
	}

	public BigDecimal getWorkUnits() {
		return workUnits;
	}

	public void setWorkUnits(BigDecimal workUnits) {
		this.workUnits = workUnits;
	}

	public BigDecimal getTimeIn() {
		return timeIn;
	}

	public void setTimeIn(BigDecimal timeIn) {
		this.timeIn = timeIn;
	}

	public BigDecimal getMeal1Out() {
		return meal1Out;
	}

	public void setMeal1Out(BigDecimal meal1Out) {
		this.meal1Out = meal1Out;
	}

	public BigDecimal getMeal1In() {
		return meal1In;
	}

	public void setMeal1In(BigDecimal meal1In) {
		this.meal1In = meal1In;
	}

	public BigDecimal getMeal2Out() {
		return meal2Out;
	}

	public void setMeal2Out(BigDecimal meal2Out) {
		this.meal2Out = meal2Out;
	}

	public BigDecimal getMeal2In() {
		return meal2In;
	}

	public void setMeal2In(BigDecimal meal2In) {
		this.meal2In = meal2In;
	}

	public BigDecimal getTimeOut() {
		return timeOut;
	}

	public void setTimeOut(BigDecimal timeOut) {
		this.timeOut = timeOut;
	}

	public BigDecimal getNum100Hrs() {
		return num100Hrs;
	}

	public void setNum100Hrs(BigDecimal num100Hrs) {
		this.num100Hrs = num100Hrs;
	}

	public BigDecimal getNum150Hrs() {
		return num150Hrs;
	}

	public void setNum150Hrs(BigDecimal num150Hrs) {
		this.num150Hrs = num150Hrs;
	}

	public BigDecimal getNum200Hrs() {
		return num200Hrs;
	}

	public void setNum200Hrs(BigDecimal num200Hrs) {
		this.num200Hrs = num200Hrs;
	}

	public BigDecimal getNumberOtherHours() {
		return numberOtherHours;
	}

	public void setNumberOtherHours(BigDecimal numberOtherHours) {
		this.numberOtherHours = numberOtherHours;
	}

	public BigDecimal getOtherMultiplier() {
		return otherMultiplier;
	}

	public void setOtherMultiplier(BigDecimal otherMultiplier) {
		this.otherMultiplier = otherMultiplier;
	}

	public BigDecimal getPerDiemAmount() {
		return perDiemAmount;
	}

	public void setPerDiemAmount(BigDecimal perDiemAmount) {
		this.perDiemAmount = perDiemAmount;
	}

	public BigDecimal getMiscAmount() {
		return miscAmount;
	}

	public void setMiscAmount(BigDecimal miscAmount) {
		this.miscAmount = miscAmount;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public String getMessage() {
		return message;
	}

	public void setMessage(String message) {
		this.message = message;
	}

	public Integer getIsDeduction() {
		return isDeduction;
	}

	public void setIsDeduction(Integer isDeduction) {
		this.isDeduction = isDeduction;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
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

	public Date getCreatedDatetime() {
		return createdDatetime;
	}

	public void setCreatedDatetime(Date createdDatetime) {
		this.createdDatetime = createdDatetime;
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
