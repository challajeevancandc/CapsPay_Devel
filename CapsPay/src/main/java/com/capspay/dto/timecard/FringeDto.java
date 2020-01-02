package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class FringeDto implements Serializable {

	private static final long serialVersionUID = 1L;


	private Long timecardFringeId;
	
	private Long timecardHeaderId;
	
	private Long timecardDayId;
	
	private String fringeEffectiveDate;
	
	private Integer fringeLineId;
	
	private Integer scheduleOccupationId;
	
	private String multiplierCode;
	
	private Integer clientProdJobNumId;
	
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
	
	private Integer isPayToEmployee;
	
	private Integer isPayoutPending;
	
	private Integer deleted;
	
	private Integer updateCount;
	
	private Date updateDatetime;
	
	private Integer updateUser;
			
	private Integer isBillToClient;
	
	private String fringeDescription;
		
	private String fringeDescription2;
			
	private BigDecimal fringeRate;
	
	private String calculatedBy;
	
	private BigDecimal fringeQuantity;

	private BigDecimal fringeAmount;
	
	private BigDecimal minAmountDaily;

	public Long getTimecardFringeId() {
		return timecardFringeId;
	}

	public void setTimecardFringeId(Long timecardFringeId) {
		this.timecardFringeId = timecardFringeId;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public Long getTimecardDayId() {
		return timecardDayId;
	}

	public void setTimecardDayId(Long timecardDayId) {
		this.timecardDayId = timecardDayId;
	}

	public String getFringeEffectiveDate() {
		return fringeEffectiveDate;
	}

	public void setFringeEffectiveDate(String fringeEffectiveDate) {
		this.fringeEffectiveDate = fringeEffectiveDate;
	}

	public Integer getFringeLineId() {
		return fringeLineId;
	}

	public void setFringeLineId(Integer fringeLineId) {
		this.fringeLineId = fringeLineId;
	}

	public Integer getScheduleOccupationId() {
		return scheduleOccupationId;
	}

	public void setScheduleOccupationId(Integer scheduleOccupationId) {
		this.scheduleOccupationId = scheduleOccupationId;
	}

	public String getMultiplierCode() {
		return multiplierCode;
	}

	public void setMultiplierCode(String multiplierCode) {
		this.multiplierCode = multiplierCode;
	}

	public Integer getClientProdJobNumId() {
		return clientProdJobNumId;
	}

	public void setClientProdJobNumId(Integer clientProdJobNumId) {
		this.clientProdJobNumId = clientProdJobNumId;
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

	public Integer getIsPayToEmployee() {
		return isPayToEmployee;
	}

	public void setIsPayToEmployee(Integer isPayToEmployee) {
		this.isPayToEmployee = isPayToEmployee;
	}
		
	public Integer getIsPayoutPending() {
		return isPayoutPending;
	}

	public void setIsPayoutPending(Integer isPayoutPending) {
		this.isPayoutPending = isPayoutPending;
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
	
	
	public Integer getIsBillToClient() {
		return isBillToClient;
	}

	public void setIsBillToClient(Integer isBillToClient) {
		this.isBillToClient = isBillToClient;
	}

	public String getFringeDescription() {
		return fringeDescription;
	}

	public void setFringeDescription(String fringeDescription) {
		this.fringeDescription = fringeDescription;
	}

	public String getFringeDescription2() {
		return fringeDescription2;
	}

	public void setFringeDescription2(String fringeDescription2) {
		this.fringeDescription2 = fringeDescription2;
	}

	public BigDecimal getFringeRate() {
		return fringeRate;
	}

	public void setFringeRate(BigDecimal fringeRate) {
		this.fringeRate = fringeRate;
	}

	public String getCalculatedBy() {
		return calculatedBy;
	}

	public void setCalculatedBy(String calculatedBy) {
		this.calculatedBy = calculatedBy;
	}

	public BigDecimal getFringeQuantity() {
		return fringeQuantity;
	}

	public void setFringeQuantity(BigDecimal fringeQuantity) {
		this.fringeQuantity = fringeQuantity;
	}

	public BigDecimal getFringeAmount() {
		return fringeAmount;
	}

	public void setFringeAmount(BigDecimal fringeAmount) {
		this.fringeAmount = fringeAmount;
	}

	public BigDecimal getMinAmountDaily() {
		return minAmountDaily;
	}

	public void setMinAmountDaily(BigDecimal minAmountDaily) {
		this.minAmountDaily = minAmountDaily;
	}
}
