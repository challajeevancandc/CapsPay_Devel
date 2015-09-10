package com.capspay.model.client;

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

import org.hibernate.annotations.Formula;

/**
 * model for client - Clients
 * 
 * @author bpatil
 * 
 */


@NamedQueries({
	@NamedQuery(name="Client.getAllClientsForCombo" , 
	                      query="SELECT cl FROM Client cl WHERE cl.eorId=:eorId ")
})


@Entity
@Table(name = "cl_client")
public class Client implements Serializable {

	private static final long serialVersionUID = 7888339999725263381L;
	
	public static String GET_ALL_CLIENTS_FOR_COMBO = "Client.getAllClientsForCombo";

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idClient")
	private Long clientId;

	@Column(name = "Client_Name")
	private String clientName;

	@Column(name = "client_type")
	private String clientType;

	@Column(name = "idTracking_key_set")
	private Integer trackingKeySetId;

	@Column(name = "wcomp_type_code")
	private String wcompTypeCode;

	@Column(name = "am_dept")
	private String amDept;

	@Column(name = "user_id_prefix")
	private String userIdPrefix;

	@Column(name = "time_card_sow")
	private String timeCardSow;

	@Column(name = "producers_week_sow")
	private String producersWeekSow;

	@Column(name = "client_coordinator_email")
	private String clientCoordinatorEmail;

	@Column(name = "am_customer_num")
	private String amCustomerNum;

	@Column(name = "waive_MP")
	private Integer waiveMp;

	@Column(name = "ignore_premium_OT")
	private Integer ignorePremiumOt;

	@Column(name = "incl_gold_hrs_in_weekly_gty")
	private Integer inclGoldHrsInWeeklyGty;

	@Column(name = "calc_fringes")
	private Integer calcFringes;

	@Column(name = "calc_taxes")
	private Integer calcTaxes;

	@Column(name = "use_costcode_mapping")
	private Integer useCostcodeMapping;

	@Column(name = "allow_client_use")
	private Integer allowClientUse;

	@Column(name = "project_special_rule")
	private String projectSpecialRule;

	@Column(name = "hide_gross_from_project_user")
	private Integer hideGrossFromProjectUser;

	@Column(name = "start_of_producers_week")
	private Date startOfProducersWeek;

	@Column(name = "start_of_work_period")
	private Date startOfWorkPeriod;

	@Column(name = "unlock_comm_occ_pay_rates")
	private Integer unlockCommercialOccPayRates;

	@Column(name = "is_auto_timecard_refresh")
	private Integer isAutoTimecardRefresh;

	@Column(name = "is_allow_employee_punches")
	private Integer isAllowEmployeePunch;

	@Column(name = "is_force_sui_on_res")
	private Integer isForceSuiOnRes;

	@Column(name = "is_force_wc_on_res")
	private Integer isForceWcOnRes;

	@Column(name = "is_force_no_fringe_calc")
	private Integer isForceNoFringeCalc;

	@Column(name = "is_no_billing_cutoffs")
	private Integer isNoBillingCutoffs;

	@Column(name = "is_no_bill_futa_cr")
	private Integer isNoBillFutaCr;

	@Column(name = "is_send_check_to_client")
	private Integer isSendCheckToClient;

	@Column(name = "check_stub_detail")
	private String checkStubDetail;

	@Column(name = "credit_terms")
	private String creditTerms;

	@Column(name = "credit_limit")
	private String creditLimit;

	@Column(name = "ideor")
	private Long eorId;

	@Column(name = "idClient_Parent")
	private Long clientParentId;

	@Column(name = "is_use_show_maint")
	private Integer isUseShowMaint;

	@Column(name = "is_calc_flat_percent")
	private Integer isCalcFlatPercent;

	@Column(name = "is_active")
	private Integer isActive;

	@Column(name = "idreport_group")
	private Long reportGroupId;

	@Column(name = "iddisk_format")
	private Long diskFormatId;

	@Column(name = "idcost_group")
	private Long costGroupId;

	@Column(name = "idproduct_line")
	private Long productLineId;

	@Column(name = "idwc_group")
	private Long wcGroupId;

	@Column(name = "home_venue")
	private String homeVenue;

	@Column(name = "external_client_id")
	private String externalClientId;

	@Column(name = "external_client_id_len")
	private Integer externalClientIdLen;

	@Column(name = "idClient_billing_pool")
	private Long clientBillingPoolId;

	@Column(name = "create_date")
	private Date createDate;

	@Column(name = "wage_base_per_client")
	private Integer wageBasePerClient;

	@Column(name = "fein_number")
	private String feinNumber;

	@Column(name = "is_sick_time_accrual")
	private Integer isSickTimeAccrual;

	@Column(name = "Deleted")
	private Integer deleted = 0;

	@Column(name = "update_count")
	private Integer updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime = new Date();

	@Column(name = "update_user")
	private Long updateUser;
	
	@Formula(value = "SELECT COALESCE(COUNT(idclient), '0') FROM   cl_project cp  WHERE  cp.idclient = clientId  AND cp.deleted = 0")
	private transient Long projectCount;
	
	@Formula(value = "SELECT COALESCE(COUNT(idInvoice_group), '0') FROM   pr_invoice_group ig  WHERE  ig.idclient = clientId  AND ig.deleted = 0  AND ig.is_finalized = 1")
	private transient Long invoiceCount;
	
	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public String getClientName() {
		return clientName;
	}

	public void setClientName(String clientName) {
		this.clientName = clientName;
	}

	public String getClientType() {
		return clientType;
	}

	public void setClientType(String clientType) {
		this.clientType = clientType;
	}

	public Integer getTrackingKeySetId() {
		return trackingKeySetId;
	}

	public void setTrackingKeySetId(Integer trackingKeySetId) {
		this.trackingKeySetId = trackingKeySetId;
	}

	public String getWcompTypeCode() {
		return wcompTypeCode;
	}

	public void setWcompTypeCode(String wcompTypeCode) {
		this.wcompTypeCode = wcompTypeCode;
	}

	public String getAmDept() {
		return amDept;
	}

	public void setAmDept(String amDept) {
		this.amDept = amDept;
	}

	public String getUserIdPrefix() {
		return userIdPrefix;
	}

	public void setUserIdPrefix(String userIdPrefix) {
		this.userIdPrefix = userIdPrefix;
	}

	public String getTimeCardSow() {
		return timeCardSow;
	}

	public void setTimeCardSow(String timeCardSow) {
		this.timeCardSow = timeCardSow;
	}

	public String getProducersWeekSow() {
		return producersWeekSow;
	}

	public void setProducersWeekSow(String producersWeekSow) {
		this.producersWeekSow = producersWeekSow;
	}

	public String getClientCoordinatorEmail() {
		return clientCoordinatorEmail;
	}

	public void setClientCoordinatorEmail(String clientCoordinatorEmail) {
		this.clientCoordinatorEmail = clientCoordinatorEmail;
	}

	public String getAmCustomerNum() {
		return amCustomerNum;
	}

	public void setAmCustomerNum(String amCustomerNum) {
		this.amCustomerNum = amCustomerNum;
	}

	public Integer getWaiveMp() {
		return waiveMp;
	}

	public void setWaiveMp(Integer waiveMp) {
		this.waiveMp = waiveMp;
	}

	public Integer getIgnorePremiumOt() {
		return ignorePremiumOt;
	}

	public void setIgnorePremiumOt(Integer ignorePremiumOt) {
		this.ignorePremiumOt = ignorePremiumOt;
	}

	public Integer getInclGoldHrsInWeeklyGty() {
		return inclGoldHrsInWeeklyGty;
	}

	public void setInclGoldHrsInWeeklyGty(Integer inclGoldHrsInWeeklyGty) {
		this.inclGoldHrsInWeeklyGty = inclGoldHrsInWeeklyGty;
	}

	public Integer getCalcFringes() {
		return calcFringes;
	}

	public void setCalcFringes(Integer calcFringes) {
		this.calcFringes = calcFringes;
	}

	public Integer getCalcTaxes() {
		return calcTaxes;
	}

	public void setCalcTaxes(Integer calcTaxes) {
		this.calcTaxes = calcTaxes;
	}

	public Integer getUseCostcodeMapping() {
		return useCostcodeMapping;
	}

	public void setUseCostcodeMapping(Integer useCostcodeMapping) {
		this.useCostcodeMapping = useCostcodeMapping;
	}

	public Integer getAllowClientUse() {
		return allowClientUse;
	}

	public void setAllowClientUse(Integer allowClientUse) {
		this.allowClientUse = allowClientUse;
	}

	public String getProjectSpecialRule() {
		return projectSpecialRule;
	}

	public void setProjectSpecialRule(String projectSpecialRule) {
		this.projectSpecialRule = projectSpecialRule;
	}

	public Integer getHideGrossFromProjectUser() {
		return hideGrossFromProjectUser;
	}

	public void setHideGrossFromProjectUser(Integer hideGrossFromProjectUser) {
		this.hideGrossFromProjectUser = hideGrossFromProjectUser;
	}

	public Date getStartOfProducersWeek() {
		return startOfProducersWeek;
	}

	public void setStartOfProducersWeek(Date startOfProducersWeek) {
		this.startOfProducersWeek = startOfProducersWeek;
	}

	public Date getStartOfWorkPeriod() {
		return startOfWorkPeriod;
	}

	public void setStartOfWorkPeriod(Date startOfWorkPeriod) {
		this.startOfWorkPeriod = startOfWorkPeriod;
	}

	public Integer getUnlockCommercialOccPayRates() {
		return unlockCommercialOccPayRates;
	}

	public void setUnlockCommercialOccPayRates(Integer unlockCommercialOccPayRates) {
		this.unlockCommercialOccPayRates = unlockCommercialOccPayRates;
	}

	public Integer getIsAutoTimecardRefresh() {
		return isAutoTimecardRefresh;
	}

	public void setIsAutoTimecardRefresh(Integer isAutoTimecardRefresh) {
		this.isAutoTimecardRefresh = isAutoTimecardRefresh;
	}

	public Integer getIsAllowEmployeePunch() {
		return isAllowEmployeePunch;
	}

	public void setIsAllowEmployeePunch(Integer isAllowEmployeePunch) {
		this.isAllowEmployeePunch = isAllowEmployeePunch;
	}

	public Integer getIsForceSuiOnRes() {
		return isForceSuiOnRes;
	}

	public void setIsForceSuiOnRes(Integer isForceSuiOnRes) {
		this.isForceSuiOnRes = isForceSuiOnRes;
	}

	public Integer getIsForceWcOnRes() {
		return isForceWcOnRes;
	}

	public void setIsForceWcOnRes(Integer isForceWcOnRes) {
		this.isForceWcOnRes = isForceWcOnRes;
	}

	public Integer getIsForceNoFringeCalc() {
		return isForceNoFringeCalc;
	}

	public void setIsForceNoFringeCalc(Integer isForceNoFringeCalc) {
		this.isForceNoFringeCalc = isForceNoFringeCalc;
	}

	public Integer getIsNoBillingCutoffs() {
		return isNoBillingCutoffs;
	}

	public void setIsNoBillingCutoffs(Integer isNoBillingCutoffs) {
		this.isNoBillingCutoffs = isNoBillingCutoffs;
	}

	public Integer getIsNoBillFutaCr() {
		return isNoBillFutaCr;
	}

	public void setIsNoBillFutaCr(Integer isNoBillFutaCr) {
		this.isNoBillFutaCr = isNoBillFutaCr;
	}

	public Integer getIsSendCheckToClient() {
		return isSendCheckToClient;
	}

	public void setIsSendCheckToClient(Integer isSendCheckToClient) {
		this.isSendCheckToClient = isSendCheckToClient;
	}

	public String getCheckStubDetail() {
		return checkStubDetail;
	}

	public void setCheckStubDetail(String checkStubDetail) {
		this.checkStubDetail = checkStubDetail;
	}

	public String getCreditTerms() {
		return creditTerms;
	}

	public void setCreditTerms(String creditTerms) {
		this.creditTerms = creditTerms;
	}

	public String getCreditLimit() {
		return creditLimit;
	}

	public void setCreditLimit(String creditLimit) {
		this.creditLimit = creditLimit;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
	}

	public Long getClientParentId() {
		return clientParentId;
	}

	public void setClientParentId(Long clientParentId) {
		this.clientParentId = clientParentId;
	}

	public Integer getIsUseShowMaint() {
		return isUseShowMaint;
	}

	public void setIsUseShowMaint(Integer isUseShowMaint) {
		this.isUseShowMaint = isUseShowMaint;
	}

	public Integer getIsCalcFlatPercent() {
		return isCalcFlatPercent;
	}

	public void setIsCalcFlatPercent(Integer isCalcFlatPercent) {
		this.isCalcFlatPercent = isCalcFlatPercent;
	}

	public Integer getIsActive() {
		return isActive;
	}

	public void setIsActive(Integer isActive) {
		this.isActive = isActive;
	}

	public Long getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Long reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public Long getDiskFormatId() {
		return diskFormatId;
	}

	public void setDiskFormatId(Long diskFormatId) {
		this.diskFormatId = diskFormatId;
	}

	public Long getCostGroupId() {
		return costGroupId;
	}

	public void setCostGroupId(Long costGroupId) {
		this.costGroupId = costGroupId;
	}

	public Long getProductLineId() {
		return productLineId;
	}

	public void setProductLineId(Long productLineId) {
		this.productLineId = productLineId;
	}

	public Long getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Long wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public String getHomeVenue() {
		return homeVenue;
	}

	public void setHomeVenue(String homeVenue) {
		this.homeVenue = homeVenue;
	}

	public String getExternalClientId() {
		return externalClientId;
	}

	public void setExternalClientId(String externalClientId) {
		this.externalClientId = externalClientId;
	}

	public Integer getExternalClientIdLen() {
		return externalClientIdLen;
	}

	public void setExternalClientIdLen(Integer externalClientIdLen) {
		this.externalClientIdLen = externalClientIdLen;
	}

	public Long getClientBillingPoolId() {
		return clientBillingPoolId;
	}

	public void setClientBillingPoolId(Long clientBillingPoolId) {
		this.clientBillingPoolId = clientBillingPoolId;
	}

	public Date getCreateDate() {
		return createDate;
	}

	public void setCreateDate(Date createDate) {
		this.createDate = createDate;
	}

	public Integer getWageBasePerClient() {
		return wageBasePerClient;
	}

	public void setWageBasePerClient(Integer wageBasePerClient) {
		this.wageBasePerClient = wageBasePerClient;
	}

	public String getFeinNumber() {
		return feinNumber;
	}

	public void setFeinNumber(String feinNumber) {
		this.feinNumber = feinNumber;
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

	public Long getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Long updateUser) {
		this.updateUser = updateUser;
	}

	public Long getProjectCount() {
		return projectCount;
	}

	public void setProjectCount(Long projectCount) {
		this.projectCount = projectCount;
	}

	public Long getInvoiceCount() {
		return invoiceCount;
	}

	public void setInvoiceCount(Long invoiceCount) {
		this.invoiceCount = invoiceCount;
	}

}
