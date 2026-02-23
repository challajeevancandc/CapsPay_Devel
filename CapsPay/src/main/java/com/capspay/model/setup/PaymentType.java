package com.capspay.model.setup;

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
 * 
 * @author pdevi
 * 
 */

@Entity
@Table(name = "Pr_Pay_Type")
public class PaymentType implements Serializable {

	private static final long serialVersionUID = -6919380619953338237L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Pay_Type_Id")
	private Integer paymentTypeId;

	@Column(name = "Pay_Type")
	private String paymentType;

	@Column(name = "Description")
	private String description;

	@Column(name = "Sort_Order")
	private Integer sortOrder;

	@Column(name = "Is_Multiple")
	private Integer isMultiple;

	@Column(name = "Is_Usage")
	private Integer isUsage;

	@Column(name = "Is_Other_Pay")
	private Integer isSession;

	@Column(name = "Scale", precision = 16, scale = 4)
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

	@Column(name = "Is_Regular_Pay")
	private Integer isRegularPay;

	@Column(name = "Is_Overtime_Pay")
	private Integer isOvertimePay;

	@Column(name = "Is_Supplemental_Pay")
	private Integer isSupplementalPay;

	@Column(name = "Rev_Mask")
	private String revenueMask;

	@Column(name = "Exp_Mask")
	private String expenseMask;

	@Column(name = "Rev_Mask_Corp")
	private String revenueMaskCorp;

	@Column(name = "Exp_Mask_Corp")
	private String expenseMaskCorp;

	@Column(name = "Status")
	private String status;

	@Column(name = "Is_Artist")
	private Integer isArtist;

	@Column(name = "Is_Show_Hours")
	private Integer isShowHours;

	@Column(name = "Is_Show_Location")
	private Integer isShowLocation;

	@Column(name = "Is_Sicktime_Accrual")
	private Integer isSickTimeAccrual;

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
	
	@Column(name = "Is_Worked_Hours")
	private Integer isWorkedHours;
	
	@Column(name = "Is_Pt_Worked_Hours")
	private Integer isPtWorkedHours;
	
	@Column(name = "Is_Pt_Non_Worked_Hours")
	private Integer isPtNonWorkedHours;
	
	@Column(name = "Is_Fica_And_Med_Exempt")
	private Integer isFicaAndMedExempt;

	@Column(name = "Is_SDI_Exempt")
	private Integer isSDIExempt;

    @Column(name = "Is_Sick_Pay")
    private Integer isSickPay;
	
	@Column(name = "Is_Nondiscretionary")
	private Integer isNondiscretionary;

	@Column(name = "Is_Meal_Penalty")
	private Integer isMealPenalty;

	@Column(name = "Is_Daily_Pay")
	private Integer isDailyPay;

	@Column(name = "Is_Exclude_From_Vacation_Accruals")
	private Integer isExcludeFromVacationAccruals;

	@Column(name = "Is_Auto_Deduction_Default")
	private Integer isAutoDeductionDefault;

	@Column(name = "Is_Apply_Auto_Deduction")
	private Integer isApplyAutoDeduction;

	@Column(name = "Deduction_Type_Id")
	private Integer deductionTypeId;

	@Column(name = "Is_Vacation_Accrual_Taken")
	private Integer isVacationAccrualTaken;

	public Integer getPaymentTypeId() {
		return paymentTypeId;
	}

	public void setPaymentTypeId(Integer paymentTypeId) {
		this.paymentTypeId = paymentTypeId;
	}

	public String getPaymentType() {
		return paymentType;
	}

	public void setPaymentType(String payType) {
		this.paymentType = payType;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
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

	public Integer getIsRegularPay() {
		return isRegularPay;
	}

	public void setIsRegularPay(Integer isRegularPay) {
		this.isRegularPay = isRegularPay;
	}

	public Integer getIsOvertimePay() {
		return isOvertimePay;
	}

	public void setIsOvertimePay(Integer isOvertimePay) {
		this.isOvertimePay = isOvertimePay;
	}

	public Integer getIsSupplementalPay() {
		return isSupplementalPay;
	}

	public void setIsSupplementalPay(Integer isSupplementalPay) {
		this.isSupplementalPay = isSupplementalPay;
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

	public String getRevenueMaskCorp() {
		return revenueMaskCorp;
	}

	public void setRevenueMaskCorp(String revenueMaskCorp) {
		this.revenueMaskCorp = revenueMaskCorp;
	}

	public String getExpenseMaskCorp() {
		return expenseMaskCorp;
	}

	public void setExpenseMaskCorp(String expenseMaskCorp) {
		this.expenseMaskCorp = expenseMaskCorp;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public Integer getIsArtist() {
		return isArtist;
	}

	public void setIsArtist(Integer isArtist) {
		this.isArtist = isArtist;
	}

	public Integer getIsShowHours() {
		return isShowHours;
	}

	public void setIsShowHours(Integer isShowHours) {
		this.isShowHours = isShowHours;
	}

	public Integer getIsShowLocation() {
		return isShowLocation;
	}

	public void setIsShowLocation(Integer isShowLocation) {
		this.isShowLocation = isShowLocation;
	}

	public Integer getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(Integer isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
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

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getIsWorkedHours() {
		return isWorkedHours;
	}

	public void setIsWorkedHours(Integer isWorkedHours) {
		this.isWorkedHours = isWorkedHours;
	}

	public Integer getIsPtWorkedHours() {
		return isPtWorkedHours;
	}

	public void setIsPtWorkedHours(Integer isPtWorkedHours) {
		this.isPtWorkedHours = isPtWorkedHours;
	}

	public Integer getIsPtNonWorkedHours() {
		return isPtNonWorkedHours;
	}

	public void setIsPtNonWorkedHours(Integer isPtNonWorkedHours) {
		this.isPtNonWorkedHours = isPtNonWorkedHours;
	}

	public Integer getIsFicaAndMedExempt() {
		return isFicaAndMedExempt;
	}

	public void setIsFicaAndMedExempt(Integer isFicaAndMedExempt) {
		this.isFicaAndMedExempt = isFicaAndMedExempt;
	}

	public Integer getIsSDIExempt() {
		return isSDIExempt;
	}

	public void setIsSDIExempt(Integer isSDIExempt) {
		this.isSDIExempt = isSDIExempt;
	}

	public Integer getIsSickPay() {
		return isSickPay;
	}

	public void setIsSickPay(Integer isSickPay) {
		this.isSickPay = isSickPay;
	}
	

	public Integer getIsNondiscretionary() {
		return isNondiscretionary;
	}

	public void setIsNondiscretionary(Integer isNondiscretionary) {
		this.isNondiscretionary = isNondiscretionary;
	}

	public Integer getIsMealPenalty() {
		return isMealPenalty;
	}

	public void setIsMealPenalty(Integer isMealPenalty) {
		this.isMealPenalty = isMealPenalty;
	}

	public Integer getIsDailyPay() {
		return isDailyPay;
	}

	public void setIsDailyPay(Integer isDailyPay) {
		this.isDailyPay = isDailyPay;
    }

	public Integer getIsExcludeFromVacationAccruals() {
		return isExcludeFromVacationAccruals;
	}

	public void setIsExcludeFromVacationAccruals(Integer isExcludeFromVacationAccruals) {
		this.isExcludeFromVacationAccruals = isExcludeFromVacationAccruals;
	}
	public Integer getIsAutoDeductionDefault() {
		return isAutoDeductionDefault;
	}
	public void setIsAutoDeductionDefault(Integer isAutoDeductionDefault) {
		this.isAutoDeductionDefault = isAutoDeductionDefault;
	}
	public Integer getIsApplyAutoDeduction() {
		return isApplyAutoDeduction;
	}
	public void setIsApplyAutoDeduction(Integer isApplyAutoDeduction) {
		this.isApplyAutoDeduction = isApplyAutoDeduction;
	}
	public Integer getDeductionTypeId() {
		return deductionTypeId;
	}
	public void setDeductionTypeId(Integer deductionTypeId) {
		this.deductionTypeId = deductionTypeId;
	}

	public Integer getIsVacationAccrualTaken() {
		return isVacationAccrualTaken;
	}

	public void setIsVacationAccrualTaken(Integer isVacationAccrualTaken) {
		this.isVacationAccrualTaken = isVacationAccrualTaken;
	}
}
