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
@Table(name = "Cl_Project")
public class Project implements Serializable {

	private static final long serialVersionUID = -4704880350868689412L;

	@Id
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	@Column(name = "Project_Id")
	private Integer projectId;

	@Column(name = "Client_Id")
	private Integer clientId;

	@Column(name = "Tracking_Key_Set_Id")
	private Integer trackingKeySetId;

	@Column(name = "Report_Group_Id")
	private Integer reportGroupId;

	@Column(name = "Client_Prod_Job_Num_Id")
	private Integer clientProductionJobNumberId;

	@Column(name = "Client_Billing_Contact_Id")
	private Integer clientBillingContactId;

	@Column(name = "Wc_Group_Id")
	private Integer wcGroupId;

	@Column(name = "Cost_Group_Id")
	private Integer costGroupId;

	@Column(name = "Proj_Name")
	private String projectName;

	@Column(name = "Job_Number")
	private String jobNumber;

	@Column(name = "Signatory_Number")
	private String signatoryNumber;

	@Column(name = "Contact_Name")
	private String contactName;

	@Column(name = "Description")
	private String description;

	@Column(name = "Contact_Phone")
	private String contactPhone;

	@Column(name = "Contact_Email")
	private String contactEmail;

	@Column(name = "Start_Of_Producers_Week")
	private String startOfProducersWeek;

	@Column(name = "Principal_Photo_Start_Date")
	private String principalPhotoStartDate;

	@Column(name = "Is_Use_French_Hours")
	private int isUseFrenchHours;

	@Column(name = "Is_Allow_Walking_Meals")
	private int isAllowWalkingMeals;

	@Column(name = "Is_Option_To_Waive_Mp")
	private int isOptionToWaiveMP;

	@Column(name = "Is_Waive_Mp")
	private int isWaiveMP;

	@Column(name = "Is_Ignore_Premium_Ot")
	private int isIgnorePremiumOT;

	@Column(name = "Is_Travel_At_Ot_Prem_Rate")
	private int isTravelAtOTpremiumRate;

	@Column(name = "Is_Force_Zero_Scale")
	private int isForceZeroScale;

	@Column(name = "Am_Job_Num")
	private Integer amJobNumber;

	@Column(name = "Hire_Location_Id")
	private Integer hireLocationId;// Location Id

	@Column(name = "Wcomp_Type_Code")
	private String workersCompensationTypeCode;

	@Column(name = "Is_Allow_Pay_Below_Scale")
	private int isAllowPayBelowScale;

	@Column(name = "Is_Use_Costcode_Mapping")
	private int isUseCostCodeMapping;


	@Column(name = "Default_Work_Zone")
	private String defaultWorkZone;

	@Column(name = "Is_Default_On_Prod")
	private Integer isDefaultOnProd;

	@Column(name = "Default_Time_In")
	private BigDecimal defaultTimeIn;

	@Column(name = "Default_Time_M1_Out")
	private BigDecimal defaultTimeM1Out;

	@Column(name = "Default_Time_M1_In")
	private BigDecimal defaultTimeM1In;

	@Column(name = "Default_Time_Out")
	private BigDecimal defaultTimeOut;

	@Column(name = "Default_Tk1_Val")
	private String defaultTK1Value;

	@Column(name = "Default_Tk2_Val")
	private String defaultTK2Value;

	@Column(name = "Default_Tk3_Val")
	private String defaultTK3Value;

	@Column(name = "Default_Tk4_Val")
	private String defaultTK4Value;

	@Column(name = "Default_Tk5_Val")
	private String defaultTK5Value;

	@Column(name = "Default_Tk6_Val")
	private String defaultTK6Value;

	@Column(name = "Default_Tk7_Val")
	private String defaultTK7Value;

	@Column(name = "Default_Tk8_Val")
	private String defaultTK8Value;

	@Column(name = "Default_Tk9_Val")
	private String defaultTK9Value;

	@Column(name = "Default_Tk10_Val")
	private String defaultTK10Value;

	@Column(name = "Is_Allow_Client_Use")
	private int isAllowClientUse;

	@Column(name = "Is_Default_Sui_On_Res")
	private int isDefaultSUIOnResident;

	@Column(name = "Is_Default_Wc_On_Res")
	private int isDefaultWCOnResident;

	@Column(name = "Is_No_Billing_Cutoffs")
	private int isNoBillingCutOffs;

	@Column(name = "Is_Send_Check_To_Client")
	private int isSendCheckToClient;

	@Column(name = "Check_Stub_Detail")
	private String checkStubDetail;

	@Column(name = "Is_Email_Reports_To_Client")
	private int isEmailReportsToClient;



	@Column(name = "Is_Active")
	private int isActive;

	@Column(name = "Is_Internal_Use")
	private int isInternalUse;

	@Column(name = "Is_Other_Pay")
	private int isSession;

	@Column(name = "Is_Deleted")
	private int deleted;

	@Column(name = "Update_Count")
	private int updateCount;

	@Column(name = "Updated_On")
	private Date updateDatetime;

	@Column(name = "Updated_By")
	private Integer updateUser;

	@Column(name = "Is_Cfwt_Exempt")
	private int isCFWTExempt;

	@Column(name = "Is_Sick_Time_Accrual")
	private int isSickTimeAccrual;

	@Column(name = "Credit_Terms")
	private String creditTerms;

	@Column(name = "Disk_Format_Id")
	private Integer diskFormatId;

	@Column(name = "Project_Special_Rule_Id")
	private Integer projectSpecialRuleId;

	@Column(name = "Contract_Type_Id")
	private Integer contractTypeId;

	@Column(name = "Budget_Type_Id")
	private Integer budgetTypeId;

	@Column(name = "Department_Id")
	private Integer departmentId;

	@Column(name = "Project_Category_Id")
	private Integer projectCategoryId;

	@Column(name = "Garnishment_Work_Week")
	private Integer garnishmentWorkWeek;

	@Column(name = "CC_project")
	private Long cCproject;

	@Column(name = "Product_Line_Id")
	private Integer productLineId;

	@Column(name = "is_Allow_Special_Character_TK_Values")
	private Integer isAllowSpecialCharacterTKValues;

	@Column(name= "Pay_Frequency")
	private String payFrequency;

	@Column(name = "Extras_Project_Type_Id")
	private Integer extrasProjectTypeId;

	@Column(name = "Project_Org_Id")
	private Integer projectOrgId;

	@Column(name = "Is_Tax_Incentive_Project")
	private Integer isTaxIncentiveProject;

	@Column(name = "Is_Exclude_From_WComp_Validation")
	private Integer isExcludeFromWCompValidation;

	@Column(name = "Project_Org_Edits_Id")
	private Integer projectOrgEditsId;

	@Column(name = "Project_Org_Invoices_Id")
	private Integer projectOrgInvoicesId;

	@Column(name = "Is_Studio_Plus_Folder_Created")
	private Integer	isOnboardedToStudioPlus;

	@Column(name = "IPCP_Assessment_Type")
	private Integer ipcpAssessmentType;

	@Column(name = "Is_White_Listed_In_IPCP")
	private Integer	isWhiteListedInIPCP;

	@Column(name = "IPCP_Project_Id")
	private Integer ipcpProjectId;

	@Column(name = "Last_Payroll_Input_Id")
	private Long lastPayrollInputId;

	@Column(name = "Estimated_Wrap_Date")
	private Date estimatedWrapDate;

	@Column(name = "Is_Use_Nondiscretionary_Paycodes")
	private Integer isUseNondiscretionaryPaycodes;

	@Column(name = "Source")
	private String source;
	
	@Column(name="Tenant_Id")
	private Integer tenantId;
	

	public Integer getExtrasProjectTypeId() {
		return extrasProjectTypeId;
	}

	public void setExtrasProjectTypeId(Integer extrasProjectTypeId) {
		this.extrasProjectTypeId = extrasProjectTypeId;
	}

	public Integer getProjectId() {
		return projectId;
	}

	public void setProjectId(Integer projectId) {
		this.projectId = projectId;
	}

	public Integer getClientId() {
		return clientId;
	}

	public void setClientId(Integer clientId) {
		this.clientId = clientId;
	}

	public Integer getTrackingKeySetId() {
		return trackingKeySetId;
	}

	public void setTrackingKeySetId(Integer trackingKeySetId) {
		this.trackingKeySetId = trackingKeySetId;
	}

	public Integer getReportGroupId() {
		return reportGroupId;
	}

	public void setReportGroupId(Integer reportGroupId) {
		this.reportGroupId = reportGroupId;
	}

	public Integer getClientProductionJobNumberId() {
		return clientProductionJobNumberId;
	}

	public void setClientProductionJobNumberId(Integer clientProductionJobNumberId) {
		this.clientProductionJobNumberId = clientProductionJobNumberId;
	}

	public Integer getClientBillingContactId() {
		return clientBillingContactId;
	}

	public void setClientBillingContactId(Integer clientBillingContactId) {
		this.clientBillingContactId = clientBillingContactId;
	}

	public Integer getWcGroupId() {
		return wcGroupId;
	}

	public void setWcGroupId(Integer wcGroupId) {
		this.wcGroupId = wcGroupId;
	}

	public Integer getCostGroupId() {
		return costGroupId;
	}

	public void setCostGroupId(Integer costGroupId) {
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

	public Integer getContractTypeId() {
		return contractTypeId;
	}

	public void setContractTypeId(Integer contractTypeId) {
		this.contractTypeId = contractTypeId;
	}

	public Integer getBudgetTypeId() {
		return budgetTypeId;
	}

	public void setBudgetTypeId(Integer budgetTypeId) {
		this.budgetTypeId = budgetTypeId;
	}

	public Integer getProjectCategoryId() {
		return projectCategoryId;
	}

	public void setProjectCategoryId(Integer projectCategoryId) {
		this.projectCategoryId = projectCategoryId;
	}

	public Integer getProjectSpecialRuleId() {
		return projectSpecialRuleId;
	}

	public void setProjectSpecialRuleId(Integer projectSpecialRuleId) {
		this.projectSpecialRuleId = projectSpecialRuleId;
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

	public Integer getAmJobNumber() {
		return amJobNumber;
	}

	public void setAmJobNumber(Integer amJobNumber) {
		this.amJobNumber = amJobNumber;
	}

	public Integer getHireLocationId() {
		return hireLocationId;
	}

	public void setHireLocationId(Integer hireLocationId) {
		this.hireLocationId = hireLocationId;
	}

	public String getWorkersCompensationTypeCode() {
		return workersCompensationTypeCode;
	}

	public void setWorkersCompensationTypeCode(
			String workersCompensationTypeCode) {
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

	public Integer getDepartmentId() {
		return departmentId;
	}

	public void setDepartmentId(Integer departmentId) {
		this.departmentId = departmentId;
	}

	public String getDefaultWorkZone() {
		return defaultWorkZone;
	}

	public void setDefaultWorkZone(String defaultWorkZone) {
		this.defaultWorkZone = defaultWorkZone;
	}

	public Integer getIsDefaultOnProd() {
		return isDefaultOnProd;
	}

	public void setIsDefaultOnProd(Integer isDefaultOnProd) {
		this.isDefaultOnProd = isDefaultOnProd;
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

	public Integer getDiskFormatId() {
		return diskFormatId;
	}

	public void setDiskFormatId(Integer diskFormatId) {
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

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getGarnishmentWorkWeek() {
		return garnishmentWorkWeek;
	}

	public void setGarnishmentWorkWeek(Integer garnishmentWorkWeek) {
		this.garnishmentWorkWeek = garnishmentWorkWeek;
	}

	public Integer getProductLineId() {
		return productLineId;
	}

	public void setProductLineId(Integer productLineId) {
		this.productLineId = productLineId;
	}

	public Integer getIsAllowSpecialCharacterTKValues() {
		return isAllowSpecialCharacterTKValues;
	}

	public void setIsAllowSpecialCharacterTKValues(Integer isAllowSpecialCharacterTKValues) {
		this.isAllowSpecialCharacterTKValues = isAllowSpecialCharacterTKValues;
	}

	public String getPayFrequency() {
		return payFrequency;
	}

	public void setPayFrequency(String payFrequency) {
		this.payFrequency = payFrequency;
	}

	public Integer getIsTaxIncentiveProject() {
		return isTaxIncentiveProject;
	}

	public void setIsTaxIncentiveProject(Integer isTaxIncentiveProject) {
		this.isTaxIncentiveProject = isTaxIncentiveProject;
	}

	public Integer getIsExcludeFromWCompValidation() {
		return isExcludeFromWCompValidation;
	}

	public void setIsExcludeFromWCompValidation(Integer isExcludeFromWCompValidation) {
		this.isExcludeFromWCompValidation = isExcludeFromWCompValidation;
	}

	public Integer getIsOnboardedToStudioPlus() { return isOnboardedToStudioPlus;}

	public void setIsOnboardedToStudioPlus(Integer isOnboardedToStudioPlus) {
		this.isOnboardedToStudioPlus = isOnboardedToStudioPlus; }


	public Integer getIsWhiteListedInIPCP() { return isWhiteListedInIPCP; }

	public void setIsWhiteListedInIPCP(Integer isWhiteListedInIPCP) {
		this.isWhiteListedInIPCP = isWhiteListedInIPCP; }

	public Integer getIpcpAssessmentType() { return ipcpAssessmentType; }

	public void setIpcpAssessmentType(Integer ipcpAssessmentType) {
		this.ipcpAssessmentType = ipcpAssessmentType; }


	public Long getLastPayrollInputId() {
		return lastPayrollInputId;
	}

	public void setLastPayrollInputId(Long lastPayrollInputId) {
		this.lastPayrollInputId = lastPayrollInputId;
	}

	public Date getEstimatedWrapDate() {
		return estimatedWrapDate;
	}

	public void setEstimatedWrapDate(Date estimatedWrapDate) {
		this.estimatedWrapDate = estimatedWrapDate;
	}

	public Integer getIsUseNondiscretionaryPaycodes() {
		return isUseNondiscretionaryPaycodes;
	}

	public void setIsUseNondiscretionaryPaycodes(Integer isUseNondiscretionaryPaycodes) {
		this.isUseNondiscretionaryPaycodes = isUseNondiscretionaryPaycodes;
	}
	
	public Integer getIpcpProjectId() {
		return ipcpProjectId;
	}

	public void setIpcpProjectId(Integer ipcpProjectId) {
		this.ipcpProjectId = ipcpProjectId;
	}

	public String getSource() {
		return source;
	}

	public void setSource(String source) {
		this.source = source;
	}

	public Integer getTenantId() {
		return tenantId;
	}

	public void setTenantId(Integer tenantId) {
		this.tenantId = tenantId;
	}

	public Long getCCproject() {
		return cCproject;
	}

	public void setcCproject(Long cCproject) {this.cCproject = cCproject;}

	public Integer getProjectOrgId() {
		return projectOrgId;
	}

	public void setProjectOrgId(Integer projectOrgId) {this.projectOrgId = projectOrgId;}

	public Integer getProjectOrgEditsId() {
		return projectOrgEditsId;
	}

	public void setProjectOrgEditsId(Integer projectOrgEditsId) {this.projectOrgEditsId = projectOrgEditsId;}

	public Integer getProjectOrgInvoicesId() {
		return projectOrgInvoicesId;
	}

	public void setProjectOrgInvoicesId(Integer projectOrgInvoicesId) {this.projectOrgInvoicesId = projectOrgInvoicesId;}

}
