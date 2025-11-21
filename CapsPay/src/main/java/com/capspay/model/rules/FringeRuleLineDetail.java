package com.capspay.model.rules;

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
@Table(name = "Fr_Fringe_Line_Detail")
public class FringeRuleLineDetail implements Serializable {

	private static final long serialVersionUID = 3860714289328092074L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Fr_Fringe_Line_Detail_Id")
	private Integer fringeLineDetailId;

	@Column(name = "Fr_Fringe_Line_Id")
	private Integer fringeLineId;

	@Column(name = "Effective_Date")
	private String effectiveDate;

	@Column(name = "Expiry_Date")
	private String expiryDate;

	@Column(name = "Pr_Vendor_Id")
	private Integer vendorId;

	@Column(name = "Amount")
	private BigDecimal amount;

	@Column(name = "Multiplier_Code")
	private String multiplierCode;

	@Column(name = "Rounding_Code")
	private String roundingCode;

	@Column(name = "Min_Units")
	private BigDecimal minimumUnits;

	@Column(name = "max_units")
	private BigDecimal maximumUnits;

	@Column(name = "Min_Units_Daily")
	private BigDecimal minimumUnitsDaily;

	@Column(name = "Max_Units_Daily")
	private BigDecimal maximumUnitsDaily;

	@Column(name = "Cap_Daily")
	private BigDecimal capDaily;

	@Column(name = "Cap_Episode")
	private BigDecimal capEpisode;

	@Column(name = "Cap_Project")
	private BigDecimal capProject;

	@Column(name = "Cap_Annual")
	private BigDecimal capAnnual;

	@Column(name = "Cap_Annual_Per_Client")
	private BigDecimal capAnnualPerClient;

	@Column(name = "Is_Deleted")
	private int deleted;

	@Column(name = "Update_Count")
	private int updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Min_Amt_Daily")
	private BigDecimal minAmtDaily;
	
	@Column(name="ER_MATCH_MAX_PERCENT")
	private BigDecimal erMatchMaxPercent;
	
	@Column(name = "Max_Units_Weekly")
	private BigDecimal maxUnitsPerWeek;

	@Column(name = "Is_Show_On_Check_Stub")
	private Integer isShowOnCheckStub;

	@Column(name = "Full_Shift_Hours_From")
	private Integer fullShiftInHoursFrom;

	@Column(name = "Full_Shift_Hours_Upto")
	private Integer fullShiftInHoursUpto;

	@Column(name = "Partial_Shift_Hours_From")
	private Integer partialShiftInHoursFrom;

	@Column(name = "Partial_Shift_Hours_Upto")
	private Integer partialShiftInHoursUpto;

	@Column(name = "Is_Shift")
	private Integer isShift;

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

	public int getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(int updateCount) {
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

	public Integer getPartialShiftInHoursFrom() {
		return partialShiftInHoursFrom;
	}

	public Integer getIsShift() {
		return isShift;
	}

	public void setIsShift(Integer isShift) {
		this.isShift = isShift;
	}

	public void setPartialShiftInHoursFrom(Integer partialShiftInHoursFrom) {
		this.partialShiftInHoursFrom = partialShiftInHoursFrom;
	}

	public Integer getPartialShiftInHoursUpto() {
		return partialShiftInHoursUpto;
	}

	public void setPartialShiftInHoursUpto(Integer partialShiftInHoursUpto) {
		this.partialShiftInHoursUpto = partialShiftInHoursUpto;
	}
}
