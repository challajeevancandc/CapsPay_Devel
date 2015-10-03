package com.capspay.model.setup;

import java.io.Serializable;
import java.util.Date;

import javax.persistence.Column;
import javax.persistence.Entity;
import javax.persistence.GeneratedValue;
import javax.persistence.GenerationType;
import javax.persistence.Id;
import javax.persistence.NamedQueries;
import javax.persistence.NamedQuery;
import javax.persistence.Table;

/**
 * model for set up PaymentType
 * 
 * @author pdevi
 * 
 */
@NamedQueries({ 
	@NamedQuery(name = "PaymentType.getPaymentTypeList", 
							query = "SELECT paytType FROM PaymentType paytType WHERE paytType.deleted = 0  ") 
})


@Entity
@Table(name = "pr_pay_type")
public class PaymentType implements Serializable {

	private static final long serialVersionUID = -6919380619953338237L;
	public static final String GET_PAYMENT_TYPE_LIST = "PaymentType.getPaymentTypeList";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idPay_type")
	private Long paymentTypeId;

	@Column(name = "pay_type")
	private String paymentType;

	@Column(name = "description")
	private String description;

	@Column(name = "sort_order")
	private Integer sortOrder;

	@Column(name = "is_multiple")
	private Integer isMultiple;

	@Column(name = "is_usage")
	private Integer isUsage;

	@Column(name = "is_session")
	private Integer isSession;

	@Column(name = "scale")
	private Double scale;

	@Column(name = "is_vacation")
	private Integer isVacation;

	@Column(name = "is_holiday")
	private Integer isHoliday;

	@Column(name = "is_misc")
	private Integer isMisc;

	@Column(name = "is_expense")
	private Integer isExpense;

	@Column(name = "is_taxable")
	private Integer isTaxable;

	@Column(name = "is_compable")
	private Integer isCompable;

	@Column(name = "is_fringeable")
	private Integer isFringeable;

	@Column(name = "is_commissionable")
	private Integer isCommissionable;

	@Column(name = "is_feesable")
	private Integer isFeesable;

	@Column(name = "is_regular_pay")
	private Integer isRegularPay;

	@Column(name = "is_overtime_pay")
	private Integer isOvertimePay;

	@Column(name = "is_supplemental_pay")
	private Integer isSupplementalPay;

	@Column(name = "rev_mask")
	private String revenueMask;

	@Column(name = "exp_mask")
	private String expenseMask;

	@Column(name = "rev_mask_corp")
	private String revenueMaskCorp;

	@Column(name = "exp_mask_corp")
	private String expenseMaskCorp;

	@Column(name = "status")
	private String status;

	@Column(name = "is_artist")
	private Integer isArtist;

	@Column(name = "is_show_hours")
	private Integer isShowHours;

	@Column(name = "is_show_location")
	private Integer isShowLocation;

	@Column(name = "is_sicktime_accrual")
	private Integer isSickTimeAccrual;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "create_datetime", updatable = false)
	private Date createDatetime;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;

	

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

	public Double getScale() {
		return scale;
	}

	public void setScale(Double scale) {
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

	public Long getPaymentTypeId() {
		return paymentTypeId;
	}

	public void setPaymentTypeId(Long paymentTypeId) {
		if(paymentTypeId==null){
			this.paymentTypeId = 0L;	
		}
		else{
		this.paymentTypeId = paymentTypeId;
		}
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
		if (deleted == null) {
			this.deleted = 0;
		} else {
			this.deleted = deleted;
		}
	}

	public Integer getUpdateCount() {
		return updateCount;
	}

	public void setUpdateCount(Integer updateCount) {
		if (updateCount == null) {
			this.updateCount = 0;
		} else {
			this.updateCount = updateCount + 1;
		}
	}

	public Date getUpdateDatetime() {
		return updateDatetime;
	}

	public void setUpdateDatetime(Date updateDatetime) {
		Date today = new Date();
		if (updateDatetime == null) {
			this.updateDatetime = today;
		} else {
			this.updateDatetime = updateDatetime;
		}
	}

	public Date getCreateDatetime() {
		return createDatetime;
	}

	public void setCreateDatetime(Date createDatetime) {
		this.createDatetime = createDatetime;
	}

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

}
