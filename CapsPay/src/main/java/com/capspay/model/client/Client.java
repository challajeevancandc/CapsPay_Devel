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

/**
 * model for client - Clients
 * 
 * @author bpatil
 * 
 */


@NamedQueries({
	@NamedQuery(name="Client.getAllClientsForCombo" , 
	                      query="SELECT cl FROM Client cl WHERE cl.eorId= :eorId")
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
	
	@Column(name = "ideor")
	private Long eorId;

	@Column(name = "Client_Name")
	private String clientName;

	@Column(name = "client_type")
	private String clientType;

	@Column(name = "idTracking_key_set")
	private Integer idTrackingKeySet;

	@Column(name = "wcomp_type_code")
	private String wcompTypeCode;

	@Column(name = "am_dept")
	private String amDept;

	@Column(name = "user_id_prefix")
	private String userIdPrefix;

	@Column(name = "time_card_sow")
	private String timeCardSOW;

	@Column(name = "producers_week_sow")
	private String producersWeekSow;

	@Column(name = "client_coordinator_email")
	private String clientCoordinatorEmail;

	@Column(name = "caps_coordinator_idUser")
	private Long capsCoordinatorEmail1; // capsCoordinatorEmail

	@Column(name = "caps_coordinator_idUser2")
	private Long capsCoordinatorEmail2;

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
	private Integer unlockCommOccPayRates;

	@Column(name = "is_auto_timecard_refresh")
	private Integer isAutoTimecardRefresh;

	@Column(name = "is_allow_employee_punches")
	private Integer isEmployeePunches;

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
	private Long ideor;

	@Column(name = "idClient_Parent")
	private Long idclientParent;

	@Column(name = "is_use_show_maint")
	private Integer isUseShowMaint;

	@Column(name = "is_calc_flat_percent")
	private Integer isCalcFlatPercent;

	@Column(name = "is_active")
	private Integer isActive;

	@Column(name = "idreport_group")
	private Long idreportGroup;

	@Column(name = "iddisk_format")
	private Long iddiskFormat;

	@Column(name = "idcost_group")
	private Long idcostGroup;

	@Column(name = "idproduct_line")
	private Long idproductLine;

	@Column(name = "idwc_group")
	private Long idwcGroup;

	@Column(name = "home_venue")
	private String homeVenue;

	@Column(name = "external_client_id")
	private String externalClientId;

	@Column(name = "external_client_id_len")
	private Integer externalClientIdLen;

	@Column(name = "idClient_billing_pool")
	private Long idClientBillingPool;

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


	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public Long getEorId() {
		return eorId;
	}

	public void setEorId(Long eorId) {
		this.eorId = eorId;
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

	public Integer getIdTrackingKeySet() {
		return idTrackingKeySet;
	}

	public void setIdTrackingKeySet(Integer idTrackingKeySet) {
		this.idTrackingKeySet = idTrackingKeySet;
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

	public String getTimeCardSOW() {
		return timeCardSOW;
	}

	public void setTimeCardSOW(String timeCardSOW) {
		this.timeCardSOW = timeCardSOW;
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

	public Long getCapsCoordinatorEmail1() {
		return capsCoordinatorEmail1;
	}

	public void setCapsCoordinatorEmail1(Long capsCoordinatorEmail1) {
		this.capsCoordinatorEmail1 = capsCoordinatorEmail1;
	}

	public Long getCapsCoordinatorEmail2() {
		return capsCoordinatorEmail2;
	}

	public void setCapsCoordinatorEmail2(Long capsCoordinatorEmail2) {
		this.capsCoordinatorEmail2 = capsCoordinatorEmail2;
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

	public Integer getUnlockCommOccPayRates() {
		return unlockCommOccPayRates;
	}

	public void setUnlockCommOccPayRates(Integer unlockCommOccPayRates) {
		this.unlockCommOccPayRates = unlockCommOccPayRates;
	}

	public Integer getIsAutoTimecardRefresh() {
		return isAutoTimecardRefresh;
	}

	public void setIsAutoTimecardRefresh(Integer isAutoTimecardRefresh) {
		this.isAutoTimecardRefresh = isAutoTimecardRefresh;
	}

	public Integer getIsEmployeePunches() {
		return isEmployeePunches;
	}

	public void setIsEmployeePunches(Integer isEmployeePunches) {
		this.isEmployeePunches = isEmployeePunches;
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

	public Long getIdeor() {
		return ideor;
	}

	public void setIdeor(Long ideor) {
		this.ideor = ideor;
	}

	public Long getIdclientParent() {
		return idclientParent;
	}

	public void setIdclientParent(Long idclientParent) {
		this.idclientParent = idclientParent;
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

	public Long getIdreportGroup() {
		return idreportGroup;
	}

	public void setIdreportGroup(Long idreportGroup) {
		this.idreportGroup = idreportGroup;
	}

	public Long getIddiskFormat() {
		return iddiskFormat;
	}

	public void setIddiskFormat(Long iddiskFormat) {
		this.iddiskFormat = iddiskFormat;
	}

	public Long getIdcostGroup() {
		return idcostGroup;
	}

	public void setIdcostGroup(Long idcostGroup) {
		this.idcostGroup = idcostGroup;
	}

	public Long getIdproductLine() {
		return idproductLine;
	}

	public void setIdproductLine(Long idproductLine) {
		this.idproductLine = idproductLine;
	}

	public Long getIdwcGroup() {
		return idwcGroup;
	}

	public void setIdwcGroup(Long idwcGroup) {
		this.idwcGroup = idwcGroup;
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

	public Long getIdClientBillingPool() {
		return idClientBillingPool;
	}

	public void setIdClientBillingPool(Long idClientBillingPool) {
		this.idClientBillingPool = idClientBillingPool;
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

}
