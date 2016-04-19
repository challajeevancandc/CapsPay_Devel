package com.capspay.dto.gtn;

import java.io.Serializable;
import java.math.BigDecimal;

import com.symmetry.ste.FederalFilingStatus;
import com.symmetry.ste.WageType;

public class GtnGrossData implements Serializable {

	private static final long serialVersionUID = 1L;
	
	private String payDate; 
	private String origAddressPayDate; 
	private String origW4PayDate; 

	private Integer unionContractId;

	private BigDecimal futaRate = BigDecimal.ZERO;
	private BigDecimal futaCreditReductionRate =BigDecimal.ZERO;
	
	//Employee Federal Withholding Certificate Info
	private Integer eorEmployeeW4FedId = null;
	private int isExemptW4Fwt;
	private int isExemptW4CFwt;
	private int isExemptW4FwtExpired;
	private String exemptW4FwtExpiry; 
	private FederalFilingStatus filingStatus = FederalFilingStatus.MARRIED;
	private int numberExemptions = 2;
	private int isRoundFwt;
	private BigDecimal additionalWh = BigDecimal.ZERO;
	
	// Employee Information
	private Integer eorEmployeeId;
	private int employeeTypeId;
	private String ssn;
	private String employeeType;
	private Integer eorLoanOutCorpId = null;
	private String fedId;
	private String citizenStatus;
	private int    isPayToAgent;
	private Integer AgentId;
	private String lastName;
	private String firstName;
	private String middleInitial;
	private Integer eorEmployeeAddressResidentId = null;
	private Integer eorEmployeeAddressMailingId = null;
	
	
	//Employee Type exemption Flags
	private int isExemptFWT;
	private int isExemptFICA;
	private int isExemptFICAEmployer;
	private int isExemptMedi;
	private int isExemptFUTA;
	private int isExemptSWT;                                   
	private int isExemptSDI;
	private int isExemptSUTA;
	private int isExemptLocal;
    private int isSymmetryNRA;
	
	private String resLocationCode; 
	private String resMunicipalityCode; 
	private String resSchoolDistrictCode; 
	private String resTransitDistrictCode; 
	private String resStateCode; 
	private String resAddress1; 
	private String resCity; 
	private String resState; 
	private String resZip; 
	private String resCountry; 
	private String sutaStateCode; 
	private String sutaStateAbbrev; 
	private int isSuiResState;
	private int isSpecifySuiState;
	private BigDecimal sutaStateRate = BigDecimal.ZERO; 
	private BigDecimal currentPeriodSUIWages = BigDecimal.ZERO;
	
	private BigDecimal fedWages = BigDecimal.ZERO;
	private BigDecimal canadaFedWages = BigDecimal.ZERO;
	private BigDecimal fedHours = BigDecimal.ZERO;
	private BigDecimal fedSupplementalWages = BigDecimal.ZERO;
	private WageType fedWageType = WageType.REGULAR; // Could be Supplemental

	private BigDecimal ytdFitTaxes = BigDecimal.ZERO;
	private BigDecimal ytdFitWages = BigDecimal.ZERO;
	private BigDecimal ytdFitCalculatedOn = BigDecimal.ZERO;
	private BigDecimal ytdFitSupplementalWages = BigDecimal.ZERO;

	private BigDecimal ytdFicaTaxes = BigDecimal.ZERO;
	private BigDecimal ytdFicaWages = BigDecimal.ZERO;
	private BigDecimal ytdFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal ytdERFicaTaxes = BigDecimal.ZERO;
	private BigDecimal ytdERFicaWages = BigDecimal.ZERO;
	private BigDecimal ytdERFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal ytdMediTaxes = BigDecimal.ZERO;
	private BigDecimal ytdMediWages = BigDecimal.ZERO;
	private BigDecimal ytdMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal ytdMedi2Taxes = BigDecimal.ZERO;
	private BigDecimal ytdMedi2Wages = BigDecimal.ZERO;
	private BigDecimal ytdMedi2CalculatedOn = BigDecimal.ZERO;

	private BigDecimal ytdERMediTaxes = BigDecimal.ZERO;
	private BigDecimal ytdERMediWages = BigDecimal.ZERO;
	private BigDecimal ytdERMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal ytdERFutaTaxes = BigDecimal.ZERO;
	private BigDecimal ytdERFutaWages = BigDecimal.ZERO;
	private BigDecimal ytdERFutaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal ytdERFutaSupTaxes = BigDecimal.ZERO;
	private BigDecimal ytdERFutaSupWages = BigDecimal.ZERO;
	private BigDecimal ytdERFutaSupCalculatedOn = BigDecimal.ZERO;

	private BigDecimal qtdFitTaxes = BigDecimal.ZERO;
	private BigDecimal qtdFitWages = BigDecimal.ZERO;
	private BigDecimal qtdFitSupplementalWages = BigDecimal.ZERO;

	private BigDecimal qtdFicaTaxes = BigDecimal.ZERO;
	private BigDecimal qtdFicaWages = BigDecimal.ZERO;
	private BigDecimal qtdFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal qtdERFicaTaxes = BigDecimal.ZERO;
	private BigDecimal qtdERFicaWages = BigDecimal.ZERO;
	private BigDecimal qtdERFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal qtdMediTaxes = BigDecimal.ZERO;
	private BigDecimal qtdMediWages = BigDecimal.ZERO;
	private BigDecimal qtdMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal qtdERMediTaxes = BigDecimal.ZERO;
	private BigDecimal qtdERMediWages = BigDecimal.ZERO;
	private BigDecimal qtdERMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal qtdERFutaTaxes = BigDecimal.ZERO;
	private BigDecimal qtdERFutaWages = BigDecimal.ZERO;
	private BigDecimal qtdERFutaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal mtdFitTaxes = BigDecimal.ZERO;
	private BigDecimal mtdFitWages = BigDecimal.ZERO;
	private BigDecimal mtdFitSupplementalWages = BigDecimal.ZERO;

	private BigDecimal mtdFicaTaxes = BigDecimal.ZERO;
	private BigDecimal mtdFicaWages = BigDecimal.ZERO;
	private BigDecimal mtdFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal mtdERFicaTaxes = BigDecimal.ZERO;
	private BigDecimal mtdERFicaWages = BigDecimal.ZERO;
	private BigDecimal mtdERFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal mtdMediTaxes = BigDecimal.ZERO;
	private BigDecimal mtdMediWages = BigDecimal.ZERO;
	private BigDecimal mtdMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal mtdERMediTaxes = BigDecimal.ZERO;
	private BigDecimal mtdERMediWages = BigDecimal.ZERO;
	private BigDecimal mtdERMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal mtdERFutaTaxes = BigDecimal.ZERO;
	private BigDecimal mtdERFutaWages = BigDecimal.ZERO;
	private BigDecimal mtdERFutaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal cpFitTaxes = BigDecimal.ZERO;
	private BigDecimal cpFitWages = BigDecimal.ZERO;
	private BigDecimal cpFitSupplementalWages = BigDecimal.ZERO;

	private BigDecimal cpFicaTaxes = BigDecimal.ZERO;
	private BigDecimal cpFicaWages = BigDecimal.ZERO;
	private BigDecimal cpFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal cpERFicaTaxes = BigDecimal.ZERO;
	private BigDecimal cpERFicaWages = BigDecimal.ZERO;
	private BigDecimal cpERFicaCalculatedOn = BigDecimal.ZERO;

	private BigDecimal cpMediTaxes = BigDecimal.ZERO;
	private BigDecimal cpMediWages = BigDecimal.ZERO;
	private BigDecimal cpMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal cpERMediTaxes = BigDecimal.ZERO;
	private BigDecimal cpERMediWages = BigDecimal.ZERO;
	private BigDecimal cpERMediCalculatedOn = BigDecimal.ZERO;

	private BigDecimal cpERFutaTaxes = BigDecimal.ZERO;
	private BigDecimal cpERFutaWages = BigDecimal.ZERO;
	private BigDecimal cpERFutaCalculatedOn = BigDecimal.ZERO;
}
