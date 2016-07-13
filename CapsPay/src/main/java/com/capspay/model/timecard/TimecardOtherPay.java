package com.capspay.model.timecard;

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
@Table(name = "Tc_Other_Pay")
public class TimecardOtherPay implements Serializable {

	private static final long serialVersionUID = 5463413497694011227L;
	
	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Timecard_Other_Pay_Id")
	private Integer timecardOtherPayId;
	
	@Column(name = "Other_Pay_Definition_Id")
	private Integer otherPayDefinitionId;
	
	@Column(name = "Timecard_Header_Id")
	private Long timecardHeaderId;
	
	@Column(name = "Timecard_Day_Id")
	private Long timecardDayId;
	
	@Column(name = "Other_Pay_Date")
	private String otherPayDate;
	
	@Column(name = "Other_Pay_Rate")
	private BigDecimal otherPayRate;
	
	@Column(name = "Other_Pay_Quantity")
	private BigDecimal otherPayQuantity;
	
	@Column(name = "Other_Pay_Total_Gross")
	private BigDecimal otherPayTotalGross;
	
	@Column(name = "Tk1_Val")
	private String tk1Value;

	@Column(name = "Tk2_Val")
	private String tk2Value;

	@Column(name = "Tk3_Val")
	private String tk3Value;

	@Column(name = "Tk4_Val")
	private String tk4Value;

	@Column(name = "Tk5_Val")
	private String tk5Value;

	@Column(name = "Tk6_Val")
	private String tk6Value;

	@Column(name = "Tk7_Val")
	private String tk7Value;

	@Column(name = "Tk8_Val")
	private String tk8Value;

	@Column(name = "Tk9_Val")
	private String tk9Value;

	@Column(name = "Tk10_Val")
	private String tk10Value;
	
	@Column(name = "Is_Deleted")
	private Integer deleted;
	
	@Column(name = "Update_Count")
	private Integer updateCount;
	
	@Column(name = "Updated_On")
	private Date updateDatetime;
	
	@Column(name = "Updated_By")
	private Integer updateUser;
	
	@Column(name = "Temp_Id")
	private Long tempId;
	
	@Column(name = "Sort_Order")
	private Integer sortOrder;
	
	@Column(name = "Is_Multiple")
	private Integer isMultiple;
	
	@Column(name = "Is_Usage")
	private Integer isUsage;
	
	@Column(name = "Is_Session")
	private Integer isSession;
	
	@Column(name = "Scale")
	private BigDecimal scale;
	
	@Column(name = "Is_Vacation")
	private Integer isVacation;
	
	@Column(name = "Is_Holiday")
	private Integer isHoliday;
	
	@Column(name = "Is_Misc")
	private Integer isMisc;
	
	@Column(name = "Is_Expense")
	private Integer isExpense;
	
	@Column(name = "Is_Taxable")
	private Integer isTaxable;
	
	@Column(name = "Is_Compable")
	private Integer isCompable;
	
	@Column(name = "Is_Fringeable")
	private Integer isFringeable;
	
	@Column(name = "Is_Commissionable")
	private Integer isCommissionable;
	
	@Column(name = "Is_Feesable")
	private Integer isFeesable;
	
	@Column(name = "Rev_Mask")
	private String revenueMask;
	
	@Column(name = "Exp_Mask")
	private String expenseMask;
	
	@Column(name = "Exp_Mask_Corp")
	private String expenseMaskCorp;
	
	@Column(name = "Rev_Mask_Corp")
	private String revenueMaskCorp;
	
	@Column(name = "Is_Supplemental_Pay")
	private Integer isSupplimentalPay;
	
	@Column(name = "Pay_Type_Id")
	private Integer paymentTypeId;
	
	public Integer getTimecardOtherPayId() {
		return timecardOtherPayId;
	}

	public void setTimecardOtherPayId(Integer timecardOtherPayId) {
		this.timecardOtherPayId = timecardOtherPayId;
	}

	public Integer getOtherPayDefinitionId() {
		return otherPayDefinitionId;
	}

	public void setOtherPayDefinitionId(Integer otherPayDefinitionId) {
		this.otherPayDefinitionId = otherPayDefinitionId;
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

	public String getOtherPayDate() {
		return otherPayDate;
	}

	public void setOtherPayDate(String otherPayDate) {
		this.otherPayDate = otherPayDate;
	}

	public BigDecimal getOtherPayRate() {
		return otherPayRate;
	}

	public void setOtherPayRate(BigDecimal otherPayRate) {
		this.otherPayRate = otherPayRate;
	}

	public BigDecimal getOtherPayQuantity() {
		return otherPayQuantity;
	}

	public void setOtherPayQuantity(BigDecimal otherPayQuantity) {
		this.otherPayQuantity = otherPayQuantity;
	}

	public BigDecimal getOtherPayTotalGross() {
		return otherPayTotalGross;
	}

	public void setOtherPayTotalGross(BigDecimal otherPayTotalGross) {
		this.otherPayTotalGross = otherPayTotalGross;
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

	public Long getTempId() {
		return tempId;
	}

	public void setTempId(Long tempId) {
		this.tempId = tempId;
	}

	public Integer getSortOrder() {
		return sortOrder;
	}

	public void setSortOrder(Integer sortOrder) {
		this.sortOrder = sortOrder;
	}

	public Integer getIsMultiple() {
		return isMultiple;
	}

	public void setIsMultiple(Integer isMultiple) {
		this.isMultiple = isMultiple;
	}

	public Integer getIsUsage() {
		return isUsage;
	}

	public void setIsUsage(Integer isUsage) {
		this.isUsage = isUsage;
	}

	public Integer getIsSession() {
		return isSession;
	}

	public void setIsSession(Integer isSession) {
		this.isSession = isSession;
	}

	public BigDecimal getScale() {
		return scale;
	}

	public void setScale(BigDecimal scale) {
		this.scale = scale;
	}

	public Integer getIsVacation() {
		return isVacation;
	}

	public void setIsVacation(Integer isVacation) {
		this.isVacation = isVacation;
	}

	public Integer getIsHoliday() {
		return isHoliday;
	}

	public void setIsHoliday(Integer isHoliday) {
		this.isHoliday = isHoliday;
	}

	public Integer getIsMisc() {
		return isMisc;
	}

	public void setIsMisc(Integer isMisc) {
		this.isMisc = isMisc;
	}

	public Integer getIsExpense() {
		return isExpense;
	}

	public void setIsExpense(Integer isExpense) {
		this.isExpense = isExpense;
	}

	public Integer getIsTaxable() {
		return isTaxable;
	}

	public void setIsTaxable(Integer isTaxable) {
		this.isTaxable = isTaxable;
	}

	public Integer getIsCompable() {
		return isCompable;
	}

	public void setIsCompable(Integer isCompable) {
		this.isCompable = isCompable;
	}

	public Integer getIsFringeable() {
		return isFringeable;
	}

	public void setIsFringeable(Integer isFringeable) {
		this.isFringeable = isFringeable;
	}

	public Integer getIsCommissionable() {
		return isCommissionable;
	}

	public void setIsCommissionable(Integer isCommissionable) {
		this.isCommissionable = isCommissionable;
	}

	public Integer getIsFeesable() {
		return isFeesable;
	}

	public void setIsFeesable(Integer isFeesable) {
		this.isFeesable = isFeesable;
	}

	public String getRevenueMask() {
		return revenueMask;
	}

	public void setRevenueMask(String revenueMask) {
		this.revenueMask = revenueMask;
	}

	public String getExpenseMask() {
		return expenseMask;
	}

	public void setExpenseMask(String expenseMask) {
		this.expenseMask = expenseMask;
	}

	public String getExpenseMaskCorp() {
		return expenseMaskCorp;
	}

	public void setExpenseMaskCorp(String expenseMaskCorp) {
		this.expenseMaskCorp = expenseMaskCorp;
	}

	public String getRevenueMaskCorp() {
		return revenueMaskCorp;
	}

	public void setRevenueMaskCorp(String revenueMaskCorp) {
		this.revenueMaskCorp = revenueMaskCorp;
	}

	public Integer getIsSupplimentalPay() {
		return isSupplimentalPay;
	}

	public void setIsSupplimentalPay(Integer isSupplimentalPay) {
		this.isSupplimentalPay = isSupplimentalPay;
	}

	public Integer getPaymentTypeId() {
		return paymentTypeId;
	}

	public void setPaymentTypeId(Integer paymentTypeId) {
		this.paymentTypeId = paymentTypeId;
	}

}
