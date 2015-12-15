package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;

public class FringeRuleLineDetailDto implements Serializable {

	private static final long serialVersionUID = 3356617249798596027L;

	
	private Integer fringeLineDetailId;
	private Integer fringeLineId;
	private String effectiveDate;
	private String expiryDate;
	private Integer vendorId;
	private BigDecimal amount;
	private String multiplierCode;
	private String roundingCode;
	private BigDecimal minimumUnits;
	private BigDecimal maximumUnits;
	private BigDecimal maximumUnitsDaily;
	private BigDecimal capDaily;
	private BigDecimal capEpisode;
	private BigDecimal capProject;
	private BigDecimal capAnnual;
	private BigDecimal capAnnualPerClient;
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
	private int deleted = 0;
	private int updateCount = 0;
	private Date updateDatetime = new Date();
	private Integer updateUser;
	
	private String vendorName;
	private String vendorNumber;
	

	public Integer getFringeLineDetailId() {
		return fringeLineDetailId;
	}

	public void setFringeLineDetailId(Integer fringeLineDetailId) {
		this.fringeLineDetailId = fringeLineDetailId;
	}

	public Integer getFringeLineId() {
		return fringeLineId;
	}

	public void setFringeLineId(Integer fringeLineId) {
		this.fringeLineId = fringeLineId;
	}

	public Integer getVendorId() {
		return vendorId;
	}

	public void setVendorId(Integer vendorId) {
		this.vendorId = vendorId;
	}

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public String getMultiplierCode() {
		return multiplierCode;
	}

	public void setMultiplierCode(String multiplierCode) {
		this.multiplierCode = multiplierCode;
	}

	public String getRoundingCode() {
		return roundingCode;
	}

	public void setRoundingCode(String roundingCode) {
		this.roundingCode = roundingCode;
	}

	public BigDecimal getMinimumUnits() {
		return minimumUnits;
	}

	public void setMinimumUnits(BigDecimal minimumUnits) {
		this.minimumUnits = minimumUnits;
	}

	public BigDecimal getMaximumUnits() {
		return maximumUnits;
	}

	public void setMaximumUnits(BigDecimal maximumUnits) {
		this.maximumUnits = maximumUnits;
	}

	public BigDecimal getMaximumUnitsDaily() {
		return maximumUnitsDaily;
	}

	public void setMaximumUnitsDaily(BigDecimal maximumUnitsDaily) {
		this.maximumUnitsDaily = maximumUnitsDaily;
	}

	public BigDecimal getCapDaily() {
		return capDaily;
	}

	public void setCapDaily(BigDecimal capDaily) {
		this.capDaily = capDaily;
	}

	public BigDecimal getCapEpisode() {
		return capEpisode;
	}

	public void setCapEpisode(BigDecimal capEpisode) {
		this.capEpisode = capEpisode;
	}

	public BigDecimal getCapProject() {
		return capProject;
	}

	public void setCapProject(BigDecimal capProject) {
		this.capProject = capProject;
	}

	public BigDecimal getCapAnnual() {
		return capAnnual;
	}

	public void setCapAnnual(BigDecimal capAnnual) {
		this.capAnnual = capAnnual;
	}

	public BigDecimal getCapAnnualPerClient() {
		return capAnnualPerClient;
	}

	public void setCapAnnualPerClient(BigDecimal capAnnualPerClient) {
		this.capAnnualPerClient = capAnnualPerClient;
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

	public int getDeleted() {
		return deleted;
	}

	public void setDeleted(int deleted) {
		this.deleted = deleted;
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

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
		this.updateCount = updateCount;
	}

	public String getVendorName() {
		return vendorName;
	}

	public void setVendorName(String vendorName) {
		this.vendorName = vendorName;
	}

	public String getVendorNumber() {
		return vendorNumber;
	}

	public void setVendorNumber(String vendorNumber) {
		this.vendorNumber = vendorNumber;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public String getExpiryDate() {
		return expiryDate;
	}

	public void setExpiryDate(String expiryDate) {
		this.expiryDate = expiryDate;
	}
}
