package com.capspay.dto.rules;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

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
	private BigDecimal minimumUnitsDaily = BigDecimal.valueOf(0.0000);
	private BigDecimal maximumUnitsDaily;
	private BigDecimal capDaily;
	private BigDecimal capEpisode;
	private BigDecimal capProject;
	private BigDecimal capAnnual;
	private BigDecimal capAnnualPerClient;
	private int deleted = 0;
	private int updateCount = 0;
	private Date updateDatetime = new Date();
	private Integer updateUser;
	private String vendorName;
	private String vendorNumber;
	private BigDecimal minAmtDaily;
	private BigDecimal erMatchMaxPercent;
	private Integer is401k;
	private BigDecimal maxUnitsPerWeek;
	private Integer isShowOnCheckStub;
	private Integer fullShiftInHoursFrom;
	private Integer fullShiftInHoursUpto;
	private Integer partialShiftInHoursUpto;
	private Integer partialShiftInHoursFrom;
	private Integer isShift;

	//private Integer copyWelfareDaysWitheDetailId;

	private List<FringeLineDetailWelfareDaysDto> fringeLineDetailWelfareDaysDto;
	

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

	public BigDecimal getMinimumUnitsDaily() {
		return minimumUnitsDaily;
	}

	public void setMinimumUnitsDaily(BigDecimal minimumUnitsDaily) {
		this.minimumUnitsDaily = minimumUnitsDaily;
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

	public BigDecimal getMinAmtDaily() {
		return minAmtDaily;
	}

	public void setMinAmtDaily(BigDecimal minAmtDaily) {
		this.minAmtDaily = minAmtDaily;
	}

	public BigDecimal getErMatchMaxPercent() {
		return erMatchMaxPercent;
	}

	public void setErMatchMaxPercent(BigDecimal erMatchMaxPercent) {
		this.erMatchMaxPercent = erMatchMaxPercent;
	}

	public Integer getIs401k() {
		return is401k;
	}

	public void setIs401k(Integer is401k) {
		this.is401k = is401k;
	}

	public BigDecimal getMaxUnitsPerWeek() {
		return maxUnitsPerWeek;
	}

	public void setMaxUnitsPerWeek(BigDecimal maxUnitsPerWeek) {
		this.maxUnitsPerWeek = maxUnitsPerWeek;
	}

	public Integer getIsShowOnCheckStub() {
		return isShowOnCheckStub;
	}

	public void setIsShowOnCheckStub(Integer isShowOnCheckStub) {
		this.isShowOnCheckStub = isShowOnCheckStub;
	}

	public Integer getFullShiftInHoursFrom() {
		return fullShiftInHoursFrom;
	}

	public void setFullShiftInHoursFrom(Integer fullShiftInHoursFrom) {
		this.fullShiftInHoursFrom = fullShiftInHoursFrom;
	}

	public Integer getFullShiftInHoursUpto() {
		return fullShiftInHoursUpto;
	}

	public void setFullShiftInHoursUpto(Integer fullShiftInHoursUpto) {
		this.fullShiftInHoursUpto = fullShiftInHoursUpto;
	}

	public Integer getPartialShiftInHoursUpto() {
		return partialShiftInHoursUpto;
	}

	public void setPartialShiftInHoursUpto(Integer partialShiftInHoursUpto) {
		this.partialShiftInHoursUpto = partialShiftInHoursUpto;
	}

	public Integer getPartialShiftInHoursFrom() {
		return partialShiftInHoursFrom;
	}

	public void setPartialShiftInHoursFrom(Integer partialShiftInHoursFrom) {
		this.partialShiftInHoursFrom = partialShiftInHoursFrom;
	}

	public Integer getIsShift() {
		return isShift;
	}

	public void setIsShift(Integer isShift) {
		this.isShift = isShift;
	}

	public List<FringeLineDetailWelfareDaysDto> getFringeLineDetailWelfareDaysDto() {return fringeLineDetailWelfareDaysDto;}

	public void setFringeLineDetailWelfareDaysDto(List<FringeLineDetailWelfareDaysDto> fringeLineDetailWelfareDaysDto) {this.fringeLineDetailWelfareDaysDto = fringeLineDetailWelfareDaysDto;}

/*	public Integer getCopyWelfareDaysWitheDetailId() {
		return copyWelfareDaysWitheDetailId;
	}

	public void setCopyWelfareDaysWitheDetailId(Integer copyWelfareDaysWitheDetailId) {
		this.copyWelfareDaysWitheDetailId = copyWelfareDaysWitheDetailId;
	}*/
}
