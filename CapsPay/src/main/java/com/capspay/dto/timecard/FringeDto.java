package com.capspay.dto.timecard;

import java.io.Serializable;
import java.math.BigDecimal;

public class FringeDto implements Serializable {

	private static final long serialVersionUID = 1L;


	private Long timecardFringeId;
	
	private Long timecardHeaderId;
	
	private Long timecardDayId;
	
	private String fringeEffectiveDate;
	
	private Integer fringeLineId;
	
	private Integer isPayToEmployee;
	
	private Integer isBillToClient;
	
	private String fringeDescription;
		
	private String fringeDescription2;
			
	private BigDecimal fringeRate;
	
	private String calculatedBy;
	
	private BigDecimal fringeQuantity;

	private BigDecimal fringeAmount;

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

	public Integer getIsPayToEmployee() {
		return isPayToEmployee;
	}

	public void setIsPayToEmployee(Integer isPayToEmployee) {
		this.isPayToEmployee = isPayToEmployee;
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
	
	
}
