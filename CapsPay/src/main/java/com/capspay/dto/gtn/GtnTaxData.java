package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import com.capspay.dto.eor.BillingTaxDto;
import com.capspay.dto.eor.EorTaxDto;

public class GtnTaxData implements Serializable {

	private static final long serialVersionUID = -1111208994601646498L;

	private Long timecardHeaderId;
	private Integer taxTypeId;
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
	private String taxType;

	List<EorTaxDto> eorTaxList = new ArrayList<EorTaxDto>();
	List<BillingTaxDto> billingTaxList = new ArrayList<BillingTaxDto>();

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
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

	public String getTaxType() {
		return taxType;
	}

	public void setTaxType(String taxType) {
		this.taxType = taxType;
	}

	public List<EorTaxDto> getEorTaxList() {
		return eorTaxList;
	}

	public void setEorTaxList(List<EorTaxDto> eorTaxList) {
		this.eorTaxList = eorTaxList;
	}

	public List<BillingTaxDto> getBillingTaxList() {
		return billingTaxList;
	}

	public void setBillingTaxList(List<BillingTaxDto> billingTaxList) {
		this.billingTaxList = billingTaxList;
	}

}
