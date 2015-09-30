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

/**
 * @author apuppala
 *
 */
@Entity
@Table(name = "fr_fringe_line_detail")
public class FringeRuleLine implements Serializable {

	private static final long serialVersionUID = 1999549113236075464L;
	
	//public static final String GET_FRINGE_RULE_LINE_LIST = "FringeRuleLine.getFringeRuleLineList";
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idfr_fringe_line_detail")
	private Long fringeRuleLineId;
	
	@Column(name = "idfr_fringe_line")
	private Long fringeLineId;
	
	@Column(name = "effective_date")
	private Date effectiveDate;
	
	@Column(name = "expiry_date")
	private Date expiryDate;
	
	@Column(name = "idpr_vendor")
	private Long vendorId;
	
	@Column(name = "amount")
	private BigDecimal amount;
	
	@Column(name = "multiplier_code")
	private String multiplierCode;
	
	@Column(name = "rounding_code")
	private String roundingCode;
	
	@Column(name = "min_units")
	private BigDecimal minimumUnits;
	
	@Column(name = "max_units")
	private BigDecimal maximumUnits;
	
	@Column(name = "max_units_daily")
	private BigDecimal maximumUnitsDaily;
	
	@Column(name = "cap_daily")
	private BigDecimal capDaily;
	
	@Column(name = "cap_episode")
	private BigDecimal capEpisode;
	
	@Column(name = "cap_project")
	private BigDecimal capProject;
	
	@Column(name = "cap_annual")
	private BigDecimal capAnnual;
	
	@Column(name = "cap_annual_per_client")
	private BigDecimal capAnnualPerClient;
	
	@Column(name = "tk1_val")
	private String tk1Value;
	
	@Column(name = "tk2_val")
	private String tk2Value;
	
	@Column(name = "tk3_val")
	private String tk3Value;
	
	@Column(name = "tk4_val")
	private String tk4Value;
	
	@Column(name = "tk5_val")
	private String tk5Value;
	
	@Column(name = "tk6_val")
	private String tk6Value;
	
	@Column(name = "tk7_val")
	private String tk7Value;
	
	@Column(name = "tk8_val")
	private String tk8Value;
	
	@Column(name = "tk9_val")
	private String tk9Value;
	
	@Column(name = "tk10_val")
	private String tk10Value;
	
	@Column(name = "Deleted")
	private int deleted = 0;
	
	@Column(name = "update_count")
	private int updateCount = 0;
	
	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();
	
	@Column(name = "update_user")
	private Long updateUser;

	public Long getFringeRuleLineId() {
		return fringeRuleLineId;
	}

	public void setFringeRuleLineId(Long fringeRuleLineId) {
		this.fringeRuleLineId = fringeRuleLineId;
	}

	public Long getFringeLineId() {
		return fringeLineId;
	}

	public void setFringeLineId(Long fringeLineId) {
		this.fringeLineId = fringeLineId;
	}

	public Date getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(Date effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public Date getExpiryDate() {
		return expiryDate;
	}

	public void setExpiryDate(Date expiryDate) {
		this.expiryDate = expiryDate;
	}

	public Long getVendorId() {
		return vendorId;
	}

	public void setVendorId(Long vendorId) {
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public static long getSerialversionuid() {
		return serialVersionUID;
	}

}
