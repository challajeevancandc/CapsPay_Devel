package com.capspay.dto.eor;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class BillingDto implements Serializable {

	private static final long serialVersionUID = -194850045130829917L;

	private Long timecardBillingId;
	private Long timecardHeaderId;
	private String lineType;
	private Integer taxTypeId;
	private Integer deductionTypeId;
	private Integer feeTypeId;
	private Integer fringeLineId;
	private Integer wcCodeId;
	private Integer contractUnionScheduleOccupationId;
	private String workDate;
	private String workState;
	private Integer isFlat;
	private BigDecimal amountBilledOn;
	private BigDecimal taxableAmount;
	private BigDecimal taxRate;
	private String calculateBy;
	private BigDecimal amount;
	private String description;
	private String country;
	private String state;
	private Integer clientProductionJobNumberId;
	private String tk1ValueFringe;
	private String tk1Value;
	private String tk2Value;
	private String tk3Value;
	private String tk4Value;
	private String tk5Value;
	private String tk6Value;
	private String tk7Value;
	private String tk8Value;
	private String tk9Value;
	private String tk10Value;
	private String tkWorkState;
	private Integer deleted;
	private Integer updateCount;
	private Date createDatetime;
	private Date updateDatetime;
	private Integer updateUser;
	private Integer tempId;
	private String userId;
	private String firstName;
	private String lastName;
	private String ssn;
	private String scheduleOccupation;
	private String taxTypeDescription;
	private String taxType;
	private Integer projectId;
	private Integer clientId;
	private String feeType;
	private Integer contractUnionScheduleId;
	private String productionJobNumber;
	private String occupationCode;
	private Integer fringeRuleId;
	private String fringeType;
	private String wcCode;
	private String deductionType;
	private String clientProductionJobNumber;
	/*private Integer line = 1;*/
	private String calculateByDescription;
	
	private Long billingTaxId;
	private Long billingFeeId;
	private Long billingDeductionId;
	private Long billingFringeId;
	private Long billingWorkersCompId;
	private String lineTypeDescription;
	
	private Integer wcStateId;
	private Long invoiceGroupId;
	
	public Long getTimecardBillingId() {
		return timecardBillingId;
	}

	public void setTimecardBillingId(Long timecardBillingId) {
		this.timecardBillingId = timecardBillingId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public String getLineType() {
		return lineType;
	}

	public void setLineType(String lineType) {
		this.lineType = lineType;
	}

	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public Integer getDeductionTypeId() {
		return deductionTypeId;
	}

	public void setDeductionTypeId(Integer deductionTypeId) {
		this.deductionTypeId = deductionTypeId;
	}

	public Integer getFeeTypeId() {
		return feeTypeId;
	}

	public void setFeeTypeId(Integer feeTypeId) {
		this.feeTypeId = feeTypeId;
	}

	public Integer getFringeLineId() {
		return fringeLineId;
	}

	public void setFringeLineId(Integer fringeLineId) {
		this.fringeLineId = fringeLineId;
	}

	public Integer getWcCodeId() {
		return wcCodeId;
	}

	public void setWcCodeId(Integer wcCodeId) {
		this.wcCodeId = wcCodeId;
	}

	public Integer getContractUnionScheduleOccupationId() {
		return contractUnionScheduleOccupationId;
	}

	public void setContractUnionScheduleOccupationId(Integer contractUnionScheduleOccupationId) {
		this.contractUnionScheduleOccupationId = contractUnionScheduleOccupationId;
	}

	public String getWorkDate() {
		return workDate;
	}

	public void setWorkDate(String workDate) {
		this.workDate = workDate;
	}

	public String getWorkState() {
		return workState;
	}

	public void setWorkState(String workState) {
		this.workState = workState;
	}

	public Integer getIsFlat() {
		return isFlat;
	}

	public void setIsFlat(Integer isFlat) {
		this.isFlat = isFlat;
	}

	public BigDecimal getAmountBilledOn() {
		return amountBilledOn;
	}

	public void setAmountBilledOn(BigDecimal amountBilledOn) {
		this.amountBilledOn = amountBilledOn;
	}

	public BigDecimal getTaxableAmount() {
		return taxableAmount;
	}

	public void setTaxableAmount(BigDecimal taxableAmount) {
		this.taxableAmount = taxableAmount;
	}

	public BigDecimal getTaxRate() {
		return taxRate;
	}

	public void setTaxRate(BigDecimal taxRate) {
		this.taxRate = taxRate;
	}

	public String getCalculateBy() {
		return calculateBy;
	}

	public void setCalculateBy(String calculateBy) {
		this.calculateBy = calculateBy;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getCountry() {
		return country;
	}

	public void setCountry(String country) {
		this.country = country;
	}

	public String getState() {
		return state;
	}

	public void setState(String state) {
		this.state = state;
	}

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public String getTk1ValueFringe() {
		return tk1ValueFringe;
	}

	public void setTk1ValueFringe(String tk1ValueFringe) {
		this.tk1ValueFringe = tk1ValueFringe;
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

	public String getTkWorkState() {
		return tkWorkState;
	}

	public void setTkWorkState(String tkWorkState) {
		this.tkWorkState = tkWorkState;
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

	public Integer getTempId() {
		return tempId;
	}

	public void setTempId(Integer tempId) {
		this.tempId = tempId;
	}

	public String getUserId() {
		return userId;
	}

	public void setUserId(String userId) {
		this.userId = userId;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getScheduleOccupation() {
		return scheduleOccupation;
	}

	public void setScheduleOccupation(String scheduleOccupation) {
		this.scheduleOccupation = scheduleOccupation;
	}

	public String getTaxTypeDescription() {
		return taxTypeDescription;
	}

	public void setTaxTypeDescription(String taxTypeDescription) {
		this.taxTypeDescription = taxTypeDescription;
	}

	public String getTaxType() {
		return taxType;
	}

	public void setTaxType(String taxType) {
		this.taxType = taxType;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public String getFeeType() {
		return feeType;
	}

	public void setFeeType(String feeType) {
		this.feeType = feeType;
	}

	public Integer getContractUnionScheduleId() {
		return contractUnionScheduleId;
	}

	public void setContractUnionScheduleId(Integer contractUnionScheduleId) {
		this.contractUnionScheduleId = contractUnionScheduleId;
	}

	public String getProductionJobNumber() {
		return productionJobNumber;
	}

	public void setProductionJobNumber(String productionJobNumber) {
		this.productionJobNumber = productionJobNumber;
	}

	public String getOccupationCode() {
		return occupationCode;
	}

	public void setOccupationCode(String occupationCode) {
		this.occupationCode = occupationCode;
	}

	public Integer getFringeRuleId() {
		return fringeRuleId;
	}

	public void setFringeRuleId(Integer fringeRuleId) {
		this.fringeRuleId = fringeRuleId;
	}

	public String getFringeType() {
		return fringeType;
	}

	public void setFringeType(String fringeType) {
		this.fringeType = fringeType;
	}

	public String getWcCode() {
		return wcCode;
	}

	public void setWcCode(String wcCode) {
		this.wcCode = wcCode;
	}

	public String getDeductionType() {
		return deductionType;
	}

	public void setDeductionType(String deductionType) {
		this.deductionType = deductionType;
	}

	public String getClientProductionJobNumber() {
		return clientProductionJobNumber;
	}

	public void setClientProductionJobNumber(String clientProductionJobNumber) {
		this.clientProductionJobNumber = clientProductionJobNumber;
	}

/*	public Integer getLine() {
		return line;
	}

	public void setLine(Integer line) {
		this.line = line;
	}*/

	public String getCalculateByDescription() {
		return calculateByDescription;
	}

	public void setCalculateByDescription(String calculateByDescription) {
		this.calculateByDescription = calculateByDescription;
	}

	public Long getBillingTaxId() {
		return billingTaxId;
	}

	public void setBillingTaxId(Long billingTaxId) {
		this.billingTaxId = billingTaxId;
	}

	public Long getBillingFeeId() {
		return billingFeeId;
	}

	public void setBillingFeeId(Long billingFeeId) {
		this.billingFeeId = billingFeeId;
	}

	public Long getBillingDeductionId() {
		return billingDeductionId;
	}

	public void setBillingDeductionId(Long billingDeductionId) {
		this.billingDeductionId = billingDeductionId;
	}

	public Long getBillingFringeId() {
		return billingFringeId;
	}

	public void setBillingFringeId(Long billingFringeId) {
		this.billingFringeId = billingFringeId;
	}

	public Long getBillingWorkersCompId() {
		return billingWorkersCompId;
	}

	public void setBillingWorkersCompId(Long billingWorkersCompId) {
		this.billingWorkersCompId = billingWorkersCompId;
	}

	public String getLineTypeDescription() {
		return lineTypeDescription;
	}

	public void setLineTypeDescription(String lineTypeDescription) {
		this.lineTypeDescription = lineTypeDescription;
	}

	public Integer getWcStateId() {
		return wcStateId;
	}

	public void setWcStateId(Integer wcStateId) {
		this.wcStateId = wcStateId;
	}

	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}
	
}
