package com.capspay.model.client;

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
@Table(name = "cl_project")
public class Project implements Serializable {

	private static final long serialVersionUID = -4704880350868689412L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "idProject")
	private Long projectId;

	@Column(name = "idClient")
	private Long clientId;

	@Column(name = "idTracking_key_set")
	private Long trackingKeySetId;

	@Column(name = "idReport_group")
	private Long reportGroupId;

	@Column(name = "idclient_prod_job_num")
	private Long clientProductionJobNumberId;

	@Column(name = "idClient_billing_contact")
	private Long clientBillingContactId;

	@Column(name = "idwc_group")
	private Long wcGroupId;

	@Column(name = "idcost_group")
	private Long costGroupId;

	@Column(name = "Proj_Name")
	private String projectName;

	@Column(name = "job_number")
	private String jobNumber;

	@Column(name = "signatory_number")
	private String signatoryNumber;

	@Column(name = "Contact_Name")
	private String contactName;

	@Column(name = "description")
	private String description;

	@Column(name = "Contact_Phone")
	private String contactPhone;

	@Column(name = "Contact_Email")
	private String contactEmail;

	@Column(name = "contract_type")
	private String contractType;

	@Column(name = "budget")
	private String budget;

	@Column(name = "project_category")
	private String projectCategory;

	@Column(name = "project_special_rule")
	private String projectSpecialRule;
	
	@Column(name = "start_of_producers_week")
	private String startOfProducersWeek;

	@Column(name = "principal_photo_start_date")
	private String principalPhotoStartDate;
	
	@Column(name = "use_french_hours")
	private int isUseFrenchHours;

	@Column(name = "allow_walking_meals")
	private int isAllowWalkingMeals;

	@Column(name = "option_to_waive_MP")
	private int isOptionToWaiveMP;

	@Column(name = "waive_MP")
	private int isWaiveMP;

	@Column(name = "ignore_premium_OT")
	private int isIgnorePremiumOT;

	@Column(name = "travel_at_OT_prem_rate")
	private int isTravelAtOTpremiumRate;

	@Column(name = "force_zero_scale")
	private int isForceZeroScale;
	
	@Column(name = "am_job_num")
	private Long amJobNumber;

	@Column(name = "idUnion_jurisdiction")
	private Long hireLocationId;// Location Id

	@Column(name = "wcomp_type_code")
	private String workersCompensationTypeCode;

	@Column(name = "allow_pay_below_scale")
	private int isAllowPayBelowScale;

	@Column(name = "use_costcode_mapping")
	private int isUseCostCodeMapping;
	
	@Column(name = "am_dept")
	private String amDepartment;
	
	@Column(name = "default_work_zone")
	private String defaultWorkZone;
	
	@Column(name = "default_on_prod")
	private int isDefaulOnProd;

	@Column(name = "default_time_in")
	private BigDecimal defaultTimeIn;

	@Column(name = "default_time_m1_out")
	private BigDecimal defaultTimeM1Out;

	@Column(name = "default_time_m1_in")
	private BigDecimal defaultTimeM1In;

	@Column(name = "default_time_out")
	private BigDecimal defaultTimeOut;
	
	@Column(name = "default_tk1_val")
	private String defaultTK1Value;

	@Column(name = "default_tk2_val")
	private String defaultTK2Value;

	@Column(name = "default_tk3_val")
	private String defaultTK3Value;

	@Column(name = "default_tk4_val")
	private String defaultTK4Value;

	@Column(name = "default_tk5_val")
	private String defaultTK5Value;

	@Column(name = "default_tk6_val")
	private String defaultTK6Value;

	@Column(name = "default_tk7_val")
	private String defaultTK7Value;

	@Column(name = "default_tk8_val")
	private String defaultTK8Value;

	@Column(name = "default_tk9_val")
	private String defaultTK9Value;

	@Column(name = "default_tk10_val")
	private String defaultTK10Value;
	
	@Column(name = "allow_client_use")
	private int isAllowClientUse;

	@Column(name = "is_default_sui_on_res")
	private int isDefaultSUIOnResident;

	@Column(name = "is_default_wc_on_res")
	private int isDefaultWCOnResident;

	@Column(name = "is_no_billing_cutoffs")
	private int isNoBillingCutOffs;

	@Column(name = "is_send_check_to_client")
	private int isSendCheckToClient;

	@Column(name = "check_stub_detail")
	private String checkStubDetail;

	@Column(name = "is_email_reports_to_client")
	private int isEmailReportsToClient;

	@Column(name = "is_zip_reports")
	private int isZipReports;

	@Column(name = "is_calc_flat_percent")
	private int isCalculateFlatPercent;

	@Column(name = "is_active")
	private int isActive;

	@Column(name = "is_internal_use")
	private int isInternalUse;
	
	@Column(name = "is_session")
	private int isSession;

	@Column(name = "is_cfwt_exempt")
	private int isCFWTExempt;

	@Column(name = "is_sick_time_accrual")
	private int isSickTimeAccrual;
	
	@Column(name = "credit_terms")
	private String creditTerms;
	
	@Column(name = "iddisk_format")
	private Long diskFormatId;
	
	@Column(name = "Deleted")
	private int deleted = 0;

	@Column(name = "update_count")
	private int updateCount = 0;

	@Column(name = "update_datetime")
	private Date updateDatetime;

	@Column(name = "update_user")
	private Long updateUser;

	public Long getProjectId() {
		return projectId;
	}

	public void setProjectId(Long projectId) {
		this.projectId = projectId;
	}

	public Long getClientId() {
		return clientId;
	}

	public void setClientId(Long clientId) {
		this.clientId = clientId;
	}

	public Long getTrackingKeySetId() {
		return trackingKeySetId;
	}

	public void setTrackingKeySetId(Long trackingKeySetId) {
		this.trackingKeySetId = trackingKeySetId;
	}

	public Long getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Long reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public Long getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Long clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public Long getClientBillingContactId() {
		return clientBillingContactId;
	}

	public void setClientBillingContactId(Long clientBillingContactId) {
		this.clientBillingContactId = clientBillingContactId;
	}

	public Long getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Long wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public Long getCostGroupId() {
		return costGroupId;
	}

	public void setCostGroupId(Long costGroupId) {
		this.costGroupId = costGroupId;
	}

	public String getProjectName() {
		return projectName;
	}

	public void setProjectName(String projectName) {
		this.projectName = projectName;
	}

	public String getJobNumber() {
		return jobNumber;
	}

	public void setJobNumber(String jobNumber) {
		this.jobNumber = jobNumber;
	}

	public String getSignatoryNumber() {
		return signatoryNumber;
	}

	public void setSignatoryNumber(String signatoryNumber) {
		this.signatoryNumber = signatoryNumber;
	}

	public String getContactName() {
		return contactName;
	}

	public void setContactName(String contactName) {
		this.contactName = contactName;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getContactPhone() {
		return contactPhone;
	}

	public void setContactPhone(String contactPhone) {
		this.contactPhone = contactPhone;
	}

	public String getContactEmail() {
		return contactEmail;
	}

	public void setContactEmail(String contactEmail) {
		this.contactEmail = contactEmail;
	}

	public String getContractType() {
		return contractType;
	}

	public void setContractType(String contractType) {
		this.contractType = contractType;
	}

	public String getBudget() {
		return budget;
	}

	public void setBudget(String budget) {
		this.budget = budget;
	}

	public String getProjectCategory() {
		return projectCategory;
	}

	public void setProjectCategory(String projectCategory) {
		this.projectCategory = projectCategory;
	}

	public String getProjectSpecialRule() {
		return projectSpecialRule;
	}

	public void setProjectSpecialRule(String projectSpecialRule) {
		this.projectSpecialRule = projectSpecialRule;
	}

	public String getStartOfProducersWeek() {
		return startOfProducersWeek;
	}

	public void setStartOfProducersWeek(String startOfProducersWeek) {
		this.startOfProducersWeek = startOfProducersWeek;
	}

	public String getPrincipalPhotoStartDate() {
		return principalPhotoStartDate;
	}

	public void setPrincipalPhotoStartDate(String principalPhotoStartDate) {
		this.principalPhotoStartDate = principalPhotoStartDate;
	}

	public int getIsUseFrenchHours() {
		return isUseFrenchHours;
	}

	public void setIsUseFrenchHours(int isUseFrenchHours) {
		this.isUseFrenchHours = isUseFrenchHours;
	}

	public int getIsAllowWalkingMeals() {
		return isAllowWalkingMeals;
	}

	public void setIsAllowWalkingMeals(int isAllowWalkingMeals) {
		this.isAllowWalkingMeals = isAllowWalkingMeals;
	}

	public int getIsOptionToWaiveMP() {
		return isOptionToWaiveMP;
	}

	public void setIsOptionToWaiveMP(int isOptionToWaiveMP) {
		this.isOptionToWaiveMP = isOptionToWaiveMP;
	}

	public int getIsWaiveMP() {
		return isWaiveMP;
	}

	public void setIsWaiveMP(int isWaiveMP) {
		this.isWaiveMP = isWaiveMP;
	}

	public int getIsIgnorePremiumOT() {
		return isIgnorePremiumOT;
	}

	public void setIsIgnorePremiumOT(int isIgnorePremiumOT) {
		this.isIgnorePremiumOT = isIgnorePremiumOT;
	}

	public int getIsTravelAtOTpremiumRate() {
		return isTravelAtOTpremiumRate;
	}

	public void setIsTravelAtOTpremiumRate(int isTravelAtOTpremiumRate) {
		this.isTravelAtOTpremiumRate = isTravelAtOTpremiumRate;
	}

	public int getIsForceZeroScale() {
		return isForceZeroScale;
	}

	public void setIsForceZeroScale(int isForceZeroScale) {
		this.isForceZeroScale = isForceZeroScale;
	}

	public Long getAmJobNumber() {
		return amJobNumber;
	}

	public void setAmJobNumber(Long amJobNumber) {
		this.amJobNumber = amJobNumber;
	}

	public Long getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Long hireLocationId) {
		this.hireLocationId = hireLocationId;
	}

	public String getWorkersCompensationTypeCode() {
		return workersCompensationTypeCode;
	}

	public void setWorkersCompensationTypeCode(String workersCompensationTypeCode) {
		this.workersCompensationTypeCode = workersCompensationTypeCode;
	}

	public int getIsAllowPayBelowScale() {
		return isAllowPayBelowScale;
	}

	public void setIsAllowPayBelowScale(int isAllowPayBelowScale) {
		this.isAllowPayBelowScale = isAllowPayBelowScale;
	}

	public int getIsUseCostCodeMapping() {
		return isUseCostCodeMapping;
	}

	public void setIsUseCostCodeMapping(int isUseCostCodeMapping) {
		this.isUseCostCodeMapping = isUseCostCodeMapping;
	}

	public String getAmDepartment() {
		return amDepartment;
	}

	public void setAmDepartment(String amDepartment) {
		this.amDepartment = amDepartment;
	}

	public String getDefaultWorkZone() {
		return defaultWorkZone;
	}

	public void setDefaultWorkZone(String defaultWorkZone) {
		this.defaultWorkZone = defaultWorkZone;
	}

	public int getIsDefaulOnProd() {
		return isDefaulOnProd;
	}

	public void setIsDefaulOnProd(int isDefaulOnProd) {
		this.isDefaulOnProd = isDefaulOnProd;
	}

	public BigDecimal getDefaultTimeIn() {
		return defaultTimeIn;
	}

	public void setDefaultTimeIn(BigDecimal defaultTimeIn) {
		this.defaultTimeIn = defaultTimeIn;
	}

	public BigDecimal getDefaultTimeM1Out() {
		return defaultTimeM1Out;
	}

	public void setDefaultTimeM1Out(BigDecimal defaultTimeM1Out) {
		this.defaultTimeM1Out = defaultTimeM1Out;
	}

	public BigDecimal getDefaultTimeM1In() {
		return defaultTimeM1In;
	}

	public void setDefaultTimeM1In(BigDecimal defaultTimeM1In) {
		this.defaultTimeM1In = defaultTimeM1In;
	}

	public BigDecimal getDefaultTimeOut() {
		return defaultTimeOut;
	}

	public void setDefaultTimeOut(BigDecimal defaultTimeOut) {
		this.defaultTimeOut = defaultTimeOut;
	}

	public String getDefaultTK1Value() {
		return defaultTK1Value;
	}

	public void setDefaultTK1Value(String defaultTK1Value) {
		this.defaultTK1Value = defaultTK1Value;
	}

	public String getDefaultTK2Value() {
		return defaultTK2Value;
	}

	public void setDefaultTK2Value(String defaultTK2Value) {
		this.defaultTK2Value = defaultTK2Value;
	}

	public String getDefaultTK3Value() {
		return defaultTK3Value;
	}

	public void setDefaultTK3Value(String defaultTK3Value) {
		this.defaultTK3Value = defaultTK3Value;
	}

	public String getDefaultTK4Value() {
		return defaultTK4Value;
	}

	public void setDefaultTK4Value(String defaultTK4Value) {
		this.defaultTK4Value = defaultTK4Value;
	}

	public String getDefaultTK5Value() {
		return defaultTK5Value;
	}

	public void setDefaultTK5Value(String defaultTK5Value) {
		this.defaultTK5Value = defaultTK5Value;
	}

	public String getDefaultTK6Value() {
		return defaultTK6Value;
	}

	public void setDefaultTK6Value(String defaultTK6Value) {
		this.defaultTK6Value = defaultTK6Value;
	}

	public String getDefaultTK7Value() {
		return defaultTK7Value;
	}

	public void setDefaultTK7Value(String defaultTK7Value) {
		this.defaultTK7Value = defaultTK7Value;
	}

	public String getDefaultTK8Value() {
		return defaultTK8Value;
	}

	public void setDefaultTK8Value(String defaultTK8Value) {
		this.defaultTK8Value = defaultTK8Value;
	}

	public String getDefaultTK9Value() {
		return defaultTK9Value;
	}

	public void setDefaultTK9Value(String defaultTK9Value) {
		this.defaultTK9Value = defaultTK9Value;
	}

	public String getDefaultTK10Value() {
		return defaultTK10Value;
	}

	public void setDefaultTK10Value(String defaultTK10Value) {
		this.defaultTK10Value = defaultTK10Value;
	}

	public int getIsAllowClientUse() {
		return isAllowClientUse;
	}

	public void setIsAllowClientUse(int isAllowClientUse) {
		this.isAllowClientUse = isAllowClientUse;
	}

	public int getIsDefaultSUIOnResident() {
		return isDefaultSUIOnResident;
	}

	public void setIsDefaultSUIOnResident(int isDefaultSUIOnResident) {
		this.isDefaultSUIOnResident = isDefaultSUIOnResident;
	}

	public int getIsDefaultWCOnResident() {
		return isDefaultWCOnResident;
	}

	public void setIsDefaultWCOnResident(int isDefaultWCOnResident) {
		this.isDefaultWCOnResident = isDefaultWCOnResident;
	}

	public int getIsNoBillingCutOffs() {
		return isNoBillingCutOffs;
	}

	public void setIsNoBillingCutOffs(int isNoBillingCutOffs) {
		this.isNoBillingCutOffs = isNoBillingCutOffs;
	}

	public int getIsSendCheckToClient() {
		return isSendCheckToClient;
	}

	public void setIsSendCheckToClient(int isSendCheckToClient) {
		this.isSendCheckToClient = isSendCheckToClient;
	}

	public String getCheckStubDetail() {
		return checkStubDetail;
	}

	public void setCheckStubDetail(String checkStubDetail) {
		this.checkStubDetail = checkStubDetail;
	}

	public int getIsEmailReportsToClient() {
		return isEmailReportsToClient;
	}

	public void setIsEmailReportsToClient(int isEmailReportsToClient) {
		this.isEmailReportsToClient = isEmailReportsToClient;
	}

	public int getIsZipReports() {
		return isZipReports;
	}

	public void setIsZipReports(int isZipReports) {
		this.isZipReports = isZipReports;
	}

	public int getIsCalculateFlatPercent() {
		return isCalculateFlatPercent;
	}

	public void setIsCalculateFlatPercent(int isCalculateFlatPercent) {
		this.isCalculateFlatPercent = isCalculateFlatPercent;
	}

	public int getIsActive() {
		return isActive;
	}

	public void setIsActive(int isActive) {
		this.isActive = isActive;
	}

	public int getIsInternalUse() {
		return isInternalUse;
	}

	public void setIsInternalUse(int isInternalUse) {
		this.isInternalUse = isInternalUse;
	}

	public int getIsSession() {
		return isSession;
	}

	public void setIsSession(int isSession) {
		this.isSession = isSession;
	}

	public int getIsCFWTExempt() {
		return isCFWTExempt;
	}

	public void setIsCFWTExempt(int isCFWTExempt) {
		this.isCFWTExempt = isCFWTExempt;
	}

	public int getIsSickTimeAccrual() {
		return isSickTimeAccrual;
	}

	public void setIsSickTimeAccrual(int isSickTimeAccrual) {
		this.isSickTimeAccrual = isSickTimeAccrual;
	}

	public String getCreditTerms() {
		return creditTerms;
	}

	public void setCreditTerms(String creditTerms) {
		this.creditTerms = creditTerms;
	}

	public Long getDiskFormatId() {
		return diskFormatId;
	}

	public void setDiskFormatId(Long diskFormatId) {
		this.diskFormatId = diskFormatId;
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

}
