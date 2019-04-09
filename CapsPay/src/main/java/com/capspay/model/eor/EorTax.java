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
@Table(name = "Ps_Eor_Tax")
public class EorTax implements Serializable {

	private static final long serialVersionUID = -1326114081055056044L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Ps_Eor_Tax_Id")
	private Long eorTaxId;
	
	@Column(name = "Timecard_Header_Id")
	private Long timecardHeaderId;
	
	@Column(name = "Tax_Type_Id")
	private Integer taxTypeId;
	
	@Column(name = "Timecard_Header_Void_Id")
	private Long timecardHeaderVoidId;
	
	@Column(name = "Is_Employee_Tax")
	private Integer isEmployeeTax;
	
	@Column(name = "Is_Supplemental_Pay")
	private Integer isSupplementalPay;
	
	@Column(name = "Is_Pending")
	private Integer isPending;
	
	@Column(name = "Country")
	private String country;
	
	@Column(name = "State")
	private String state;
	
	@Column(name = "Amount", precision = 18, scale = 2)
	private BigDecimal amount;
	
	@Column(name = "Amount_Calculated_On", precision = 18, scale = 2)
	private BigDecimal amountCalculatedOn;
	
	@Column(name = "Taxable_Amount", precision = 18, scale = 2)
	private BigDecimal taxableAmount;
	
	@Column(name = "Tax_Rate")
	private BigDecimal taxRate;
	
	@Column(name = "Geocode")
	private String geoCode;
	
	@Column(name = "Pay_Year_Month")
	private Integer payYearMonth;
	
	@Column(name = "Orig_Pay_Year_Month")
	private Integer originalPayYearMonth;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Created_On", updatable = false)
	private Date createDatetime;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "State_W4_Effective_Date")
	private Date stateW4EffectiveDate;
	
	@Column(name = "Tax_Type")
	private String taxType;
	
	@Column(name = "Is_Courtesy_Tax")
	private Integer isCourtesyTax;

	public Long getEorTaxId() {
		return eorTaxId;
	}

	public void setEorTaxId(Long eorTaxId) {
		this.eorTaxId = eorTaxId;
	}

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

	public Long getTimecardHeaderVoidId() {
		return timecardHeaderVoidId;
	}

	public void setTimecardHeaderVoidId(Long timecardHeaderVoidId) {
		this.timecardHeaderVoidId = timecardHeaderVoidId;
	}

	public Integer getIsEmployeeTax() {
		return isEmployeeTax;
	}

	public void setIsEmployeeTax(Integer isEmployeeTax) {
		this.isEmployeeTax = isEmployeeTax;
	}

	public Integer getIsSupplementalPay() {
		return isSupplementalPay;
	}

	public void setIsSupplementalPay(Integer isSupplementalPay) {
		this.isSupplementalPay = isSupplementalPay;
	}

	public Integer getIsPending() {
		return isPending;
	}

	public void setIsPending(Integer isPending) {
		this.isPending = isPending;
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

	public BigDecimal getAmount() {
		return amount;
	}

	public void setAmount(BigDecimal amount) {
		this.amount = amount;
	}

	public BigDecimal getAmountCalculatedOn() {
		return amountCalculatedOn;
	}

	public void setAmountCalculatedOn(BigDecimal amountCalculatedOn) {
		this.amountCalculatedOn = amountCalculatedOn;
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

	public String getGeoCode() {
		return geoCode;
	}

	public void setGeoCode(String geoCode) {
		this.geoCode = geoCode;
	}

	public Integer getPayYearMonth() {
		return payYearMonth;
	}

	public void setPayYearMonth(Integer payYearMonth) {
		this.payYearMonth = payYearMonth;
	}

	public Integer getOriginalPayYearMonth() {
		return originalPayYearMonth;
	}

	public void setOriginalPayYearMonth(Integer originalPayYearMonth) {
		this.originalPayYearMonth = originalPayYearMonth;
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

	public Date getStateW4EffectiveDate() {
		return stateW4EffectiveDate;
	}

	public void setStateW4EffectiveDate(Date stateW4EffectiveDate) {
		this.stateW4EffectiveDate = stateW4EffectiveDate;
	}

	public String getTaxType() {
		return taxType;
	}

	public void setTaxType(String taxType) {
		this.taxType = taxType;
	}

	public Integer getIsCourtesyTax() {
		return isCourtesyTax;
	}

	public void setIsCourtesyTax(Integer isCourtesyTax) {
		this.isCourtesyTax = isCourtesyTax;
	}

}
