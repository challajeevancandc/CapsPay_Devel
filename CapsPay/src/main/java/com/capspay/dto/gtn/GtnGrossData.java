package com.capspay.dto.gtn;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.io.Serializable;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;

import com.capspay.dto.timecard.DeductionDto;
import com.capspay.utils.GtnConstants;
import com.symmetry.ste.CalcMethod;
import com.symmetry.ste.FederalFilingStatus;
import com.symmetry.ste.WageType;

public class GtnGrossData implements Serializable {

	private static final long serialVersionUID = 1L;

	private Long invoiceGroupId;
	private String payDate;
	private String effectiveDate;

	private String origAddressPayDate = EMPTY_STRING;
	private String origW4PayDate = EMPTY_STRING;

	private Integer unionContractId;
	private CalcMethod federalCalcMethod = CalcMethod.ANNUALIZED;
	private BigDecimal futaRate = GtnConstants.FUTA_RATE;
	private BigDecimal futaCreditReductionRate = BigDecimal.ZERO;

	// Employee Federal Withholding Certificate Info
	private Long eorEmployeeW4FedId = null;
	private int isExemptW4Fwt;
	private int isCfwtExempt;
	private int isExemptW4FwtExpired;
	private String exemptW4FwtExpiry;
	private FederalFilingStatus filingStatus = FederalFilingStatus.MARRIED;
	private int numberExemptions = 2;
	private int isRoundFwt;
	private BigDecimal additionalWh = BigDecimal.ZERO;
	private Integer taxTypeId;
	private Integer prevEorEmployeeId = 0;
	private BigDecimal prevNYPFLAmount = BigDecimal.ZERO;
	private int isFLIwages;
	private int isFLIProcess;
	private int isCurrentW4Federal;
	

	// Employee Information
	private int eorId;
	private Integer eorEmployeeId;
	private int employeeTypeId;
	private String ssn;
	private String employeeType;
	private Integer eorLoanOutCorpId = null;
	private String fedId;
	private String citizenStatus;
	private String payFrequncey;
	private int isPayToAgent;
	private Integer agentId;
	private String lastName;
	private String firstName;
	private String middleInitial;
	private Integer eorEmployeeAddressResidentId = null;
	private Long eorEmployeeAddressMailingId = null;

	// Employee Type exemption Flags
	private int isExemptFwt;
	private int isExemptFica;
	private int isExemptFicaEmployer;
	private int isExemptMedi;
	private int isExemptFuta;
	private int isExemptSwt;
	private int isExemptLwt;
	private int isExemptSdi;
	private int isExemptSuta;
	private int isExemptLocal;
	private int isSymmetryNra;

	private String payType;
	private String resLocationCode = EMPTY_STRING;
	private String resMunicipalityCode = EMPTY_STRING;
	private String resSchoolDistrictCode = EMPTY_STRING;
	private String resTransitDistrictCode = EMPTY_STRING;
	private String resStateCode = EMPTY_STRING;
	private String resAddress1 = EMPTY_STRING;
	private String resCity = EMPTY_STRING;
	private String resState = EMPTY_STRING;
	private String resZip = EMPTY_STRING;
	private String resCountry = EMPTY_STRING;
	private String sutaStateCode = EMPTY_STRING;
	private String sutaStateAbbrev = EMPTY_STRING;
	private String supplementalRateStateCode = EMPTY_STRING;
	private int isNoBillFutaCr;
	private int isForceSuiOnRes;
	private int isSuiResState;
	private int isSpecifySuiState;
	private int isNoWorkInResidentLocality = 1;
	private int isNoWorkInResidentState = 1;
	private BigDecimal currentPeriodSUIWages = BigDecimal.ZERO;

	private Long paySheetId = null;
	private int payYearMonth;
	private int isAdjustOrigGeocode;
	private int isAdjustOrigFedStateW4;
	private String workCity;
	private String locationCode;
	private BigDecimal ytdTaxableSupplemental;
	private boolean supplemental;
	private BigDecimal supplementalRate;

	private Long timecardHeaderId;

	private int payPeriod;

	private int payMonth;
	private int payQuarter;
	private int workPeriod;
	private int workMonth;
	private int workQuarter;

	private String startOfWeek;
	private String workStartDate;
	private String workEndDate;
	private String taxType;
	private String taxGeoCode;

	private String wcCode;
	private Integer updateUser;
	private Integer locationId;
	private String country;
	private int isCombineTaxesForEmployee;
	private String taxDescription;
	private String calculatedBy;
	private int numberOfInvoicesInInvoiceGroup = 0;
	
	private BigDecimal fedWages = BigDecimal.ZERO;
	private BigDecimal canadaFedWages = BigDecimal.ZERO;
	private BigDecimal fedHours = BigDecimal.ZERO;
	private BigDecimal fedSupplementalWages = BigDecimal.ZERO;
	private WageType fedWageType = WageType.REGULAR; // Could be Supplemental
	private BigDecimal taxGrossWages = BigDecimal.ZERO;

	private BigDecimal ytdFitTaxes = BigDecimal.ZERO;
	private BigDecimal ytdFitWages = BigDecimal.ZERO;
	private BigDecimal ytdFitCalculatedOn = BigDecimal.ZERO;
	private BigDecimal ytdFitSupplementalWages = BigDecimal.ZERO;

	private BigDecimal ytdFicaTaxes = BigDecimal.ZERO;
	private BigDecimal ytdFicaWages = BigDecimal.ZERO;
	private BigDecimal ytdFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal ytdErFicaTaxes = BigDecimal.ZERO;
	private BigDecimal ytdErFicaWages = BigDecimal.ZERO;
	private BigDecimal ytdErFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal ytdMediTaxes = BigDecimal.ZERO;
	private BigDecimal ytdMediWages = BigDecimal.ZERO;
	private BigDecimal ytdMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal ytdMedi2Taxes = BigDecimal.ZERO;
	private BigDecimal ytdMedi2Wages = BigDecimal.ZERO;
	private BigDecimal ytdMedi2CalculatedOn = BigDecimal.ZERO;

	private BigDecimal ytdErMediTaxes = BigDecimal.ZERO;
	private BigDecimal ytdErMediWages = BigDecimal.ZERO;
	private BigDecimal ytdErMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal ytdErFutaTaxes = BigDecimal.ZERO;
	private BigDecimal ytdErFutaWages = BigDecimal.ZERO;
	private BigDecimal ytdErFutaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal ytdErFutaSupTaxes = BigDecimal.ZERO;
	private BigDecimal ytdErFutaSupWages = BigDecimal.ZERO;
	private BigDecimal ytdErFutaSupCalculatedOn = BigDecimal.ZERO;

	private BigDecimal qtdFitTaxes = BigDecimal.ZERO;
	private BigDecimal qtdFitWages = BigDecimal.ZERO;
	private BigDecimal qtdFitSupplementalWages = BigDecimal.ZERO;

	private BigDecimal qtdFicaTaxes = BigDecimal.ZERO;
	private BigDecimal qtdFicaWages = BigDecimal.ZERO;
	private BigDecimal qtdFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal qtdErFicaTaxes = BigDecimal.ZERO;
	private BigDecimal qtdErFicaWages = BigDecimal.ZERO;
	private BigDecimal qtdErFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal qtdMediTaxes = BigDecimal.ZERO;
	private BigDecimal qtdMediWages = BigDecimal.ZERO;
	private BigDecimal qtdMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal qtdErMediTaxes = BigDecimal.ZERO;
	private BigDecimal qtdErMediWages = BigDecimal.ZERO;
	private BigDecimal qtdErMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal qtdErFutaTaxes = BigDecimal.ZERO;
	private BigDecimal qtdErFutaWages = BigDecimal.ZERO;
	private BigDecimal qtdErFutaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal mtdFitTaxes = BigDecimal.ZERO;
	private BigDecimal mtdFitWages = BigDecimal.ZERO;
	private BigDecimal mtdFitSupplementalWages = BigDecimal.ZERO;

	private BigDecimal mtdFicaTaxes = BigDecimal.ZERO;
	private BigDecimal mtdFicaWages = BigDecimal.ZERO;
	private BigDecimal mtdFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal mtdErFicaTaxes = BigDecimal.ZERO;
	private BigDecimal mtdErFicaWages = BigDecimal.ZERO;
	private BigDecimal mtdErFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal mtdMediTaxes = BigDecimal.ZERO;
	private BigDecimal mtdMediWages = BigDecimal.ZERO;
	private BigDecimal mtdMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal mtdErMediTaxes = BigDecimal.ZERO;
	private BigDecimal mtdErMediWages = BigDecimal.ZERO;
	private BigDecimal mtdErMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal mtdErFutaTaxes = BigDecimal.ZERO;
	private BigDecimal mtdErFutaWages = BigDecimal.ZERO;
	private BigDecimal mtdErFutaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal cpFitTaxes = BigDecimal.ZERO;
	private BigDecimal cpFitWages = BigDecimal.ZERO;
	private BigDecimal cpFitSupplementalWages = BigDecimal.ZERO;

	private BigDecimal cpFicaTaxes = BigDecimal.ZERO;
	private BigDecimal cpFicaWages = BigDecimal.ZERO;
	private BigDecimal cpFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal cpErFicaTaxes = BigDecimal.ZERO;
	private BigDecimal cpErFicaWages = BigDecimal.ZERO;
	private BigDecimal cpErFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal cpMediTaxes = BigDecimal.ZERO;
	private BigDecimal cpMediWages = BigDecimal.ZERO;
	private BigDecimal cpMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal cpErMediTaxes = BigDecimal.ZERO;
	private BigDecimal cpErMediWages = BigDecimal.ZERO;
	private BigDecimal cpErMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal cpErFutaTaxes = BigDecimal.ZERO;
	private BigDecimal cpErFutaWages = BigDecimal.ZERO;
	private BigDecimal cpErFutaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal wages = BigDecimal.ZERO;
	private BigDecimal hours = BigDecimal.ZERO;

	private Map<String, GtnGrossYtdData> ytdStateTaxGross = new HashMap<String, GtnGrossYtdData>();
	private Map<String, GtnGrossYtdData> qtdStateTaxGross = new HashMap<String, GtnGrossYtdData>();
	private Map<String, GtnGrossYtdData> mtdStateTaxGross = new HashMap<String, GtnGrossYtdData>();
	private Map<String, GtnGrossYtdData> currentPayGrossList = new HashMap<String, GtnGrossYtdData>();

	private TreeMap<String, DeductionDto> preTaxDeductions;
	private TreeMap<String, DeductionDto> postTaxDeductions;

	private List<GtnGrossDataDetail> locationGrossDetails = new ArrayList<GtnGrossDataDetail>();
	
	private List<GtnStateGrossDataDetails> stateGrossDetails = new ArrayList<GtnStateGrossDataDetails>();
	
	private List<GtnStateGrossDataDetails> stateSuppGrossDetails = new ArrayList<GtnStateGrossDataDetails>();
	
	private Map<String, List<GtnStateW4Dto>> stateW4InfoList = new HashMap<String, List<GtnStateW4Dto>>();
	
	private TreeMap<String, String> stateTranslations = new TreeMap<String, String>();
	
	private Map<String, BigDecimal> sutaRates = new HashMap<String, BigDecimal>();
	
	private Map<String, Boolean> exemptW4Swt = new HashMap<String, Boolean>();
	
	private Map<String, Boolean> exemptW4Local = new HashMap<String, Boolean>();
	
	private Map<String, Boolean> exemptW4LocalEr = new HashMap<String, Boolean>();
	
	private Map<String, BigDecimal> additionalSwtWh = new HashMap<String, BigDecimal>();
	
	private Map<String, Boolean> stateNonResCertificate = new HashMap<String, Boolean>();
	
	List<GtnFcrData> fcrList = new ArrayList<GtnFcrData>();
	
	// TreeMap<String, GarnishmentData> garnishments;

	// TreeMap<String, MinorTrustFundData> minorTrustFunds;

	private List<GtnNonSymmetryTaxDataDto> nonSymmetryTaxes;
	
	// For calculated 
	private List<GtnCalculatedTaxData> calculatedTaxList = new ArrayList<GtnCalculatedTaxData>();
	
	private List<GtnCalculatedTaxData> calculatedFlatTaxList = new ArrayList<GtnCalculatedTaxData>();
	
	
	private List<GtnCalculatedTaxData> calculatedTaxes = new ArrayList<GtnCalculatedTaxData>();
	
	private BigDecimal futaSubjectWages = BigDecimal.ZERO;  
	private BigDecimal additionalFuta = BigDecimal.ZERO;
	private BigDecimal additionalSutaWages = BigDecimal.ZERO;
	private int isBilling;

	private Map<String, String> applicableTaxList = new HashMap<String, String>();
	
	private List<GtnDeductionDto> deductionList =  new ArrayList<GtnDeductionDto>();
	
	private List<CanadaTaxsDto> canadaDeductionslist =  new ArrayList<CanadaTaxsDto>();
	
	private List<String> stateUnregisteredCorps = new ArrayList<>();
	
	private int hasHeadTaxes = 0;
	
	private int hasPopTaxes = 0;
	
	private int hasFutaTaxes = 0;
	
	private int hasStateWithFutaCreditReduction = 0;
	
	Map<String, MtdLocalTaxLimitData> mtdLocalTaxes = new HashMap<String, MtdLocalTaxLimitData>();
	
	private BigDecimal overWageBase = BigDecimal.ZERO;
	
	private int isSupplementalPay = 0;

	private BigDecimal overTimeWage= BigDecimal.ZERO;

	public BigDecimal getOverTimeWage() {
		return overTimeWage;
	}

	public void setOverTimeWage(BigDecimal overTimeWage) {
		this.overTimeWage = overTimeWage;
	}

	private BigDecimal overTimeWageHours;

	public BigDecimal getOverTimeWageHours() {
		return overTimeWageHours;
	}

	public void setOverTimeWageHours(BigDecimal overTimeWageHours) {
		this.overTimeWageHours = overTimeWageHours;
	}

	private BigDecimal totalNonTaxableStateWages = BigDecimal.ZERO;
	
	private BigDecimal totalTaxableStateWages = BigDecimal.ZERO;
	
	private BigDecimal totalPaWages = BigDecimal.ZERO;
	
	private BigDecimal totalNjWages = BigDecimal.ZERO;
	
	private int numberOfNonWhStates = 0;
	
	private int totalExemptForDetroit = 0;
	
	private BigDecimal nonTaxableFicaAndMediGrossValue = BigDecimal.ZERO;
	
	private BigDecimal nonTaxableFicaAndMediGrossSupplementalValue = BigDecimal.ZERO;
	
	private int isPreTaxDeductionApplied = 0;
	
	private BigDecimal nonTaxableSDIGrossValue = BigDecimal.ZERO;
	
	private BigDecimal nonTaxableSDIGrossSupplementalValue = BigDecimal.ZERO;
	
	private BigDecimal caSDIExemptWages = BigDecimal.ZERO;
	
	private BigDecimal handlingFee = BigDecimal.ZERO;
	
	private Integer includeGTLIncomeInFIT;
	
	private List<TaxOverrideAmountDto> taxOverrideAmountList = new ArrayList<TaxOverrideAmountDto>();
	
	public Long getInvoiceGroupId() {
		return invoiceGroupId;
	}

	public void setInvoiceGroupId(Long invoiceGroupId) {
		this.invoiceGroupId = invoiceGroupId;
	}

	public String getPayDate() {
		return payDate;
	}

	public void setPayDate(String payDate) {
		this.payDate = payDate;
	}

	public String getEffectiveDate() {
		return effectiveDate;
	}

	public void setEffectiveDate(String effectiveDate) {
		this.effectiveDate = effectiveDate;
	}

	public String getOrigAddressPayDate() {
		return origAddressPayDate;
	}

	public void setOrigAddressPayDate(String origAddressPayDate) {
		this.origAddressPayDate = origAddressPayDate;
	}

	public String getOrigW4PayDate() {
		return origW4PayDate;
	}

	public void setOrigW4PayDate(String origW4PayDate) {
		this.origW4PayDate = origW4PayDate;
	}

	public Integer getUnionContractId() {
		return unionContractId;
	}

	public void setUnionContractId(Integer unionContractId) {
		this.unionContractId = unionContractId;
	}

	public CalcMethod getFederalCalcMethod() {
		return federalCalcMethod;
	}

	public void setFederalCalcMethod(CalcMethod federalCalcMethod) {
		this.federalCalcMethod = federalCalcMethod;
	}

	public BigDecimal getFutaRate() {
		return futaRate;
	}

	public void setFutaRate(BigDecimal futaRate) {
		this.futaRate = futaRate;
	}

	public BigDecimal getFutaCreditReductionRate() {
		return futaCreditReductionRate;
	}

	public void setFutaCreditReductionRate(BigDecimal futaCreditReductionRate) {
		this.futaCreditReductionRate = futaCreditReductionRate;
	}

	public Long getEorEmployeeW4FedId() {
		return eorEmployeeW4FedId;
	}

	public void setEorEmployeeW4FedId(Long eorEmployeeW4FedId) {
		this.eorEmployeeW4FedId = eorEmployeeW4FedId;
	}

	public int getIsExemptW4Fwt() {
		return isExemptW4Fwt;
	}

	public void setIsExemptW4Fwt(int isExemptW4Fwt) {
		this.isExemptW4Fwt = isExemptW4Fwt;
	}

	public int getIsCfwtExempt() {
		return isCfwtExempt;
	}

	public void setIsCfwtExempt(int isCfwtExempt) {
		this.isCfwtExempt = isCfwtExempt;
	}

	public int getIsExemptW4FwtExpired() {
		return isExemptW4FwtExpired;
	}

	public void setIsExemptW4FwtExpired(int isExemptW4FwtExpired) {
		this.isExemptW4FwtExpired = isExemptW4FwtExpired;
	}

	public String getExemptW4FwtExpiry() {
		return exemptW4FwtExpiry;
	}

	public List<GtnCalculatedTaxData> getCalculatedTaxList() {
		return calculatedTaxList;
	}

	public void setCalculatedTaxList(List<GtnCalculatedTaxData> calculatedTaxList) {
		this.calculatedTaxList = calculatedTaxList;
	}

	public void setExemptW4FwtExpiry(String exemptW4FwtExpiry) {
		this.exemptW4FwtExpiry = exemptW4FwtExpiry;
	}

	public FederalFilingStatus getFilingStatus() {
		return filingStatus;
	}

	public void setFilingStatus(FederalFilingStatus filingStatus) {
		this.filingStatus = filingStatus;
	}

	public int getNumberExemptions() {
		return numberExemptions;
	}

	public void setNumberExemptions(int numberExemptions) {
		this.numberExemptions = numberExemptions;
	}

	public int getIsRoundFwt() {
		return isRoundFwt;
	}

	public void setIsRoundFwt(int isRoundFwt) {
		this.isRoundFwt = isRoundFwt;
	}

	public BigDecimal getAdditionalWh() {
		return additionalWh;
	}

	public void setAdditionalWh(BigDecimal additionalWh) {
		this.additionalWh = additionalWh;
	}

	public int getEorId() {
		return eorId;
	}

	public void setEorId(int eorId) {
		this.eorId = eorId;
	}

	public Integer getEorEmployeeId() {
		return eorEmployeeId;
	}

	public void setEorEmployeeId(Integer eorEmployeeId) {
		this.eorEmployeeId = eorEmployeeId;
	}

	public int getEmployeeTypeId() {
		return employeeTypeId;
	}

	public void setEmployeeTypeId(int employeeTypeId) {
		this.employeeTypeId = employeeTypeId;
	}

	public String getSsn() {
		return ssn;
	}

	public void setSsn(String ssn) {
		this.ssn = ssn;
	}

	public String getEmployeeType() {
		return employeeType;
	}

	public void setEmployeeType(String employeeType) {
		this.employeeType = employeeType;
	}

	public Integer getEorLoanOutCorpId() {
		return eorLoanOutCorpId;
	}

	public void setEorLoanOutCorpId(Integer eorLoanOutCorpId) {
		this.eorLoanOutCorpId = eorLoanOutCorpId;
	}

	public String getFedId() {
		return fedId;
	}

	public void setFedId(String fedId) {
		this.fedId = fedId;
	}

	public String getCitizenStatus() {
		return citizenStatus;
	}

	public void setCitizenStatus(String citizenStatus) {
		this.citizenStatus = citizenStatus;
	}

	public String getPayFrequncey() {
		return payFrequncey;
	}

	public void setPayFrequncey(String payFrequncey) {
		this.payFrequncey = payFrequncey;
	}

	public int getIsPayToAgent() {
		return isPayToAgent;
	}

	public void setIsPayToAgent(int isPayToAgent) {
		this.isPayToAgent = isPayToAgent;
	}

	public Integer getAgentId() {
		return agentId;
	}

	public void setAgentId(Integer agentId) {
		this.agentId = agentId;
	}

	public String getLastName() {
		return lastName;
	}

	public void setLastName(String lastName) {
		this.lastName = lastName;
	}

	public String getFirstName() {
		return firstName;
	}

	public void setFirstName(String firstName) {
		this.firstName = firstName;
	}

	public String getMiddleInitial() {
		return middleInitial;
	}

	public void setMiddleInitial(String middleInitial) {
		this.middleInitial = middleInitial;
	}

	public Integer getEorEmployeeAddressResidentId() {
		return eorEmployeeAddressResidentId;
	}

	public void setEorEmployeeAddressResidentId(Integer eorEmployeeAddressResidentId) {
		this.eorEmployeeAddressResidentId = eorEmployeeAddressResidentId;
	}

	public Long getEorEmployeeAddressMailingId() {
		return eorEmployeeAddressMailingId;
	}

	public void setEorEmployeeAddressMailingId(Long eorEmployeeAddressMailingId) {
		this.eorEmployeeAddressMailingId = eorEmployeeAddressMailingId;
	}

	public int getIsExemptFwt() {
		return isExemptFwt;
	}

	public void setIsExemptFwt(int isExemptFwt) {
		this.isExemptFwt = isExemptFwt;
	}

	public int getIsExemptFica() {
		return isExemptFica;
	}

	public void setIsExemptFica(int isExemptFica) {
		this.isExemptFica = isExemptFica;
	}

	public int getIsExemptFicaEmployer() {
		return isExemptFicaEmployer;
	}

	public void setIsExemptFicaEmployer(int isExemptFicaEmployer) {
		this.isExemptFicaEmployer = isExemptFicaEmployer;
	}

	public int getIsExemptMedi() {
		return isExemptMedi;
	}

	public void setIsExemptMedi(int isExemptMedi) {
		this.isExemptMedi = isExemptMedi;
	}

	public int getIsExemptFuta() {
		return isExemptFuta;
	}

	public void setIsExemptFuta(int isExemptFuta) {
		this.isExemptFuta = isExemptFuta;
	}

	public int getIsExemptSwt() {
		return isExemptSwt;
	}

	public void setIsExemptSwt(int isExemptSwt) {
		this.isExemptSwt = isExemptSwt;
	}

	public int getIsExemptLwt() {
		return isExemptLwt;
	}

	public void setIsExemptLwt(int isExemptLwt) {
		this.isExemptLwt = isExemptLwt;
	}

	public int getIsExemptSdi() {
		return isExemptSdi;
	}

	public void setIsExemptSdi(int isExemptSdi) {
		this.isExemptSdi = isExemptSdi;
	}

	public int getIsExemptSuta() {
		return isExemptSuta;
	}

	public void setIsExemptSuta(int isExemptSuta) {
		this.isExemptSuta = isExemptSuta;
	}

	public int getIsExemptLocal() {
		return isExemptLocal;
	}

	public void setIsExemptLocal(int isExemptLocal) {
		this.isExemptLocal = isExemptLocal;
	}

	public int getIsSymmetryNra() {
		return isSymmetryNra;
	}

	public void setIsSymmetryNra(int isSymmetryNra) {
		this.isSymmetryNra = isSymmetryNra;
	}

	public String getPayType() {
		return payType;
	}

	public void setPayType(String payType) {
		this.payType = payType;
	}

	public String getResLocationCode() {
		return resLocationCode;
	}

	public void setResLocationCode(String resLocationCode) {
		this.resLocationCode = resLocationCode;
	}

	public String getResMunicipalityCode() {
		return resMunicipalityCode;
	}

	public void setResMunicipalityCode(String resMunicipalityCode) {
		this.resMunicipalityCode = resMunicipalityCode;
	}

	public String getResSchoolDistrictCode() {
		return resSchoolDistrictCode;
	}

	public void setResSchoolDistrictCode(String resSchoolDistrictCode) {
		this.resSchoolDistrictCode = resSchoolDistrictCode;
	}

	public String getResTransitDistrictCode() {
		return resTransitDistrictCode;
	}

	public void setResTransitDistrictCode(String resTransitDistrictCode) {
		this.resTransitDistrictCode = resTransitDistrictCode;
	}

	public String getResStateCode() {
		return resStateCode;
	}

	public void setResStateCode(String resStateCode) {
		this.resStateCode = resStateCode;
	}

	public String getResAddress1() {
		return resAddress1;
	}

	public void setResAddress1(String resAddress1) {
		this.resAddress1 = resAddress1;
	}

	public String getResCity() {
		return resCity;
	}

	public void setResCity(String resCity) {
		this.resCity = resCity;
	}

	public String getResState() {
		return resState;
	}

	public void setResState(String resState) {
		this.resState = resState;
	}

	public String getResZip() {
		return resZip;
	}

	public void setResZip(String resZip) {
		this.resZip = resZip;
	}

	public String getResCountry() {
		return resCountry;
	}

	public void setResCountry(String resCountry) {
		this.resCountry = resCountry;
	}

	public String getSutaStateCode() {
		return sutaStateCode;
	}

	public void setSutaStateCode(String sutaStateCode) {
		this.sutaStateCode = sutaStateCode;
	}

	public String getSutaStateAbbrev() {
		return sutaStateAbbrev;
	}

	public void setSutaStateAbbrev(String sutaStateAbbrev) {
		this.sutaStateAbbrev = sutaStateAbbrev;
	}

	public String getSupplementalRateStateCode() {
		return supplementalRateStateCode;
	}

	public void setSupplementalRateStateCode(String supplementalRateStateCode) {
		this.supplementalRateStateCode = supplementalRateStateCode;
	}

	public int getIsNoBillFutaCr() {
		return isNoBillFutaCr;
	}

	public void setIsNoBillFutaCr(int isNoBillFutaCr) {
		this.isNoBillFutaCr = isNoBillFutaCr;
	}

	public int getIsForceSuiOnRes() {
		return isForceSuiOnRes;
	}

	public void setIsForceSuiOnRes(int isForceSuiOnRes) {
		this.isForceSuiOnRes = isForceSuiOnRes;
	}

	public int getIsSuiResState() {
		return isSuiResState;
	}

	public void setIsSuiResState(int isSuiResState) {
		this.isSuiResState = isSuiResState;
	}

	public int getIsSpecifySuiState() {
		return isSpecifySuiState;
	}

	public void setIsSpecifySuiState(int isSpecifySuiState) {
		this.isSpecifySuiState = isSpecifySuiState;
	}

	public BigDecimal getCurrentPeriodSUIWages() {
		return currentPeriodSUIWages;
	}

	public void setCurrentPeriodSUIWages(BigDecimal currentPeriodSUIWages) {
		this.currentPeriodSUIWages = currentPeriodSUIWages;
	}

	public Long getPaySheetId() {
		return paySheetId;
	}

	public void setPaySheetId(Long paySheetId) {
		this.paySheetId = paySheetId;
	}

	public int getPayYearMonth() {
		return payYearMonth;
	}

	public void setPayYearMonth(int payYearMonth) {
		this.payYearMonth = payYearMonth;
	}

	public int getIsAdjustOrigGeocode() {
		return isAdjustOrigGeocode;
	}

	public void setIsAdjustOrigGeocode(int isAdjustOrigGeocode) {
		this.isAdjustOrigGeocode = isAdjustOrigGeocode;
	}

	public int getIsAdjustOrigFedStateW4() {
		return isAdjustOrigFedStateW4;
	}

	public void setIsAdjustOrigFedStateW4(int isAdjustOrigFedStateW4) {
		this.isAdjustOrigFedStateW4 = isAdjustOrigFedStateW4;
	}

	public String getWorkCity() {
		return workCity;
	}

	public void setWorkCity(String workCity) {
		this.workCity = workCity;
	}

	public String getLocationCode() {
		return locationCode;
	}

	public void setLocationCode(String locationCode) {
		this.locationCode = locationCode;
	}

	public BigDecimal getYtdTaxableSupplemental() {
		return ytdTaxableSupplemental;
	}

	public void setYtdTaxableSupplemental(BigDecimal ytdTaxableSupplemental) {
		this.ytdTaxableSupplemental = ytdTaxableSupplemental;
	}

	public boolean isSupplemental() {
		return supplemental;
	}

	public void setSupplemental(boolean supplemental) {
		this.supplemental = supplemental;
	}

	public BigDecimal getSupplementalRate() {
		return supplementalRate;
	}

	public void setSupplementalRate(BigDecimal supplementalRate) {
		this.supplementalRate = supplementalRate;
	}

	public Long getTimecardHeaderId() {
		return timecardHeaderId;
	}

	public void setTimecardHeaderId(Long timecardHeaderId) {
		this.timecardHeaderId = timecardHeaderId;
	}

	public int getPayPeriod() {
		return payPeriod;
	}

	public void setPayPeriod(int payPeriod) {
		this.payPeriod = payPeriod;
	}

	public int getPayMonth() {
		return payMonth;
	}

	public void setPayMonth(int payMonth) {
		this.payMonth = payMonth;
	}

	public int getPayQuarter() {
		return payQuarter;
	}

	public void setPayQuarter(int payQuarter) {
		this.payQuarter = payQuarter;
	}

	public int getWorkPeriod() {
		return workPeriod;
	}

	public void setWorkPeriod(int workPeriod) {
		this.workPeriod = workPeriod;
	}

	public int getWorkMonth() {
		return workMonth;
	}

	public void setWorkMonth(int workMonth) {
		this.workMonth = workMonth;
	}

	public int getWorkQuarter() {
		return workQuarter;
	}

	public void setWorkQuarter(int workQuarter) {
		this.workQuarter = workQuarter;
	}

	public String getStartOfWeek() {
		return startOfWeek;
	}

	public void setStartOfWeek(String startOfWeek) {
		this.startOfWeek = startOfWeek;
	}

	public String getWorkStartDate() {
		return workStartDate;
	}

	public void setWorkStartDate(String workStartDate) {
		this.workStartDate = workStartDate;
	}

	public String getWorkEndDate() {
		return workEndDate;
	}

	public void setWorkEndDate(String workEndDate) {
		this.workEndDate = workEndDate;
	}

	public String getTaxType() {
		return taxType;
	}

	public void setTaxType(String taxType) {
		this.taxType = taxType;
	}

	public String getTaxGeoCode() {
		return taxGeoCode;
	}

	public void setTaxGeoCode(String taxGeoCode) {
		this.taxGeoCode = taxGeoCode;
	}

	public String getWcCode() {
		return wcCode;
	}

	public void setWcCode(String wcCode) {
		this.wcCode = wcCode;
	}

	public Integer getUpdateUser() {
		return updateUser;
	}

	public void setUpdateUser(Integer updateUser) {
		this.updateUser = updateUser;
	}

	public Integer getLocationId() {
		return locationId;
	}

	public void setLocationId(Integer locationId) {
		this.locationId = locationId;
	}

	public String getCountry() {
		return country;
	}

	public void setCountry(String country) {
		this.country = country;
	}

	public int getIsCombineTaxesForEmployee() {
		return isCombineTaxesForEmployee;
	}

	public void setIsCombineTaxesForEmployee(int isCombineTaxesForEmployee) {
		this.isCombineTaxesForEmployee = isCombineTaxesForEmployee;
	}

	public String getTaxDescription() {
		return taxDescription;
	}

	public void setTaxDescription(String taxDescription) {
		this.taxDescription = taxDescription;
	}

	public String getCalculatedBy() {
		return calculatedBy;
	}

	public void setCalculatedBy(String calculatedBy) {
		this.calculatedBy = calculatedBy;
	}

	public int getNumberOfInvoicesInInvoiceGroup() {
		return numberOfInvoicesInInvoiceGroup;
	}

	public void setNumberOfInvoicesInInvoiceGroup(int numberOfInvoicesInInvoiceGroup) {
		this.numberOfInvoicesInInvoiceGroup = numberOfInvoicesInInvoiceGroup;
	}

	public BigDecimal getFedWages() {
		return fedWages;
	}

	public void setFedWages(BigDecimal fedWages) {
		this.fedWages = fedWages;
	}

	public BigDecimal getCanadaFedWages() {
		return canadaFedWages;
	}

	public void setCanadaFedWages(BigDecimal canadaFedWages) {
		this.canadaFedWages = canadaFedWages;
	}

	public BigDecimal getFedHours() {
		return fedHours;
	}

	public void setFedHours(BigDecimal fedHours) {
		this.fedHours = fedHours;
	}

	public BigDecimal getFedSupplementalWages() {
		return fedSupplementalWages;
	}

	public void setFedSupplementalWages(BigDecimal fedSupplementalWages) {
		this.fedSupplementalWages = fedSupplementalWages;
	}

	public WageType getFedWageType() {
		return fedWageType;
	}

	public void setFedWageType(WageType fedWageType) {
		this.fedWageType = fedWageType;
	}

	public BigDecimal getTaxGrossWages() {
		return taxGrossWages;
	}

	public void setTaxGrossWages(BigDecimal taxGrossWages) {
		this.taxGrossWages = taxGrossWages;
	}

	public BigDecimal getYtdFitTaxes() {
		return ytdFitTaxes;
	}

	public void setYtdFitTaxes(BigDecimal ytdFitTaxes) {
		this.ytdFitTaxes = ytdFitTaxes;
	}

	public BigDecimal getYtdFitWages() {
		return ytdFitWages;
	}

	public void setYtdFitWages(BigDecimal ytdFitWages) {
		this.ytdFitWages = ytdFitWages;
	}

	public BigDecimal getYtdFitCalculatedOn() {
		return ytdFitCalculatedOn;
	}

	public void setYtdFitCalculatedOn(BigDecimal ytdFitCalculatedOn) {
		this.ytdFitCalculatedOn = ytdFitCalculatedOn;
	}

	public BigDecimal getYtdFitSupplementalWages() {
		return ytdFitSupplementalWages;
	}

	public void setYtdFitSupplementalWages(BigDecimal ytdFitSupplementalWages) {
		this.ytdFitSupplementalWages = ytdFitSupplementalWages;
	}

	public BigDecimal getYtdFicaTaxes() {
		return ytdFicaTaxes;
	}

	public void setYtdFicaTaxes(BigDecimal ytdFicaTaxes) {
		this.ytdFicaTaxes = ytdFicaTaxes;
	}

	public BigDecimal getYtdFicaWages() {
		return ytdFicaWages;
	}

	public void setYtdFicaWages(BigDecimal ytdFicaWages) {
		this.ytdFicaWages = ytdFicaWages;
	}

	public BigDecimal getYtdFicaCalculatedOn() {
		return ytdFicaCalculatedOn;
	}

	public void setYtdFicaCalculatedOn(BigDecimal ytdFicaCalculatedOn) {
		this.ytdFicaCalculatedOn = ytdFicaCalculatedOn;
	}

	public BigDecimal getYtdErFicaTaxes() {
		return ytdErFicaTaxes;
	}

	public void setYtdErFicaTaxes(BigDecimal ytdErFicaTaxes) {
		this.ytdErFicaTaxes = ytdErFicaTaxes;
	}

	public BigDecimal getYtdErFicaWages() {
		return ytdErFicaWages;
	}

	public void setYtdErFicaWages(BigDecimal ytdErFicaWages) {
		this.ytdErFicaWages = ytdErFicaWages;
	}

	public BigDecimal getYtdErFicaCalculatedOn() {
		return ytdErFicaCalculatedOn;
	}

	public void setYtdErFicaCalculatedOn(BigDecimal ytdErFicaCalculatedOn) {
		this.ytdErFicaCalculatedOn = ytdErFicaCalculatedOn;
	}

	public BigDecimal getYtdMediTaxes() {
		return ytdMediTaxes;
	}

	public void setYtdMediTaxes(BigDecimal ytdMediTaxes) {
		this.ytdMediTaxes = ytdMediTaxes;
	}

	public BigDecimal getYtdMediWages() {
		return ytdMediWages;
	}

	public void setYtdMediWages(BigDecimal ytdMediWages) {
		this.ytdMediWages = ytdMediWages;
	}

	public BigDecimal getYtdMediCalculatedOn() {
		return ytdMediCalculatedOn;
	}

	public void setYtdMediCalculatedOn(BigDecimal ytdMediCalculatedOn) {
		this.ytdMediCalculatedOn = ytdMediCalculatedOn;
	}

	public BigDecimal getYtdMedi2Taxes() {
		return ytdMedi2Taxes;
	}

	public void setYtdMedi2Taxes(BigDecimal ytdMedi2Taxes) {
		this.ytdMedi2Taxes = ytdMedi2Taxes;
	}

	public BigDecimal getYtdMedi2Wages() {
		return ytdMedi2Wages;
	}

	public void setYtdMedi2Wages(BigDecimal ytdMedi2Wages) {
		this.ytdMedi2Wages = ytdMedi2Wages;
	}

	public BigDecimal getYtdMedi2CalculatedOn() {
		return ytdMedi2CalculatedOn;
	}

	public void setYtdMedi2CalculatedOn(BigDecimal ytdMedi2CalculatedOn) {
		this.ytdMedi2CalculatedOn = ytdMedi2CalculatedOn;
	}

	public BigDecimal getYtdErMediTaxes() {
		return ytdErMediTaxes;
	}

	public void setYtdErMediTaxes(BigDecimal ytdErMediTaxes) {
		this.ytdErMediTaxes = ytdErMediTaxes;
	}

	public BigDecimal getYtdErMediWages() {
		return ytdErMediWages;
	}

	public void setYtdErMediWages(BigDecimal ytdErMediWages) {
		this.ytdErMediWages = ytdErMediWages;
	}

	public BigDecimal getYtdErMediCalculatedOn() {
		return ytdErMediCalculatedOn;
	}

	public void setYtdErMediCalculatedOn(BigDecimal ytdErMediCalculatedOn) {
		this.ytdErMediCalculatedOn = ytdErMediCalculatedOn;
	}

	public BigDecimal getYtdErFutaTaxes() {
		return ytdErFutaTaxes;
	}

	public void setYtdErFutaTaxes(BigDecimal ytdErFutaTaxes) {
		this.ytdErFutaTaxes = ytdErFutaTaxes;
	}

	public BigDecimal getYtdErFutaWages() {
		return ytdErFutaWages;
	}

	public void setYtdErFutaWages(BigDecimal ytdErFutaWages) {
		this.ytdErFutaWages = ytdErFutaWages;
	}

	public BigDecimal getYtdErFutaCalculatedOn() {
		return ytdErFutaCalculatedOn;
	}

	public void setYtdErFutaCalculatedOn(BigDecimal ytdErFutaCalculatedOn) {
		this.ytdErFutaCalculatedOn = ytdErFutaCalculatedOn;
	}

	public BigDecimal getYtdErFutaSupTaxes() {
		return ytdErFutaSupTaxes;
	}

	public void setYtdErFutaSupTaxes(BigDecimal ytdErFutaSupTaxes) {
		this.ytdErFutaSupTaxes = ytdErFutaSupTaxes;
	}

	public BigDecimal getYtdErFutaSupWages() {
		return ytdErFutaSupWages;
	}

	public void setYtdErFutaSupWages(BigDecimal ytdErFutaSupWages) {
		this.ytdErFutaSupWages = ytdErFutaSupWages;
	}

	public BigDecimal getYtdErFutaSupCalculatedOn() {
		return ytdErFutaSupCalculatedOn;
	}

	public void setYtdErFutaSupCalculatedOn(BigDecimal ytdErFutaSupCalculatedOn) {
		this.ytdErFutaSupCalculatedOn = ytdErFutaSupCalculatedOn;
	}

	public BigDecimal getQtdFitTaxes() {
		return qtdFitTaxes;
	}

	public void setQtdFitTaxes(BigDecimal qtdFitTaxes) {
		this.qtdFitTaxes = qtdFitTaxes;
	}

	public BigDecimal getQtdFitWages() {
		return qtdFitWages;
	}

	public void setQtdFitWages(BigDecimal qtdFitWages) {
		this.qtdFitWages = qtdFitWages;
	}

	public BigDecimal getQtdFitSupplementalWages() {
		return qtdFitSupplementalWages;
	}

	public void setQtdFitSupplementalWages(BigDecimal qtdFitSupplementalWages) {
		this.qtdFitSupplementalWages = qtdFitSupplementalWages;
	}

	public BigDecimal getQtdFicaTaxes() {
		return qtdFicaTaxes;
	}

	public void setQtdFicaTaxes(BigDecimal qtdFicaTaxes) {
		this.qtdFicaTaxes = qtdFicaTaxes;
	}

	public BigDecimal getQtdFicaWages() {
		return qtdFicaWages;
	}

	public void setQtdFicaWages(BigDecimal qtdFicaWages) {
		this.qtdFicaWages = qtdFicaWages;
	}

	public BigDecimal getQtdFicaCalculatedOn() {
		return qtdFicaCalculatedOn;
	}

	public void setQtdFicaCalculatedOn(BigDecimal qtdFicaCalculatedOn) {
		this.qtdFicaCalculatedOn = qtdFicaCalculatedOn;
	}

	public BigDecimal getQtdErFicaTaxes() {
		return qtdErFicaTaxes;
	}

	public void setQtdErFicaTaxes(BigDecimal qtdErFicaTaxes) {
		this.qtdErFicaTaxes = qtdErFicaTaxes;
	}

	public BigDecimal getQtdErFicaWages() {
		return qtdErFicaWages;
	}

	public void setQtdErFicaWages(BigDecimal qtdErFicaWages) {
		this.qtdErFicaWages = qtdErFicaWages;
	}

	public BigDecimal getQtdErFicaCalculatedOn() {
		return qtdErFicaCalculatedOn;
	}

	public void setQtdErFicaCalculatedOn(BigDecimal qtdErFicaCalculatedOn) {
		this.qtdErFicaCalculatedOn = qtdErFicaCalculatedOn;
	}

	public BigDecimal getQtdMediTaxes() {
		return qtdMediTaxes;
	}

	public void setQtdMediTaxes(BigDecimal qtdMediTaxes) {
		this.qtdMediTaxes = qtdMediTaxes;
	}

	public BigDecimal getQtdMediWages() {
		return qtdMediWages;
	}

	public void setQtdMediWages(BigDecimal qtdMediWages) {
		this.qtdMediWages = qtdMediWages;
	}

	public BigDecimal getQtdMediCalculatedOn() {
		return qtdMediCalculatedOn;
	}

	public void setQtdMediCalculatedOn(BigDecimal qtdMediCalculatedOn) {
		this.qtdMediCalculatedOn = qtdMediCalculatedOn;
	}

	public BigDecimal getQtdErMediTaxes() {
		return qtdErMediTaxes;
	}

	public void setQtdErMediTaxes(BigDecimal qtdErMediTaxes) {
		this.qtdErMediTaxes = qtdErMediTaxes;
	}

	public BigDecimal getQtdErMediWages() {
		return qtdErMediWages;
	}

	public void setQtdErMediWages(BigDecimal qtdErMediWages) {
		this.qtdErMediWages = qtdErMediWages;
	}

	public BigDecimal getQtdErMediCalculatedOn() {
		return qtdErMediCalculatedOn;
	}

	public void setQtdErMediCalculatedOn(BigDecimal qtdErMediCalculatedOn) {
		this.qtdErMediCalculatedOn = qtdErMediCalculatedOn;
	}

	public BigDecimal getQtdErFutaTaxes() {
		return qtdErFutaTaxes;
	}

	public void setQtdErFutaTaxes(BigDecimal qtdErFutaTaxes) {
		this.qtdErFutaTaxes = qtdErFutaTaxes;
	}

	public BigDecimal getQtdErFutaWages() {
		return qtdErFutaWages;
	}

	public void setQtdErFutaWages(BigDecimal qtdErFutaWages) {
		this.qtdErFutaWages = qtdErFutaWages;
	}

	public BigDecimal getQtdErFutaCalculatedOn() {
		return qtdErFutaCalculatedOn;
	}

	public void setQtdErFutaCalculatedOn(BigDecimal qtdErFutaCalculatedOn) {
		this.qtdErFutaCalculatedOn = qtdErFutaCalculatedOn;
	}

	public BigDecimal getMtdFitTaxes() {
		return mtdFitTaxes;
	}

	public void setMtdFitTaxes(BigDecimal mtdFitTaxes) {
		this.mtdFitTaxes = mtdFitTaxes;
	}

	public BigDecimal getMtdFitWages() {
		return mtdFitWages;
	}

	public void setMtdFitWages(BigDecimal mtdFitWages) {
		this.mtdFitWages = mtdFitWages;
	}

	public BigDecimal getMtdFitSupplementalWages() {
		return mtdFitSupplementalWages;
	}

	public void setMtdFitSupplementalWages(BigDecimal mtdFitSupplementalWages) {
		this.mtdFitSupplementalWages = mtdFitSupplementalWages;
	}

	public BigDecimal getMtdFicaTaxes() {
		return mtdFicaTaxes;
	}

	public void setMtdFicaTaxes(BigDecimal mtdFicaTaxes) {
		this.mtdFicaTaxes = mtdFicaTaxes;
	}

	public BigDecimal getMtdFicaWages() {
		return mtdFicaWages;
	}

	public void setMtdFicaWages(BigDecimal mtdFicaWages) {
		this.mtdFicaWages = mtdFicaWages;
	}

	public BigDecimal getMtdFicaCalculatedOn() {
		return mtdFicaCalculatedOn;
	}

	public void setMtdFicaCalculatedOn(BigDecimal mtdFicaCalculatedOn) {
		this.mtdFicaCalculatedOn = mtdFicaCalculatedOn;
	}

	public BigDecimal getMtdErFicaTaxes() {
		return mtdErFicaTaxes;
	}

	public void setMtdErFicaTaxes(BigDecimal mtdErFicaTaxes) {
		this.mtdErFicaTaxes = mtdErFicaTaxes;
	}

	public BigDecimal getMtdErFicaWages() {
		return mtdErFicaWages;
	}

	public void setMtdErFicaWages(BigDecimal mtdErFicaWages) {
		this.mtdErFicaWages = mtdErFicaWages;
	}

	public BigDecimal getMtdErFicaCalculatedOn() {
		return mtdErFicaCalculatedOn;
	}

	public void setMtdErFicaCalculatedOn(BigDecimal mtdErFicaCalculatedOn) {
		this.mtdErFicaCalculatedOn = mtdErFicaCalculatedOn;
	}

	public BigDecimal getMtdMediTaxes() {
		return mtdMediTaxes;
	}

	public void setMtdMediTaxes(BigDecimal mtdMediTaxes) {
		this.mtdMediTaxes = mtdMediTaxes;
	}

	public BigDecimal getMtdMediWages() {
		return mtdMediWages;
	}

	public void setMtdMediWages(BigDecimal mtdMediWages) {
		this.mtdMediWages = mtdMediWages;
	}

	public BigDecimal getMtdMediCalculatedOn() {
		return mtdMediCalculatedOn;
	}

	public void setMtdMediCalculatedOn(BigDecimal mtdMediCalculatedOn) {
		this.mtdMediCalculatedOn = mtdMediCalculatedOn;
	}

	public BigDecimal getMtdErMediTaxes() {
		return mtdErMediTaxes;
	}

	public void setMtdErMediTaxes(BigDecimal mtdErMediTaxes) {
		this.mtdErMediTaxes = mtdErMediTaxes;
	}

	public BigDecimal getMtdErMediWages() {
		return mtdErMediWages;
	}

	public void setMtdErMediWages(BigDecimal mtdErMediWages) {
		this.mtdErMediWages = mtdErMediWages;
	}

	public BigDecimal getMtdErMediCalculatedOn() {
		return mtdErMediCalculatedOn;
	}

	public void setMtdErMediCalculatedOn(BigDecimal mtdErMediCalculatedOn) {
		this.mtdErMediCalculatedOn = mtdErMediCalculatedOn;
	}

	public BigDecimal getMtdErFutaTaxes() {
		return mtdErFutaTaxes;
	}

	public void setMtdErFutaTaxes(BigDecimal mtdErFutaTaxes) {
		this.mtdErFutaTaxes = mtdErFutaTaxes;
	}

	public BigDecimal getMtdErFutaWages() {
		return mtdErFutaWages;
	}

	public void setMtdErFutaWages(BigDecimal mtdErFutaWages) {
		this.mtdErFutaWages = mtdErFutaWages;
	}

	public BigDecimal getMtdErFutaCalculatedOn() {
		return mtdErFutaCalculatedOn;
	}

	public void setMtdErFutaCalculatedOn(BigDecimal mtdErFutaCalculatedOn) {
		this.mtdErFutaCalculatedOn = mtdErFutaCalculatedOn;
	}

	public BigDecimal getCpFitTaxes() {
		return cpFitTaxes;
	}

	public void setCpFitTaxes(BigDecimal cpFitTaxes) {
		this.cpFitTaxes = cpFitTaxes;
	}

	public BigDecimal getCpFitWages() {
		return cpFitWages;
	}

	public void setCpFitWages(BigDecimal cpFitWages) {
		this.cpFitWages = cpFitWages;
	}

	public BigDecimal getCpFitSupplementalWages() {
		return cpFitSupplementalWages;
	}

	public void setCpFitSupplementalWages(BigDecimal cpFitSupplementalWages) {
		this.cpFitSupplementalWages = cpFitSupplementalWages;
	}

	public BigDecimal getCpFicaTaxes() {
		return cpFicaTaxes;
	}

	public void setCpFicaTaxes(BigDecimal cpFicaTaxes) {
		this.cpFicaTaxes = cpFicaTaxes;
	}

	public BigDecimal getCpFicaWages() {
		return cpFicaWages;
	}

	public void setCpFicaWages(BigDecimal cpFicaWages) {
		this.cpFicaWages = cpFicaWages;
	}

	public BigDecimal getCpFicaCalculatedOn() {
		return cpFicaCalculatedOn;
	}

	public void setCpFicaCalculatedOn(BigDecimal cpFicaCalculatedOn) {
		this.cpFicaCalculatedOn = cpFicaCalculatedOn;
	}

	public BigDecimal getCpErFicaTaxes() {
		return cpErFicaTaxes;
	}

	public void setCpErFicaTaxes(BigDecimal cpErFicaTaxes) {
		this.cpErFicaTaxes = cpErFicaTaxes;
	}

	public BigDecimal getCpErFicaWages() {
		return cpErFicaWages;
	}

	public void setCpErFicaWages(BigDecimal cpErFicaWages) {
		this.cpErFicaWages = cpErFicaWages;
	}

	public BigDecimal getCpErFicaCalculatedOn() {
		return cpErFicaCalculatedOn;
	}

	public void setCpErFicaCalculatedOn(BigDecimal cpErFicaCalculatedOn) {
		this.cpErFicaCalculatedOn = cpErFicaCalculatedOn;
	}

	public BigDecimal getCpMediTaxes() {
		return cpMediTaxes;
	}

	public void setCpMediTaxes(BigDecimal cpMediTaxes) {
		this.cpMediTaxes = cpMediTaxes;
	}

	public BigDecimal getCpMediWages() {
		return cpMediWages;
	}

	public void setCpMediWages(BigDecimal cpMediWages) {
		this.cpMediWages = cpMediWages;
	}

	public BigDecimal getCpMediCalculatedOn() {
		return cpMediCalculatedOn;
	}

	public void setCpMediCalculatedOn(BigDecimal cpMediCalculatedOn) {
		this.cpMediCalculatedOn = cpMediCalculatedOn;
	}

	public BigDecimal getCpErMediTaxes() {
		return cpErMediTaxes;
	}

	public void setCpErMediTaxes(BigDecimal cpErMediTaxes) {
		this.cpErMediTaxes = cpErMediTaxes;
	}

	public BigDecimal getCpErMediWages() {
		return cpErMediWages;
	}

	public void setCpErMediWages(BigDecimal cpErMediWages) {
		this.cpErMediWages = cpErMediWages;
	}

	public BigDecimal getCpErMediCalculatedOn() {
		return cpErMediCalculatedOn;
	}

	public void setCpErMediCalculatedOn(BigDecimal cpErMediCalculatedOn) {
		this.cpErMediCalculatedOn = cpErMediCalculatedOn;
	}

	public BigDecimal getCpErFutaTaxes() {
		return cpErFutaTaxes;
	}

	public void setCpErFutaTaxes(BigDecimal cpErFutaTaxes) {
		this.cpErFutaTaxes = cpErFutaTaxes;
	}

	public BigDecimal getCpErFutaWages() {
		return cpErFutaWages;
	}

	public void setCpErFutaWages(BigDecimal cpErFutaWages) {
		this.cpErFutaWages = cpErFutaWages;
	}

	public BigDecimal getCpErFutaCalculatedOn() {
		return cpErFutaCalculatedOn;
	}

	public void setCpErFutaCalculatedOn(BigDecimal cpErFutaCalculatedOn) {
		this.cpErFutaCalculatedOn = cpErFutaCalculatedOn;
	}

	public BigDecimal getAdditionalFuta() {
		return additionalFuta;
	}

	public void setAdditionalFuta(BigDecimal additionalFuta) {
		this.additionalFuta = additionalFuta;
	}

	public BigDecimal getAdditionalSutaWages() {
		return additionalSutaWages;
	}

	public void setAdditionalSutaWages(BigDecimal additionalSutaWages) {
		this.additionalSutaWages = additionalSutaWages;
	}

	public BigDecimal getWages() {
		return wages;
	}

	public void setWages(BigDecimal wages) {
		this.wages = wages;
	}

	public BigDecimal getHours() {
		return hours;
	}

	public void setHours(BigDecimal hours) {
		this.hours = hours;
	}

	public Map<String, GtnGrossYtdData> getYtdStateTaxGross() {
		return ytdStateTaxGross;
	}

	public void setYtdStateTaxGross(Map<String, GtnGrossYtdData> ytdStateTaxGross) {
		this.ytdStateTaxGross = ytdStateTaxGross;
	}

	public Map<String, GtnGrossYtdData> getQtdStateTaxGross() {
		return qtdStateTaxGross;
	}

	public void setQtdStateTaxGross(Map<String, GtnGrossYtdData> qtdStateTaxGross) {
		this.qtdStateTaxGross = qtdStateTaxGross;
	}

	public Map<String, GtnGrossYtdData> getMtdStateTaxGross() {
		return mtdStateTaxGross;
	}

	public void setMtdStateTaxGross(Map<String, GtnGrossYtdData> mtdStateTaxGross) {
		this.mtdStateTaxGross = mtdStateTaxGross;
	}

	public Map<String, GtnGrossYtdData> getCurrentPayGrossList() {
		return currentPayGrossList;
	}

	public void setCurrentPayGrossList(Map<String, GtnGrossYtdData> currentPayGrossList) {
		this.currentPayGrossList = currentPayGrossList;
	}

	public TreeMap<String, DeductionDto> getPreTaxDeductions() {
		return preTaxDeductions;
	}

	public void setPreTaxDeductions(TreeMap<String, DeductionDto> preTaxDeductions) {
		this.preTaxDeductions = preTaxDeductions;
	}

	public TreeMap<String, DeductionDto> getPostTaxDeductions() {
		return postTaxDeductions;
	}

	public void setPostTaxDeductions(TreeMap<String, DeductionDto> postTaxDeductions) {
		this.postTaxDeductions = postTaxDeductions;
	}

	public List<GtnGrossDataDetail> getLocationGrossDetails() {
		return locationGrossDetails;
	}

	public void setLocationGrossDetails(
			List<GtnGrossDataDetail> locationGrossDetails) {
		this.locationGrossDetails = locationGrossDetails;
	}

	public List<GtnStateGrossDataDetails> getStateGrossDetails() {
		return stateGrossDetails;
	}

	public void setStateGrossDetails(
			List<GtnStateGrossDataDetails> stateGrossDetails) {
		this.stateGrossDetails = stateGrossDetails;
	}

	public List<GtnStateGrossDataDetails> getStateSuppGrossDetails() {
		return stateSuppGrossDetails;
	}

	public void setStateSuppGrossDetails(
			List<GtnStateGrossDataDetails> stateSuppGrossDetails) {
		this.stateSuppGrossDetails = stateSuppGrossDetails;
	}

	public Map<String, List<GtnStateW4Dto>> getStateW4InfoList() {
		return stateW4InfoList;
	}

	public void setStateW4InfoList(Map<String, List<GtnStateW4Dto>> stateW4InfoList) {
		this.stateW4InfoList = stateW4InfoList;
	}

	public TreeMap<String, String> getStateTranslations() {
		return stateTranslations;
	}

	public void setStateTranslations(TreeMap<String, String> stateTranslations) {
		this.stateTranslations = stateTranslations;
	}

	public Map<String, BigDecimal> getSutaRates() {
		return sutaRates;
	}

	public void setSutaRates(Map<String, BigDecimal> sutaRates) {
		this.sutaRates = sutaRates;
	}

	public Map<String, Boolean> getExemptW4Swt() {
		return exemptW4Swt;
	}

	public void setExemptW4Swt(Map<String, Boolean> exemptW4Swt) {
		this.exemptW4Swt = exemptW4Swt;
	}

	public Map<String, Boolean> getExemptW4Local() {
		return exemptW4Local;
	}

	public void setExemptW4Local(Map<String, Boolean> exemptW4Local) {
		this.exemptW4Local = exemptW4Local;
	}

	public Map<String, Boolean> getExemptW4LocalEr() {
		return exemptW4LocalEr;
	}

	public void setExemptW4LocalEr(Map<String, Boolean> exemptW4LocalEr) {
		this.exemptW4LocalEr = exemptW4LocalEr;
	}

	public Map<String, BigDecimal> getAdditionalSwtWh() {
		return additionalSwtWh;
	}

	public void setAdditionalSwtWh(Map<String, BigDecimal> additionalSwtWh) {
		this.additionalSwtWh = additionalSwtWh;
	}

	public Map<String, Boolean> getStateNonResCertificate() {
		return stateNonResCertificate;
	}

	public void setStateNonResCertificate(Map<String, Boolean> stateNonResCertificate) {
		this.stateNonResCertificate = stateNonResCertificate;
	}

	public List<GtnNonSymmetryTaxDataDto> getNonSymmetryTaxes() {
		return nonSymmetryTaxes;
	}

	public void setNonSymmetryTaxes(List<GtnNonSymmetryTaxDataDto> nonSymmetryTaxes) {
		this.nonSymmetryTaxes = nonSymmetryTaxes;
	}

	public int getIsNoWorkInResidentLocality() {
		return isNoWorkInResidentLocality;
	}

	public void setIsNoWorkInResidentLocality(int isNoWorkInResidentLocality) {
		this.isNoWorkInResidentLocality = isNoWorkInResidentLocality;
	}

	public int getIsNoWorkInResidentState() {
		return isNoWorkInResidentState;
	}

	public void setIsNoWorkInResidentState(int isNoWorkInResidentState) {
		this.isNoWorkInResidentState = isNoWorkInResidentState;
	}

	public BigDecimal getFutaSubjectWages() {
		return futaSubjectWages;
	}

	public void setFutaSubjectWages(BigDecimal futaSubjectWages) {
		this.futaSubjectWages = futaSubjectWages;
	}

	public int getIsBilling() {
		return isBilling;
	}

	public void setIsBilling(int isBilling) {
		this.isBilling = isBilling;
	}

	public List<GtnFcrData> getFcrList() {
		return fcrList;
	}

	public void setFcrList(List<GtnFcrData> fcrList) {
		this.fcrList = fcrList;
	}

	public Map<String, String> getApplicableTaxList() {
		return applicableTaxList;
	}

	public void setApplicableTaxList(Map<String, String> applicableTaxList) {
		this.applicableTaxList = applicableTaxList;
	}

	public List<GtnDeductionDto> getDeductionList() {
		return deductionList;
	}

	public void setDeductionList(List<GtnDeductionDto> deductionList) {
		this.deductionList = deductionList;
	}

	public List<CanadaTaxsDto> getCanadaDeductionslist() {
		return canadaDeductionslist;
	}

	public void setCanadaDeductionslist(List<CanadaTaxsDto> canadaDeductionslist) {
		this.canadaDeductionslist = canadaDeductionslist;
	}
	public List<String> getStateUnregisteredCorps() {
		return stateUnregisteredCorps;
	}

	public void setStateUnregisteredCorps(List<String> stateUnregisteredCorps) {
		this.stateUnregisteredCorps = stateUnregisteredCorps;
	}

	public int getHasHeadTaxes() {
		return hasHeadTaxes;
	}

	public void setHasHeadTaxes(int hasHeadTaxes) {
		this.hasHeadTaxes = hasHeadTaxes;
	}

	public int getHasPopTaxes() {
		return hasPopTaxes;
	}

	public void setHasPopTaxes(int hasPopTaxes) {
		this.hasPopTaxes = hasPopTaxes;
	}

	public int getHasFutaTaxes() {
		return hasFutaTaxes;
	}

	public void setHasFutaTaxes(int hasFutaTaxes) {
		this.hasFutaTaxes = hasFutaTaxes;
	}

	public int getHasStateWithFutaCreditReduction() {
		return hasStateWithFutaCreditReduction;
	}

	public void setHasStateWithFutaCreditReduction(int hasStateWithFutaCreditReduction) {
		this.hasStateWithFutaCreditReduction = hasStateWithFutaCreditReduction;
	}

	public Map<String, MtdLocalTaxLimitData> getMtdLocalTaxes() {
		return mtdLocalTaxes;
	}

	public void setMtdLocalTaxes(Map<String, MtdLocalTaxLimitData> mtdLocalTaxes) {
		this.mtdLocalTaxes = mtdLocalTaxes;
	}

	public BigDecimal getOverWageBase() {
		return overWageBase;
	}

	public void setOverWageBase(BigDecimal overWageBase) {
		this.overWageBase = overWageBase;
	}

	public int getIsSupplementalPay() {
		return isSupplementalPay;
	}

	public void setIsSupplementalPay(int isSupplementalPay) {
		this.isSupplementalPay = isSupplementalPay;
	}

	public int getNumberOfNonWhStates() {
		return numberOfNonWhStates;
	}

	public void setNumberOfNonWhStates(int numberOfNonWhStates) {
		this.numberOfNonWhStates = numberOfNonWhStates;
	}

	public BigDecimal getTotalPaWages() {
		return totalPaWages;
	}

	public void setTotalPaWages(BigDecimal totalPaWages) {
		this.totalPaWages = totalPaWages;
	}

	public BigDecimal getTotalNjWages() {
		return totalNjWages;
	}

	public void setTotalNjWages(BigDecimal totalNjWages) {
		this.totalNjWages = totalNjWages;
	}

	public BigDecimal getTotalNonTaxableStateWages() {
		return totalNonTaxableStateWages;
	}

	public void setTotalNonTaxableStateWages(BigDecimal totalNonTaxableStateWages) {
		this.totalNonTaxableStateWages = totalNonTaxableStateWages;
	}

	public Integer getTaxTypeId() {
		return taxTypeId;
	}

	public void setTaxTypeId(Integer taxTypeId) {
		this.taxTypeId = taxTypeId;
	}

	public Integer getPrevEorEmployeeId() {
		return prevEorEmployeeId;
	}

	public void setPrevEorEmployeeId(Integer prevEorEmployeeId) {
		this.prevEorEmployeeId = prevEorEmployeeId;
	}

	public BigDecimal getPrevNYPFLAmount() {
		return prevNYPFLAmount;
	}

	public void setPrevNYPFLAmount(BigDecimal prevNYPFLAmount) {
		this.prevNYPFLAmount = prevNYPFLAmount;
	}

	public List<GtnCalculatedTaxData> getCalculatedFlatTaxList() {
		return calculatedFlatTaxList;
	}

	public void setCalculatedFlatTaxList(List<GtnCalculatedTaxData> calculatedFlatTaxList) {
		this.calculatedFlatTaxList = calculatedFlatTaxList;
	}

	public int getIsFLIwages() {
		return isFLIwages;
	}

	public void setIsFLIwages(int isFLIwages) {
		this.isFLIwages = isFLIwages;
	}

	public int getIsFLIProcess() {
		return isFLIProcess;
	}

	public void setIsFLIProcess(int isFLIProcess) {
		this.isFLIProcess = isFLIProcess;
	}

	public List<GtnCalculatedTaxData> getCalculatedTaxes() {
		return calculatedTaxes;
	}

	public void setCalculatedTaxes(List<GtnCalculatedTaxData> calculatedTaxes) {
		this.calculatedTaxes = calculatedTaxes;
	}

	public int getIsCurrentW4Federal() {
		return isCurrentW4Federal;
	}

	public void setIsCurrentW4Federal(int isCurrentW4Federal) {
		this.isCurrentW4Federal = isCurrentW4Federal;
	}

	public BigDecimal getTotalTaxableStateWages() {
		return totalTaxableStateWages;
	}

	public void setTotalTaxableStateWages(BigDecimal totalTaxableStateWages) {
		this.totalTaxableStateWages = totalTaxableStateWages;
	}

	public int getTotalExemptForDetroit() {
		return totalExemptForDetroit;
	}

	public void setTotalExemptForDetroit(int totalExemptForDetroit) {
		this.totalExemptForDetroit = totalExemptForDetroit;
	}

	public BigDecimal getNonTaxableFicaAndMediGrossValue() {
		return nonTaxableFicaAndMediGrossValue;
	}

	public void setNonTaxableFicaAndMediGrossValue(BigDecimal nonTaxableFicaAndMediGrossValue) {
		this.nonTaxableFicaAndMediGrossValue = nonTaxableFicaAndMediGrossValue;
	}

	public BigDecimal getNonTaxableFicaAndMediGrossSupplementalValue() {
		return nonTaxableFicaAndMediGrossSupplementalValue;
	}

	public void setNonTaxableFicaAndMediGrossSupplementalValue(BigDecimal nonTaxableFicaAndMediGrossSupplementalValue) {
		this.nonTaxableFicaAndMediGrossSupplementalValue = nonTaxableFicaAndMediGrossSupplementalValue;
	}

	public int getIsPreTaxDeductionApplied() {
		return isPreTaxDeductionApplied;
	}

	public void setIsPreTaxDeductionApplied(int isPreTaxDeductionApplied) {
		this.isPreTaxDeductionApplied = isPreTaxDeductionApplied;
	}
	public BigDecimal getNonTaxableSDIGrossValue() {
		return nonTaxableSDIGrossValue;
	}

	public void setNonTaxableSDIGrossValue(BigDecimal nonTaxableSDIGrossValue) {
		this.nonTaxableSDIGrossValue = nonTaxableSDIGrossValue;
	}

	public BigDecimal getNonTaxableSDIGrossSupplementalValue() {
		return nonTaxableSDIGrossSupplementalValue;
	}

	public void setNonTaxableSDIGrossSupplementalValue(BigDecimal nonTaxableSDIGrossSupplementalValue) {
		this.nonTaxableSDIGrossSupplementalValue = nonTaxableSDIGrossSupplementalValue;
	}

	public BigDecimal getCaSDIExemptWages() {
		return caSDIExemptWages;
	}

	public void setCaSDIExemptWages(BigDecimal caSDIExemptWages) {
		this.caSDIExemptWages = caSDIExemptWages;
	}

	public BigDecimal getHandlingFee() {
		return handlingFee;
	}

	public void setHandlingFee(BigDecimal handlingFee) {
		this.handlingFee = handlingFee;
	}

	public Integer getIncludeGTLIncomeInFIT() {
		return includeGTLIncomeInFIT;
	}

	public void setIncludeGTLIncomeInFIT(Integer includeGTLIncomeInFIT) {
		this.includeGTLIncomeInFIT = includeGTLIncomeInFIT;
	}

	public List<TaxOverrideAmountDto> getTaxOverrideAmountList() {
		return taxOverrideAmountList;
	}

	public void setTaxOverrideAmountList(List<TaxOverrideAmountDto> taxOverrideAmountList) {
		this.taxOverrideAmountList = taxOverrideAmountList;
	}	
}