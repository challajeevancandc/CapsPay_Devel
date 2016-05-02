package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Iterator;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dto.gtn.GtnCalculatedTaxData;
import com.capspay.dto.gtn.GtnFcrData;
import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.dto.gtn.GtnGrossDataDetail;
import com.capspay.dto.gtn.GtnNonSymmetryTaxDataDto;
import com.capspay.dto.gtn.GtnStateGrossDataDetails;
import com.capspay.dto.gtn.TaxableGrossDto;
import com.capspay.model.eor.EorTax;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnEorTaxService;
import com.capspay.service.symmetry.SymmetryTaxCalculationService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.DateUtil;
import com.capspay.utils.GtnConstants;
import com.symmetry.ste.CalcMethod;

@Transactional
@Service
public class GtnEorTaxServiceImpl implements GtnEorTaxService {

	private static final Logger logger = LoggerFactory.getLogger(GtnEorTaxServiceImpl.class);
	
	@Autowired
	GtnCalculationService gtnCalculationService;
	
	@Autowired
	SymmetryTaxCalculationService symmetryTaxCalculationService;
	
	
	@Autowired
	GtnCalculationDao gtnCalculationDao;
	
	
	boolean[] isERSUISCSet = new boolean[100];
	
	@Override
	public void processEmployees(Integer eorId, Long invoiceGroupId, String payDate, Integer updateUser) throws Exception {
		
		String type = "EOR";
		
    	int prevPayPeriod = 0;
		int prevWorkPeriod = 0;
		int firstWorkPeriod = 0;
		
		// Load FCR
		List<GtnFcrData> eorFcrList = gtnCalculationDao.getEorFcrList(payDate);
		
		// Load Non Symmetry tax
		//List<GtnNonSymmetryTaxDataDto> eorNonSymmetryTaxList = gtnCalculationDao.getNonSymmetryTaxList(invoiceGroupId, payDate, type);
		// TODO: 
		
		// Calculate & Load MTF
		
		// Load Taxable gross list
		
		List<TaxableGrossDto> grossList = gtnCalculationService.getTaxableGrossList(invoiceGroupId, type);
		
		
		if (grossList != null && !grossList.isEmpty()) {
			
			Iterator<TaxableGrossDto> listIteror = grossList.iterator();
			
			TaxableGrossDto grossRow = listIteror.next();
			
			GtnGrossData gtnData = null;
			while (grossRow != null) {
				
				logger.info("EOR Taxes - Employee #: " + grossRow.getSsn());
				gtnData = new GtnGrossData();
				
				grossRow.setEorId(eorId);
				
				int previousEorEmployeeId = grossRow.getEorEmployeeId();
				gtnData.setInvoiceGroupId(invoiceGroupId);
				gtnData.setPayDate(payDate);
				
				gtnData.setEorId(grossRow.getEorId());
				gtnData.setUpdateUser(updateUser);
				gtnData.setEorEmployeeId(grossRow.getEorEmployeeId());
				gtnData.setSsn(grossRow.getSsn());
				gtnData.setEmployeeType(grossRow.getEmployeeType());
				gtnData.setEmployeeTypeId(grossRow.getEmployeeTypeId());
				
				gtnData.setIsCfwExempt(grossRow.getIsCfwExempt());
				
				gtnData.setIsExemptFwt(grossRow.getIsExemptFwt());
				gtnData.setIsExemptFica(grossRow.getIsExemptFica());
				gtnData.setIsExemptFicaEmployer(grossRow.getIsExemptFica());
				gtnData.setIsExemptMedi(grossRow.getIsExemptMedi());
				gtnData.setIsExemptFuta(grossRow.getIsExemptFuta());
				gtnData.setIsExemptSwt(grossRow.getIsExemptSwt());
				gtnData.setIsExemptSuta(grossRow.getIsExemptSuta());
				
				// Federal exempts
				gtnData.setIsExemptSdi(grossRow.getIsExemptSdi());
				gtnData.setIsExemptLwt(grossRow.getIsExemptLwt());
				gtnData.setIsSymmetryNra(grossRow.getSymmetryNra());
				gtnData.setEorLoanOutCorpId(grossRow.getEorLoanOutCorpId());
				gtnData.setFedId(grossRow.getFedId());
				gtnData.setCitizenStatus(grossRow.getCitizenStatus());
				gtnData.setIsPayToAgent(grossRow.getIsPayToAgent());
				gtnData.setAgentId(grossRow.getAgentId());
				gtnData.setPayFrequncey(grossRow.getPayFrequency());
				gtnData.setLastName(grossRow.getLastName());
				gtnData.setFirstName(grossRow.getFirstName());
				gtnData.setMiddleInitial(grossRow.getMiddleInitial());
				gtnData.setPaySheetId(grossRow.getPaySheetId());
				gtnData.setPayYearMonth(grossRow.getPayYearMonth());
				gtnData.setIsAdjustOrigGeocode(grossRow.getIsAdjustOrigGeocode());
				gtnData.setIsAdjustOrigFedStateW4(grossRow.getIsAdjustOrigFedStateW4());
				
				int incrementPeriod = 0;
		    	boolean usePayPeriod = false;
		    	firstWorkPeriod = grossRow.getWorkPeriod();
				
				
				// Load Employee Address
				gtnCalculationService.loadEmployeeAddress(gtnData, gtnData.getEorEmployeeId(), payDate);
				
				gtnCalculationService.loadEmployeeInfo(gtnData, false);
				
				if ("CORP".equalsIgnoreCase(gtnData.getEmployeeType())) {
					
					gtnData.setTimecardHeaderId(grossRow.getTimecardHeaderId());
					
					while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId()) {
						prevPayPeriod = grossRow.getPayPeriod();
						prevWorkPeriod = grossRow.getWorkPeriod();
						while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId() && prevPayPeriod == grossRow.getPayPeriod() && prevWorkPeriod == grossRow.getWorkPeriod()) {
							gtnData.setTimecardHeaderId(grossRow.getTimecardHeaderId());
							gtnData.setWcCode(grossRow.getWcCode());
							
							//Load Gross for Employee
							addWages(gtnData, grossRow, 0);
							
							if (usePayPeriod || (prevPayPeriod > 0 && prevWorkPeriod > 0 && ((prevPayPeriod/100) > (firstWorkPeriod / 100)))) {
								
							}
							
							updateFederalandStateWages(gtnData);
							//calculateNonSymmetryTaxes(gtnData);
							//saveOrUpdateTaxes(gtnData);
							
//							pcd.clearMTDTaxes();
							
//							updateMTDTaxes
							
//							pcd.clearQTDTaxes();
							
//							pcd.updateQTDTaxes();
							
//							pcd.updateYTDTaxes();
							
//							calculateGarnishments
						}
					}
					
					
				} else {
					// Load Employee Info
					// Load SUI, Federal, State, and Local (if any) Withholding info
					
					String savedWorkState = ApplicationConstants.EMPTY_STRING;
					
					gtnData.setTimecardHeaderId(grossRow.getTimecardHeaderId());
					gtnData.setStartOfWeek(grossRow.getStartOfWeek());
					gtnData.setWorkStartDate(grossRow.getWorkStartDate());
					gtnData.setWorkEndDate(grossRow.getWorkEndDate());
					
					// Load YTD for employee
					gtnCalculationService.loadEorEmployeeYtdGross(gtnData);
					
					// Load QTD for employee
					gtnCalculationService.loadEorEmployeeQtdGross(gtnData); 
					
					// load MTD for employee
					gtnCalculationService.loadEorEmployeeMtdGross(gtnData); 
					
					gtnData.setAdditionalFuta(BigDecimal.ZERO);
					gtnData.setFutaSubjectWages(BigDecimal.ZERO);
					gtnData.setAdditionalSutaWages(BigDecimal.ZERO);
					
					boolean isAlreadyTaken = false;
				
					while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId()) {
						prevPayPeriod = grossRow.getPayPeriod();
						prevWorkPeriod = grossRow.getWorkPeriod();
						
						while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId() 
								&& prevWorkPeriod == grossRow.getWorkPeriod()) {
							
							gtnData.setPayPeriod(grossRow.getPayPeriod());
							gtnData.setPayMonth(grossRow.getPayMonth());
							gtnData.setPayQuarter(grossRow.getPayQuarter());
							
							gtnData.setWorkPeriod(grossRow.getWorkPeriod());
							gtnData.setWorkMonth(grossRow.getWorkMonth());
							gtnData.setWorkQuarter(grossRow.getWorkQuarter());
							
							if (!savedWorkState.equals(grossRow.getWorkState()) && !gtnData.getResState().equals(grossRow.getWorkState())) {
								//Load State W-4 Info, if required
								gtnCalculationService.loadStateW4Info(gtnData, grossRow.getWorkGeoCode().substring(0, 2), grossRow.getWorkState());
	            				savedWorkState = grossRow.getWorkState();
							}
							
							gtnData.setTimecardHeaderId(grossRow.getTimecardHeaderId());
							gtnData.setWcCode(grossRow.getWcCode());
							
							// Load current period for employee
							gtnCalculationService.loadEorEmployeeCurrentPeriodList(gtnData);
						
							if (!grossRow.getWorkCountry().equalsIgnoreCase(GtnConstants.CNTRY_USA) && !grossRow.getWorkCountry().equalsIgnoreCase(GtnConstants.CNTRY_US)) {
								//For work outside the US, substitute US Resident address
								grossRow.setWorkGeoCode(gtnData.getResLocationCode());
								grossRow.setWorkState(gtnData.getResState());
								grossRow.setWorkMunicipalityCode(gtnData.getResMunicipalityCode());
								grossRow.setWorkSchoolDistrictCode(gtnData.getResSchoolDistrictCode());
								grossRow.setWorkTransitDistrictCode(gtnData.getResTransitDistrictCode());
							}
							
							if (!grossRow.getWorkGeoCode().equals(GtnConstants.DEFAULT_LOC_CODE)
									&& !grossRow.getWorkState().equals("XX")
									&& !gtnData.getResLocationCode().equals(GtnConstants.DEFAULT_LOC_CODE)
									&& !gtnData.getResState().equals("XX")) {
								// Has proper address.
								int jeddId = 0;

		            			if (grossRow.getWorkGeoCode().substring(0, 2).equals("39")) {
		            				//Store Additional JEDD info for this Ohio Geo code
		            				//jeddId = getJEDDInfo(pcd, sqlRow.getWorkGeoCode());
		            				//TODO
		            			}
		            			
		            			//Load Gross for Employee
		            			addWages(gtnData, grossRow, jeddId);
		            			
		            			//Set State Unemployment info
		            			
		            			// TODO:
			            		/*if (!setSutaRate(pcd, sqlRow.getWorkGeoCode().substring(0, 2))) {
		            				rc = false;	
		            			}*/
		            			
		            			
							} else {
								// TODO: Throw error message
							}
							
							if (listIteror.hasNext()) {
								grossRow = listIteror.next();
							} else {
								grossRow = null;
							}
							
						} // Change in Period or Employee or EOD
						
						
						// Clear employee level fields
						
						// update state and federal wages
						updateFederalandStateWages(gtnData);
						// START STE Process
						
						gtnData.setCalculatedTaxList(symmetryTaxCalculationService.calculateTaxes(gtnData, false));
						
						// Calculate Medicare 2 taxes.
						
						// Calculate Non Symmetry Taxes
						
						
						// locate symmetry calculated FWT and give credit for calculated non Symmetry tax
						
						// Calculate Canada TAXES    	
						
						// Insert into PS_EOR_TAX
						saveEorTax(gtnData);
						gtnData = null;
					}
				}
			}
		}
		
	}
	
	
	@Transactional(propagation = Propagation.REQUIRES_NEW)
	public void saveEorTax(GtnGrossData gtnData) {
		List<GtnCalculatedTaxData> eorTaxList = gtnData.getCalculatedTaxList();
		
		if (eorTaxList != null && !eorTaxList.isEmpty()) {
			for (GtnCalculatedTaxData eorTax : eorTaxList) {
				if (eorTax.getTaxAmount().compareTo(BigDecimal.ZERO) != 0 || eorTax.getTaxGrossWages().compareTo(BigDecimal.ZERO) != 0) {
					EorTax tax = new EorTax();
					
					tax.setTimecardHeaderId(eorTax.getTimecardHeaderId());
					tax.setAmount(eorTax.getTaxAmount());
					tax.setTaxableAmount(eorTax.getTaxGrossWages());
					tax.setAmountCalculatedOn(eorTax.getTaxSubjectWages());
					
					if (eorTax.getTaxId().endsWith("-000-0000-ER_FUTA-SUP")) {
						tax.setTaxType("00-000-0000-ER_FUTA-SUP");
					} else {
						tax.setTaxType(eorTax.getTaxId());
					}
					
					tax.setGeoCode(eorTax.getTaxGeoCode());
					
					tax.setIsEmployeeTax(eorTax.getTaxId().contains("-ER_") ? 1 : 0);
					tax.setIsSupplementalPay(((eorTax.getTaxId().contains("-FIT-") || eorTax.getTaxId().contains("-SIT-")) && "SUPPLEMENTAL".equals(eorTax.getTaxPayType())) ? 1 : 0);
					
					if (!eorTax.getTaxId().startsWith("99-000-0000-")) {
						tax.setCountry("US");
					} else {
						//Picks up Country Code from Tax Id
						tax.setCountry(eorTax.getTaxId().substring(12, 14));
					}
					
					tax.setUpdateCount(0);
					tax.setDeleted(0);
					tax.setUpdateUser(gtnData.getUpdateUser());
					tax.setUpdateDatetime(DateUtil.getFullDate());
					tax.setCreateDatetime(DateUtil.getFullDate());
					
					if (eorTax.getTaxPercentage().compareTo(BigDecimal.ZERO) > 0) {
						tax.setTaxRate(eorTax.getTaxPercentage());
					} else {
						// Find Tax Rate
					}
					
					tax.setState(getStateByCode(eorTax.getTaxGeoCode().substring(0, 2)));
					
					gtnCalculationDao.saveOrUpdateEorTaxes(tax);
				}
			}
		}
	}
	
	
	/*private void saveOrUpdateTaxes(GtnGrossData gtnData) {
		EorTax taxData = new EorTax();
		
		TreeMap<String, String> stateTranslations = new TreeMap<String, String>();
		
		List<StateTranslationData> stateList = new ArrayList<StateTranslationData>();
		
		if (stateList != null && !stateList.isEmpty()) {
			for (StateTranslationData stateData : stateList) {
				stateTranslations.put(stateData.getStateNum(), stateData.getState());
			}
		}
		
		for (int i = 0; i <= lastTaxPerPayCard; i++ ) {
			
			taxData.setPayYearMonth(gtnData.getPayYearMonth());
			taxData.setTimecardHeaderId(gtnData.getTimecardHeaderId());
			
			if (gtnData.getTaxType().contains("-ER_")) {
				taxData.setIsEmployeeTax(0);
			} else {
				taxData.setIsEmployeeTax(1);
			}
			
			if (gtnData.getTaxType().contains("-FIT-") || (gtnData.getTaxType().contains("-SIT-") && gtnData.getTaxType().contains("SUPPLEMENTAL"))) {
				taxData.setIsSupplementalPay(1);
			} else {
				taxData.setIsSupplementalPay(0);
			}
			
			if (gtnData.getTaxType().endsWith("-000-0000-ER_FUTA-SUP")) {
				taxData.setState(stateTranslations.get(gtnData.getTaxType().substring(0, 2)));
//				sqlRow.setgtnData.getTaxType()("00-000-0000-ER_FUTA-SUP");
			} else {
				taxData.setState(stateTranslations.get(gtnData.getTaxGeoCode().substring(0, 2)));
			}
			if (gtnData.getTaxType() == null || !gtnData.getTaxType().startsWith("99-000-0000-")) {
				taxData.setCountry(GtnConstants.CNTRY_US);
			} else {
				taxData.setCountry(gtnData.getTaxType().substring(12, 14));
			}
			taxData.setAmount(gtnData.getTaxAmount());
			
			if (gtnData.getTaxType().contains("-SIT-") && gtnData.getTaxGeoCode().substring(0, 2).equals(gtnData.getResStateCode())) {
				BigDecimal wages = stateNonResWageReporting(gtnData.getResStateCode(), gtnData.getTaxGrossSubjectWages(), gtnData);
				taxData.setTaxableAmount(wages);
				taxData.setAmountCalculatedOn(wages);
			} else {
				taxData.setTaxableAmount(gtnData.getTaxSubjectWages());
				taxData.setAmountCalculatedOn(gtnData.getTaxGrossSubjectWages());
			}
			
			if (gtnData.getTaxPercentage().compareTo(BigDecimal.ZERO) > 0) {
				taxData.setTaxRate(gtnData.getTaxPercentage());
			} else {
				getTaxRateIfAny(gtnData);
			}
			taxData.setGeoCode(gtnData.getTaxGeoCode());
			taxData.setUpdateUser(gtnData.getUpdateUser());
			
			if (gtnData.getTaxType().substring(3, 11).equals("000-0000") || gtnData.getTaxAmount().compareTo(BigDecimal.ZERO) != 0 || gtnData.getTaxGrossSubjectWages().compareTo(BigDecimal.ZERO) != 0) {
				if (gtnData.getTaxType().contains("-SIT-") || stateHasSWT(gtnData.getTaxType().substring(0, 2))) {
					gtnCalculationDao.saveOrUpdateEorTaxes(taxData);
				}
			}
		}
	}*/

	private BigDecimal getTaxRateIfAny(GtnGrossData gtnData) {
		
		BigDecimal taxRate = BigDecimal.ZERO;
		
		if (gtnData.getTaxType().endsWith("-000-0000-ER_FUTA-000")) {
			taxRate = gtnData.getFutaRate().multiply(new BigDecimal("100"));
		} else if (gtnData.getTaxType().endsWith("-000-0000-ER_FUTA-SUP")) {
			
			//taxRate = pcd.getRateFCR(taxId.substring(0, 2)).multiply(new BigDecimal("100")).toString();
			taxRate = new BigDecimal("00");//.multiply(new BigDecimal("100")) <--------------------------------- always returning zero
		} else if (gtnData.getTaxType().endsWith("-000-0000-ER_SUTA-000")) {
			
			taxRate = new BigDecimal("00");
		} else if ((gtnData.getTaxType().endsWith("-000-0000-FIT-000") || gtnData.getTaxType().endsWith("-000-0000-SIT-000")) &&  gtnData.getPayType().equals("SUPPLEMENTAL")) {
			
			BigDecimal rate = new BigDecimal("-1.00");
			
			if (gtnData.getSupplementalRateStateCode().equals(gtnData.getTaxType().substring(0, 2))) {
				rate = gtnData.getSupplementalRate();
			}
			
			if (rate.compareTo(BigDecimal.ZERO) >= 0) {
				taxRate = rate.multiply(new BigDecimal("100"));
			}
		}
		return taxRate;
	}

	
	private boolean stateHasSWT(String stateCode) {
		
		boolean rc = true;

		if ((stateCode.equals("02")) 		//Alaska
		  || (stateCode.equals("12")) 		//Florida
		  || (stateCode.equals("32")) 		//Nevada
		  || (stateCode.equals("33")) 		//New Hampshire
		  || (stateCode.equals("46")) 		//South Dakota
		  || (stateCode.equals("47")) 		//Tennessee
		  || (stateCode.equals("48")) 		//Texas
		  || (stateCode.equals("53")) 		//Washington
		  || (stateCode.equals("56"))) {	//Wyoming
			rc = false;
		}
		
		return rc;
		
	}


	/*private BigDecimal stateNonResWageReporting(String resStateCode, BigDecimal taxGrossSubjectWages, GtnGrossData gtnData) {
		
		BigDecimal taxedNonResGross = new BigDecimal(taxGrossSubjectWages.toString());
		BigDecimal taxedResGross = BigDecimal.ZERO;
		
		if ((!isWithholdOnOutOfStateWages(resStateCode))
				  || (resStateCode.equals("15")) 		//Hawaii
				  || (resStateCode.equals("49")) 		//Utah
				  || (resStateCode.equals("50"))) {		//Vermont
			
			//Just Taxable Wages in Resident State
			taxedNonResGross = BigDecimal.ZERO;
			if (gtnData.getTaxType().contains("-SIT-") && gtnData.getTaxGeoCode().substring(0, 2).equals(resStateCode)) {
				
				taxedNonResGross = taxedNonResGross.add(gtnData.getTaxGrossWages());
				
			}
		} else if ((resStateCode.equals("01")) 		//Alabama
					  || (resStateCode.equals("05")) 		//Arkansas
					  || (resStateCode.equals("08")) 		//Colorado
					  || (resStateCode.equals("22")) 		//Louisianna
					  || (resStateCode.equals("28")) 		//Mississippi
					  || (resStateCode.equals("37")) 		//North Carolina
					  || (resStateCode.equals("38"))) { //North Dakota
				if (gtnData.getTaxType().contains("-SIT-") && !gtnData.getTaxGeoCode().substring(0, 2).equals(resStateCode) && gtnData.getTaxAmount().compareTo(BigDecimal.ZERO) > 0) {
					taxedNonResGross = taxedNonResGross.subtract(gtnData.getTaxGrossSubjectWages());
				}
				if (gtnData.getTaxType().contains("-SIT-") && gtnData.getTaxGeoCode().substring(0, 2).equals(resStateCode)) {
					taxedResGross = taxedResGross.add(gtnData.getTaxGrossWages());
				}
				//non Resident State Gross Can't be less than Gross earned in Resident State
				if (taxedNonResGross.compareTo(taxedResGross) < 0) {
					taxedNonResGross = taxedResGross;  
				}
		}
		
		if (taxedNonResGross.compareTo(BigDecimal.ZERO) < 0) {
			taxedNonResGross = BigDecimal.ZERO;
		}
		return taxedNonResGross;
	}*/

	private boolean isWithholdOnOutOfStateWages(String stateCode) {
		boolean rc = true;
		if ((stateCode.equals("04")) // Arizona - extra test for override?
				|| (stateCode.equals("10")) // Deleware - extra test for override?
				|| (stateCode.equals("39")) // Ohio
				|| (stateCode.equals("44"))) { // Rhode Island
			rc = false;
		} else {
			rc = stateHasSWT(stateCode);
		}
		return rc;
	}
	
	private void calculateNonSymmetryTaxes(GtnGrossData gtnData) {
		
		boolean isEESDISet = false;
		boolean isERSDISet = false;
		boolean isERCATSet = false;
		boolean isEEFLISet = false;
		boolean isEESUISet = false;
		boolean isERSUISet = false;
		boolean isERNVMBTSet = false;
		
		// Load Non Symmetry tax
		List<GtnNonSymmetryTaxDataDto> eorNonSymmetryTaxList = gtnCalculationDao.getNonSymmetryTaxList(gtnData.getInvoiceGroupId(), gtnData.getPayDate(), GtnConstants.EOR);
		
		if (eorNonSymmetryTaxList != null && !eorNonSymmetryTaxList.isEmpty()) {
			
			for (GtnNonSymmetryTaxDataDto gtnNonSymmetryTaxData : eorNonSymmetryTaxList) {
				
				if (((gtnNonSymmetryTaxData.getEmployeeTypeId() == -1 && gtnNonSymmetryTaxData.getIsAllEmployeeTypesExceptCorp() == 1) || (gtnNonSymmetryTaxData.getEmployeeTypeId() == gtnData.getEmployeeTypeId()) 
						|| (gtnNonSymmetryTaxData.getIsAllEmployeeTypesExceptCorp() == 0 && gtnNonSymmetryTaxData.getEmployeeTypeId().equals(GtnConstants.CORP_EMPLOYEE)))
						&& (gtnNonSymmetryTaxData.getWcCode() == null || gtnNonSymmetryTaxData.getWcCode().compareTo(ApplicationConstants.EMPTY_SPACE) <= 0 || gtnNonSymmetryTaxData.getWcCode().equalsIgnoreCase(gtnData.getWcCode()))
						&& (gtnNonSymmetryTaxData.getExcludeWcCode() == null || gtnNonSymmetryTaxData.getExcludeWcCode().compareTo(ApplicationConstants.EMPTY_SPACE) <= 0 || !gtnNonSymmetryTaxData.getExcludeWcCode().equalsIgnoreCase(gtnData.getWcCode()))) {
					
					//lookup wages for country / state / location
					String geoCode = gtnNonSymmetryTaxData.getStateCode() + "-000-0000";
					String state = gtnNonSymmetryTaxData.getStateCode();
					String county = "000";
					String feature = "0000";
					String city = ApplicationConstants.EMPTY_STRING;
					Integer locationId = -1;
					String municipalityCode = ApplicationConstants.EMPTY_STRING;
					String schoolDistrictCode = ApplicationConstants.EMPTY_STRING;
					String transitCode = ApplicationConstants.EMPTY_STRING;
					String locLocalTaxCode = ApplicationConstants.EMPTY_STRING;
					
					BigDecimal tax = BigDecimal.ZERO;
					BigDecimal calculatedOn = BigDecimal.ZERO;
					BigDecimal taxable = BigDecimal.ZERO;
					BigDecimal hours = BigDecimal.ZERO;
					BigDecimal calcPercent = BigDecimal.ZERO;
					BigDecimal taxRate = gtnNonSymmetryTaxData.getTaxRate();
					String calculateBy = "%";
					
					
					if (!gtnNonSymmetryTaxData.getCountry().equals(GtnConstants.CNTRY_US) && !gtnNonSymmetryTaxData.getCountry().equals(GtnConstants.CNTRY_USA)) {
						geoCode = "99-000-0000"; //All Foreign Country withholdings will be set-up with a code of 99-000-0000-XX where XX is the country code
						
					} else if (gtnNonSymmetryTaxData.getIsBasedOnLocation() == 1) {
						
						if (gtnNonSymmetryTaxData.getLocationLevel() == 0 || gtnNonSymmetryTaxData.getLocationLevel() == 1) {
							//Location Name/GeoCode Level
							if (gtnNonSymmetryTaxData.getLocationLevel() == 0) {
								locationId = gtnNonSymmetryTaxData.getLocationId();
							}
							geoCode = gtnNonSymmetryTaxData.getGeocode();
							county = gtnNonSymmetryTaxData.getGeocode().substring(3);
							feature = county;
							county = county.substring(0, county.indexOf(ApplicationConstants.HYPHEN));
							feature = feature.substring(0, feature.indexOf(ApplicationConstants.HYPHEN) + 1);
							
						} else if (gtnNonSymmetryTaxData.getLocationLevel() == 2) {
							//Geocode Level 
							city = gtnNonSymmetryTaxData.getCity();
							county = gtnNonSymmetryTaxData.getGeocode().substring(3);
							county = county.substring(0, county.indexOf(ApplicationConstants.HYPHEN));
						} else if (gtnNonSymmetryTaxData.getLocationLevel() == 3) {
							county = gtnNonSymmetryTaxData.getGeocode().substring(3);
							county = county.substring(0, county.indexOf(ApplicationConstants.HYPHEN));
						} else if (gtnNonSymmetryTaxData.getLocationLevel() == 4) {
							municipalityCode = ApplicationConstants.EMPTY_STRING;
						} else if (gtnNonSymmetryTaxData.getLocationLevel() == 5) {
							schoolDistrictCode = ApplicationConstants.EMPTY_STRING;
						} else if (gtnNonSymmetryTaxData.getLocationLevel() == 6) {
							transitCode = ApplicationConstants.EMPTY_STRING;
						} else if (gtnNonSymmetryTaxData.getLocationLevel() == 7) {
							locLocalTaxCode = gtnNonSymmetryTaxData.getLocLocalTaxCode();
						} 
						
						if (gtnNonSymmetryTaxData.getGeocode().length() >= 7) {
							
							String temp = gtnNonSymmetryTaxData.getGeocode().substring(3);
        					int pos = temp.indexOf(ApplicationConstants.HYPHEN);
        					if (pos > 0) {
        						county = temp.substring(0, pos);
        						if (pos + 1 < temp.length()) {
        							feature = temp.substring(pos + 1);
        						}
        					}
						}
						geoCode = gtnNonSymmetryTaxData.getGeocode() + ApplicationConstants.HYPHEN + county + ApplicationConstants.HYPHEN + feature;
					}
					
					if (gtnNonSymmetryTaxData.getCountry().equals(GtnConstants.CNTRY_US) || gtnNonSymmetryTaxData.getCountry().equals(GtnConstants.CNTRY_USA)) {

						if (state.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0 || state.equals(GtnConstants.STR_ZERO) || 
								(gtnData.getSutaStateCode().compareTo(GtnConstants.STR_ZERO) > 0 && gtnData.getSutaStateCode().equals(state) && 
										((gtnNonSymmetryTaxData.getTaxType().contains("-SDI-") && !isEESDISet) || (gtnNonSymmetryTaxData.getTaxType().contains("32-000-0000-ER_POP-003") && !isERNVMBTSet) || 
												(gtnNonSymmetryTaxData.getTaxType().contains("-ER_CAT-") && !isERCATSet) || (gtnNonSymmetryTaxData.getTaxType().contains("-ER_SDI-") && !isERSDISet) ||
												(gtnNonSymmetryTaxData.getTaxType().contains("-ER_TDI-") && !isERSDISet) || (gtnNonSymmetryTaxData.getTaxType().contains("-FLI-") && !isEEFLISet) ||
												(gtnNonSymmetryTaxData.getTaxType().contains("-SUI-") && !isEESUISet) || (gtnNonSymmetryTaxData.getTaxType().contains("-ER_SUTA-") && !isERSUISet) ||
												(gtnNonSymmetryTaxData.getTaxType().contains("-ER_SUTA_SC") && !isERSUISCSet(gtnNonSymmetryTaxData.getTaxType()))))) {
							//Federal wages
							taxable = gtnData.getFedWages().add(gtnData.getFedSupplementalWages());
							
							if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
								hours = gtnData.getFedHours(); ////Federal hours
								calculateBy = GtnConstants.STR_HOURS;
							}
							
							if (gtnData.getSutaStateCode().compareTo(GtnConstants.STR_ZERO) > 0 && gtnData.getSutaStateCode().equals(state)) {
								if (gtnNonSymmetryTaxData.getTaxType().contains("-SDI-")) {
									isEESDISet = true;
								} else if (gtnNonSymmetryTaxData.getTaxType().contains("-ER_SDI-") || gtnNonSymmetryTaxData.getTaxType().contains("-ER_TDI-")) {
									isERSDISet = true;
								} else if (gtnNonSymmetryTaxData.getTaxType().contains("-FLI-")) {
									isEEFLISet = true;
								} else if (gtnNonSymmetryTaxData.getTaxType().contains("-SUI-")) {
									isEESUISet = true;
								} else if (gtnNonSymmetryTaxData.getTaxType().contains("-ER_SUTA-")) {
									isERSUISet = true;
								} else if (gtnNonSymmetryTaxData.getTaxType().contains("-ER_CAT-")) {
									isERCATSet = true;
								} else if (gtnNonSymmetryTaxData.getTaxType().equals("32-000-0000-ER_POP-003")) {
									isERNVMBTSet = true;
								} else if (gtnNonSymmetryTaxData.getTaxType().contains("-ER_SUTA_SC")) {
									setERSUISCTrue(gtnNonSymmetryTaxData.getTaxType());
								} 
							} 
						} else {
							if (gtnData.getSutaStateCode().compareTo(GtnConstants.STR_ZERO) > 0 
									&& !gtnData.getSutaStateCode().equals(state) 
									&& (gtnNonSymmetryTaxData.getTaxType().contains("-SDI-")
											|| gtnNonSymmetryTaxData.getTaxType().contains("32-000-0000-ER_POP-003") 
											|| gtnNonSymmetryTaxData.getTaxType().contains("-ER_CAT-") 
											|| gtnNonSymmetryTaxData.getTaxType().contains("-ER_SDI-") 
											|| gtnNonSymmetryTaxData.getTaxType().contains("-ER_TDI-") 
											|| gtnNonSymmetryTaxData.getTaxType().contains("-FLI-") 
											|| gtnNonSymmetryTaxData.getTaxType().contains("-SUI-") 
											|| gtnNonSymmetryTaxData.getTaxType().contains("-ER_SUTA-") 
											|| gtnNonSymmetryTaxData.getTaxType().contains("-ER_SUTA_SC")
											)
									) {
								taxable = BigDecimal.ZERO;
								hours = BigDecimal.ZERO;
								
							} else if (locationId > 0) {
								if (locationId == gtnData.getLocationId()) {
									taxable = gtnData.getWages();
								}
								if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									if (locationId == gtnData.getLocationId()) {
										hours = gtnData.getHours();
										calculateBy = GtnConstants.STR_HOURS;
									}
								}
							} else if (city.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0) {
								// FindWages
								if (gtnData.getLocationCode() != null && gtnData.getLocationCode().substring(0, 2).compareTo(state) == 0 && (gtnData.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) 
										&& (gtnData.getLocationCode().substring(7).compareTo(feature) == 0 || feature.compareTo(GtnConstants.STR_3_ZERO) == 0
										|| feature.compareTo(GtnConstants.STR_3_ZERO) == 0 
										|| feature.compareTo(GtnConstants.STR_4_ZERO) == 0
										|| feature.compareTo(GtnConstants.STR_5_ZERO) == 0) && !gtnData.isSupplemental()) {
									taxable = gtnData.getWages();
								} else {
									taxable = BigDecimal.ZERO;
								}
								// Hours
								if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									if (gtnData.getLocationCode().substring(0, 2).compareTo(state) == 0 && (gtnData.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) 
											&& (gtnData.getLocationCode().substring(7).compareTo(feature) == 0 || feature.compareTo(GtnConstants.STR_3_ZERO) == 0
											|| feature.compareTo(GtnConstants.STR_3_ZERO) == 0 
											|| feature.compareTo(GtnConstants.STR_4_ZERO) == 0
											|| feature.compareTo(GtnConstants.STR_5_ZERO) == 0) && !gtnData.isSupplemental()) {
										hours = gtnData.getHours();
									} else {
										hours = BigDecimal.ZERO;
									}
									calculateBy = GtnConstants.STR_HOURS;
								}
							} else {
								if (gtnData.getLocationCode().substring(0, 2).compareTo(state) == 0 && (gtnData.getLocationCode().substring(3, 6).compareTo(county) == 0 || (county.compareTo(GtnConstants.STR_3_ZERO) == 0)) && gtnData.getWorkCity().equalsIgnoreCase(city)) {
									taxable = BigDecimal.ZERO.add(gtnData.getWages());
								} else {
									taxable = BigDecimal.ZERO;
								}
								
								if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									hours = findCityHours(state, county, city, gtnData.getWorkCity(), gtnData.getLocationCode(), gtnData.getHours());
									calculateBy = GtnConstants.STR_HOURS;
								}
							}
						}
						if (gtnData.getEmployeeType().equals(GtnConstants.CORP_EMPLOYEE)) { // CORP
							if (state.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0 || state.equals(GtnConstants.STR_ZERO)) {
								//FWT
								if (!gtnData.getCitizenStatus().equals(GtnConstants.NON_CITIZEN)) {
									taxable = BigDecimal.ZERO;
								}
							} else if ((county.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0 || county.equals(GtnConstants.STR_3_ZERO)) && (feature.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0 || feature.equals(GtnConstants.STR_4_ZERO))) {
								if (gtnNonSymmetryTaxData.getTaxType().endsWith(GtnConstants.TAX_SIT_CORP_END) && !state.equals(GtnConstants.GEORGIA) && !state.equals(GtnConstants.MASSACHUSETTS) && !state.equals(gtnData.getStateUnregisteredCorp())) {
									taxable = BigDecimal.ZERO;
								}
							} else if (locationId > 0) {
								//Local wages  
								if (locationId == gtnData.getLocationId()) {
									taxable = gtnData.getWages();
								}
								if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									if (locationId == gtnData.getLocationId()) {
										hours = gtnData.getHours();
										calculateBy = GtnConstants.STR_HOURS;
									}
								}
							} else if (city.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0) {
								
								// findWages
								if (gtnData.getLocationCode().substring(0, 2).compareTo(state) == 0 && (gtnData.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) 
										&& (gtnData.getLocationCode().substring(7).compareTo(feature) == 0 || feature.compareTo(GtnConstants.STR_3_ZERO) == 0
										|| feature.compareTo(GtnConstants.STR_3_ZERO) == 0 
										|| feature.compareTo(GtnConstants.STR_4_ZERO) == 0
										|| feature.compareTo(GtnConstants.STR_5_ZERO) == 0) && !gtnData.isSupplemental()) {
									taxable = gtnData.getWages();
								} else {
									taxable = BigDecimal.ZERO;
								}
								
								// findHours
								if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									if (gtnData.getLocationCode().substring(0, 2).compareTo(state) == 0 && (gtnData.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) 
											&& (gtnData.getLocationCode().substring(7).compareTo(feature) == 0 || feature.compareTo(GtnConstants.STR_3_ZERO) == 0
											|| feature.compareTo(GtnConstants.STR_3_ZERO) == 0 
											|| feature.compareTo(GtnConstants.STR_4_ZERO) == 0
											|| feature.compareTo(GtnConstants.STR_5_ZERO) == 0) && !gtnData.isSupplemental()) {
										hours = gtnData.getHours();
										taxable = gtnData.getWages();
									} else {
										hours = BigDecimal.ZERO;
										taxable = BigDecimal.ZERO;
									}
									calculateBy = GtnConstants.STR_HOURS;
								}
							} else if (city.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0) {
								
								//FindWages
								if (gtnData.getLocationCode().substring(0, 2).compareTo(state) == 0 && (gtnData.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) 
										&& (gtnData.getLocationCode().substring(7).compareTo(feature) == 0 || feature.compareTo(GtnConstants.STR_3_ZERO) == 0
										|| feature.compareTo(GtnConstants.STR_3_ZERO) == 0 
										|| feature.compareTo(GtnConstants.STR_4_ZERO) == 0
										|| feature.compareTo(GtnConstants.STR_5_ZERO) == 0) && !gtnData.isSupplemental()) {
									taxable = gtnData.getWages();
								} else {
									taxable = BigDecimal.ZERO;
								}
								
								
								if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									// findHours
									if (gtnData.getLocationCode().substring(0, 2).compareTo(state) == 0 && (gtnData.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) 
											&& (gtnData.getLocationCode().substring(7).compareTo(feature) == 0 || feature.compareTo(GtnConstants.STR_3_ZERO) == 0
											|| feature.compareTo(GtnConstants.STR_3_ZERO) == 0 
											|| feature.compareTo(GtnConstants.STR_4_ZERO) == 0
											|| feature.compareTo(GtnConstants.STR_5_ZERO) == 0) && !gtnData.isSupplemental()) {
										hours = gtnData.getHours();
									} else {
										hours = BigDecimal.ZERO;
									}
									calculateBy = GtnConstants.STR_HOURS;
								}
							} else {
								if (gtnData.getLocationCode().substring(0, 2).compareTo(state) == 0 && (gtnData.getLocationCode().substring(3, 6).compareTo(county) == 0 || (county.compareTo(GtnConstants.STR_3_ZERO) == 0)) && gtnData.getWorkCity().equalsIgnoreCase(city)) {
									taxable = BigDecimal.ZERO.add(gtnData.getWages());
								} else {
									taxable = BigDecimal.ZERO;
								}
								if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									hours = findCityHours(state, county, city, gtnData.getWorkCity(), gtnData.getLocationCode(), gtnData.getHours());
									calculateBy = GtnConstants.STR_HOURS;
								}
							}
						}
					} else {
						
						//findWagesForCountry
						if (GtnConstants.CNTRY_CA.equalsIgnoreCase(gtnNonSymmetryTaxData.getCountry()) || GtnConstants.CNTRY_CAN.equalsIgnoreCase(gtnNonSymmetryTaxData.getCountry())) {
							taxable = gtnData.getCanadaFedWages();
						} else if (gtnNonSymmetryTaxData.getCountry().compareTo(gtnData.getCountry()) == 0) {
							taxable = gtnData.getWages();
						} else {
							taxable = BigDecimal.ZERO;
						}
					}
					
					if ((gtnNonSymmetryTaxData.getIsEorTax() == 1 && gtnData.isBilling()) || (gtnNonSymmetryTaxData.getIsBillingTax() == 1 && !gtnData.isBilling())) {
						hours = BigDecimal.ZERO;
						taxable = BigDecimal.ZERO;
					} 
					
					//Next, zero Taxable/Hours when they don't meet conditions
					if (taxable.compareTo(BigDecimal.ZERO) > 0 || hours.compareTo(BigDecimal.ZERO) > 0) {
						
						if (gtnNonSymmetryTaxData.getCountry().equals(GtnConstants.CNTRY_US) || gtnNonSymmetryTaxData.getCountry().equals(GtnConstants.CNTRY_USA)) {
							
							if (gtnNonSymmetryTaxData.getCalculatedOn().compareTo(ApplicationConstants.EMPTY_SPACE) > 0 && gtnNonSymmetryTaxData.getCalculatedOn().equals(GtnConstants.PAY_FREQUENCY_ANNUALLY)) {
								//Now determine if we should calculate the tax based on Res / Non-Res
								if (gtnNonSymmetryTaxData.getCalculatedOn().startsWith(GtnConstants.CALC_ON_R)) {
									
									// TODO : verify this block
									if (gtnNonSymmetryTaxData.getCalculatedOn().equals(GtnConstants.RESIDENT_STATE) && !gtnData.getResStateCode().equalsIgnoreCase(state)) {
										hours = BigDecimal.ZERO;
	                    				taxable = BigDecimal.ZERO;
									} else if (gtnData.getResStateCode().equalsIgnoreCase(state)) {
										if ((gtnNonSymmetryTaxData.getCalculatedOn().equals(GtnConstants.RESIDENT_LOCATION) && gtnNonSymmetryTaxData.getLocationLevel() == 1 && !gtnData.getResLocationCode().equalsIgnoreCase(gtnNonSymmetryTaxData.getGeocode()))
												|| (gtnNonSymmetryTaxData.getCalculatedOn().equals(GtnConstants.RESIDENT_CITY) && gtnData.getResCity().equalsIgnoreCase(gtnNonSymmetryTaxData.getCity()))) {
											hours = BigDecimal.ZERO;
		                    				taxable = BigDecimal.ZERO;
										} else if (gtnNonSymmetryTaxData.getCalculatedOn().equals(GtnConstants.RESIDENT_COUNTY)) {
											String resCounty = gtnData.getResLocationCode().substring(3);
                							resCounty = resCounty.substring(0, resCounty.indexOf(ApplicationConstants.HYPHEN));
											
                							if (!resCounty.equalsIgnoreCase(county)) {
                								hours = BigDecimal.ZERO;
    		                    				taxable = BigDecimal.ZERO;
                							}
										} 
									} else {
										hours = BigDecimal.ZERO;
	                    				taxable = BigDecimal.ZERO;
									}
								} else if (gtnNonSymmetryTaxData.getCalculatedOn().startsWith(GtnConstants.CALC_ON_N)) {
									// TODO : verify with existing
									hours = BigDecimal.ZERO;
                    				taxable = BigDecimal.ZERO;
								}
							}
						}
					}
					
					if (gtnNonSymmetryTaxData.getTaxType().equals(GtnConstants.TAX_CODE_CA_FIT) && (gtnData.isExemptW4Cfwt())) {
						hours = BigDecimal.ZERO;
        				taxable = BigDecimal.ZERO;
					}
					
					//Finally if there's any Taxable amount, calculate taxes and apply any wage base
					
					if (taxable.compareTo(BigDecimal.ZERO) > 0) {
						calculatedOn = getCalculatedOnAmount(gtnData, gtnNonSymmetryTaxData, taxable);
						
						if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
							calculateBy = GtnConstants.STR_HOURS;
							calculatedOn = calculatedOn.compareTo(taxable) == 0 ? hours : BigDecimal.ZERO; 		 //Substitute Hours for calculation : Wage Base reached
							
						} else if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.PAY_RATE_PERCENT)) {
							// Percent
							if (taxRate.compareTo(BigDecimal.ZERO) != 0) {
								tax = calculatedOn.multiply(gtnNonSymmetryTaxData.getTaxRate().divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP));
								calcPercent = gtnNonSymmetryTaxData.getTaxRate();
							} else {
								tax = BigDecimal.ZERO;
								calcPercent = BigDecimal.ZERO;
							}
							
						} else if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.PAY_RATE_FLAT)) {
							// flat
							tax = calculatedOn.compareTo(BigDecimal.ZERO) > 0 ? gtnNonSymmetryTaxData.getTaxRate() : BigDecimal.ZERO;
							calcPercent = BigDecimal.ZERO;
							calculateBy = GtnConstants.PAY_RATE_FLAT;
							calcPercent = gtnNonSymmetryTaxData.getTaxRate();
						} else {
							// Per Hour
							tax = (calculatedOn.multiply(gtnNonSymmetryTaxData.getTaxRate())).setScale(2, RoundingMode.HALF_UP);
							calcPercent = BigDecimal.ZERO;
							calculateBy = GtnConstants.STR_HOURS;
							calcPercent = gtnNonSymmetryTaxData.getTaxRate();
						}
						
						if ((gtnNonSymmetryTaxData.getTaxTypeIdToReplace() == null || gtnNonSymmetryTaxData.getTaxTypeIdToReplace() < 1) && gtnNonSymmetryTaxData.getIsReplaceOtherLocalTax() == 0) {
							if (gtnData.getIsCombineTaxesForEmployee() == 0) {
								//addTaxes(gtnData, gtnNonSymmetryTaxData.getTaxType(), geoCode, taxable, calculatedOn, tax, gtnNonSymmetryTaxData.getTaxDescription(), calcPercent, calculateBy);
							} else {
								GtnCalculatedTaxData calculatedTax = new GtnCalculatedTaxData();
								calculatedTax.setTaxId(gtnNonSymmetryTaxData.getTaxType());
								calculatedTax.setTaxGeoCode(geoCode);
								calculatedTax.setTaxGrossWages(taxable);
								calculatedTax.setTaxGrossSubjectWages(taxable);
								calculatedTax.setTaxSubjectWages(calculatedOn);
								calculatedTax.setTaxAmount(tax);
								calculatedTax.setTaxDescription(gtnNonSymmetryTaxData.getTaxDescription());
								calculatedTax.setTaxPercentage(calcPercent);
								calculatedTax.setCalcBy(calculateBy);
								calculatedTax.setTaxPayType("");
								gtnData.getCalculatedTaxList().add(calculatedTax);
							}
						} else {
							boolean taxFound = false;
							
							List<GtnCalculatedTaxData> calculatedTaxList = gtnData.getCalculatedTaxList();
							
							if (calculatedTaxList != null && !calculatedTaxList.isEmpty()) {
								//locate symmetry calculated tax and replace
								
								for (GtnCalculatedTaxData calculatedTax : calculatedTaxList) {
									if (gtnNonSymmetryTaxData.getReplaceTaxType() != null
											&& calculatedTax.getTaxId().equals(gtnNonSymmetryTaxData.getReplaceTaxType())
											&& gtnNonSymmetryTaxData.getIsReplaceOtherLocalTax() == 0
											&& (GtnConstants.PAY_TYPE_SUP.equals(calculatedTax.getTaxPayType()) 
													|| gtnNonSymmetryTaxData.getState().equalsIgnoreCase(GtnConstants.STATE_PR))) {
										
										if (gtnData.getSutaStateCode().compareTo(GtnConstants.STR_ZERO) > 0 && gtnData.getSutaStateCode().equals(state)
												&& (gtnNonSymmetryTaxData.getTaxType().contains("-SDI-")
								                 		|| gtnNonSymmetryTaxData.getTaxType().equals("32-000-0000-ER_POP-003")
								                 		|| gtnNonSymmetryTaxData.getTaxType().contains("-ER_CAT-")
								              			|| gtnNonSymmetryTaxData.getTaxType().contains("-ER_SDI-")
								              			|| gtnNonSymmetryTaxData.getTaxType().contains("-ER_TDI-")
								              			|| gtnNonSymmetryTaxData.getTaxType().contains("-FLI-")
								              			|| gtnNonSymmetryTaxData.getTaxType().contains("-SUI-")
								            			|| gtnNonSymmetryTaxData.getTaxType().contains("-ER_SUTA-")
								            			|| gtnNonSymmetryTaxData.getTaxType().contains("-ER_SUTA_SC"))) {
											
											calculatedTax.setTaxGrossWages(taxable);
											calculatedTax.setTaxGrossSubjectWages(taxable);
											calculatedTax.setTaxSubjectWages(calculatedOn);
										}
										
										calculatedTax.setTaxId(gtnNonSymmetryTaxData.getTaxType());
										calculatedTax.setTaxAmount(tax);
										
										if (tax.compareTo(BigDecimal.ZERO) > 0) {
											//Only set if Taxes not being zeroed out
			    							taxFound = true;
										}
									} else if (gtnNonSymmetryTaxData.getIsReplaceOtherLocalTax() == 1) {
										String nsStr = "X";
										String taxStr = "Y";
										int pos = -1;
										
										if (!gtnNonSymmetryTaxData.getTaxType().substring(0, 2).equals(GtnConstants.STR_ZERO)
												&& gtnNonSymmetryTaxData.getTaxType().substring(0, 2).equals(gtnData.getTaxType().substring(0, 2))
												&& !calculatedTax.getTaxId().substring(3, 11).equals("000-0000")
												&& calculatedTax.getTaxId().contains("-EIT-")
												&& ((gtnNonSymmetryTaxData.getTaxType().contains("-ER_")
														&& calculatedTax.getTaxId().contains("-ER_"))
														|| (!gtnNonSymmetryTaxData.getTaxType().contains("-ER_") && !calculatedTax.getTaxId().contains("-ER_")))) {
											
											if (gtnNonSymmetryTaxData.getCalculatedOn().equals(GtnConstants.RESIDENT_LOCATION) || gtnNonSymmetryTaxData.getCalculatedOn().equals("NL")) {
												taxStr = "X";
											} else if (gtnNonSymmetryTaxData.getCalculatedOn().equals(GtnConstants.RESIDENT_CITY) || gtnNonSymmetryTaxData.getCalculatedOn().equals("NC")) {
												if (gtnData.getTaxDescription().contains(gtnNonSymmetryTaxData.getCity())) {
													 nsStr = "MATCH";
			    	    							  taxStr = "MATCH";
												}
											} else if (gtnNonSymmetryTaxData.getCalculatedOn().equals(GtnConstants.RESIDENT_COUNTY) || gtnNonSymmetryTaxData.getCalculatedOn().equals("NO")) {
												
												String resStr = gtnData.getResLocationCode().substring(3);
												pos = resStr.indexOf(ApplicationConstants.HYPHEN);
												if (pos > 0) {
													resStr = resStr.substring(0, pos); // Res County Code
												}
												nsStr = gtnNonSymmetryTaxData.getTaxType().substring(3);
												pos = nsStr.indexOf(ApplicationConstants.HYPHEN);
												if (pos > 0) {
													nsStr = nsStr.substring(0, pos); // Non  Symmetry Tax  County Code
												}
												taxStr = calculatedTax.getTaxId().substring(3);
												pos = taxStr.indexOf(ApplicationConstants.HYPHEN);
												if (pos > 0) {
													taxStr = taxStr.substring(0, pos); // Calculated Tax County Code
												}
												if ((gtnNonSymmetryTaxData.getCalculatedOn().equals(GtnConstants.RESIDENT_COUNTY) && !nsStr.equals(resStr))
														|| (gtnNonSymmetryTaxData.getCalculatedOn().equals("NO") && nsStr.equals(resStr))) {
													nsStr = "X";
												}
											}
										}
										
										 if (nsStr.equalsIgnoreCase(taxStr) 
												 && ((!gtnNonSymmetryTaxData.getTaxType().contains("-ER_") && !calculatedTax.getTaxId().contains("-ER_"))
						    					    || (gtnNonSymmetryTaxData.getTaxType().contains("-ER_") && calculatedTax.getTaxId().contains("-ER_")))) {
											 	//Zero other Local Tax
											 calculatedTax.setTaxGrossWages(BigDecimal.ZERO);
											 calculatedTax.setTaxSubjectWages(BigDecimal.ZERO);
											 calculatedTax.setTaxGrossSubjectWages(BigDecimal.ZERO);
											 calculatedTax.setTaxAmount(BigDecimal.ZERO);
											 calculatedTax.setTaxPercentage(BigDecimal.ZERO);
										 }
									}
								}
								
							}
							
							if (!taxFound && tax.compareTo(BigDecimal.ZERO) > 0) {
								if (gtnData.getIsCombineTaxesForEmployee() == 1) {
									//addTaxes(gtnData, gtnNonSymmetryTaxData.getTaxType(), geoCode, taxable, calculatedOn, tax, gtnNonSymmetryTaxData.getTaxDescription(), calcPercent, calculateBy);
								} else {

									GtnCalculatedTaxData calculatedTax = new GtnCalculatedTaxData();
									calculatedTax.setTaxId(gtnNonSymmetryTaxData.getTaxType());
									calculatedTax.setTaxGeoCode(geoCode);
									calculatedTax.setTaxGrossWages(taxable);
									calculatedTax.setTaxGrossSubjectWages(taxable);
									calculatedTax.setTaxSubjectWages(calculatedOn);
									calculatedTax.setTaxAmount(tax);
									calculatedTax.setTaxDescription(gtnNonSymmetryTaxData.getTaxDescription());
									calculatedTax.setTaxPercentage(calcPercent);
									calculatedTax.setCalcBy(calculateBy);
									gtnData.getCalculatedTaxList().add(calculatedTax);
								}
							}
						}
						
						if (!gtnNonSymmetryTaxData.getCountry().equals(GtnConstants.CNTRY_US) && !gtnNonSymmetryTaxData.getCountry().equals(GtnConstants.CNTRY_USA) && gtnNonSymmetryTaxData.getIsCreditFWT() == 1) {
							//locate symmetry calculated FWT and give credit for calculated non Symmetry tax
							List<GtnCalculatedTaxData> calculatedTaxList = gtnData.getCalculatedTaxList();
							
							if (calculatedTaxList != null && !calculatedTaxList.isEmpty()) {
								//locate symmetry calculated tax and replace
								for (GtnCalculatedTaxData calculatedTax : calculatedTaxList) {
									if (GtnConstants.TAX_CODE_FIT.equals(calculatedTax.getTaxId()) && !GtnConstants.PAY_TYPE_SUP.equals(calculatedTax.getTaxPayType())) {
										if (tax.compareTo(calculatedTax.getTaxAmount()) >= 0) {
											calculatedTax.setTaxAmount(BigDecimal.ZERO);
										} else {
											calculatedTax.setTaxAmount(calculatedTax.getTaxAmount().subtract(tax));
										}
									}
								}
							}

						}
					}
				}
			}
		}
	}

/*	private void addTaxes(GtnGrossData gtnData, String taxType, String geoCode, BigDecimal taxable, BigDecimal calculatedOn, BigDecimal tax, String taxDescription, BigDecimal calcPercent, String calculateBy) {
		
		if (taxType.equals(gtnData.getTaxType()) && gtnData.getTaxGeoCode().equals(geoCode) && gtnData.getPayType().equals(ApplicationConstants.EMPTY_STRING)) {
			gtnData.setTaxGrossWages(gtnData.getTaxGrossWages().add(taxable));
			gtnData.setTaxGrossSubjectWages(gtnData.getTaxGrossSubjectWages().add(taxable));
			gtnData.setTaxSubjectWages(gtnData.getTaxSubjectWages().add(calculatedOn));
			gtnData.setTaxAmount(gtnData.getTaxAmount().add(tax));
			gtnData.setTaxPercentage(calcPercent);
		}
	}*/

	private BigDecimal getCalculatedOnAmount(GtnGrossData gtnData, GtnNonSymmetryTaxDataDto gtnNonSymmetryTaxData, BigDecimal calcOn) {
		logger.info("GtnEorTaxServiceImpl -> getCalculatedOnAmount");
		
		if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_DAY)) {
			
			if (gtnNonSymmetryTaxData.getWageBaseDay().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseDay().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseDay();
			}
			calcOn = getCalculatedOnMTD(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQTD(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYTD(gtnData, gtnNonSymmetryTaxData, calcOn);
			
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_WEEKLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumWeek().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageMinimumWeek().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			} 
			if (gtnNonSymmetryTaxData.getWageBaseWeek().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseWeek().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseWeek();
			}
			calcOn = getCalculatedOnMTD(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQTD(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYTD(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_BIWEEKLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumByWeekly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageMinimumByWeekly().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			if (gtnNonSymmetryTaxData.getWageBaseByWeekly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseByWeekly().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseByWeekly();
			}
			calcOn = getCalculatedOnMTD(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQTD(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYTD(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_SEMI_MONTHLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumSemiMonthly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageMinimumSemiMonthly().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			if (gtnNonSymmetryTaxData.getWageBaseSemiMonthly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseSemiMonthly().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseSemiMonthly();
			}
			calcOn = getCalculatedOnMTD(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQTD(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYTD(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_MONTHLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumMonthly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageMinimumMonthly().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			calcOn = getCalculatedOnMTD(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQTD(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYTD(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_QUERTERLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumQuarterly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageMinimumQuarterly().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			if (gtnNonSymmetryTaxData.getWageBaseQuarterly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseQuarterly().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseQuarterly();
			}
			calcOn = getCalculatedOnQTD(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYTD(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_SEMI_ANNUALLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumSemiAnnual().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageMinimumSemiAnnual().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			if (gtnNonSymmetryTaxData.getWageBaseSemiAnnual().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseSemiAnnual().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseSemiAnnual();
			}
			calcOn = getCalculatedOnYTD(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else {
			if (gtnNonSymmetryTaxData.getWageMinimumAnnual().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageMinimumAnnual().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			calcOn = getCalculatedOnYTD(gtnData, gtnNonSymmetryTaxData, calcOn);
		}
		return calcOn;
	}

	private BigDecimal getCalculatedOnYTD(GtnGrossData gtnData, GtnNonSymmetryTaxDataDto gtnNonSymmetryTaxData, BigDecimal calcOn) {
		
		if (gtnNonSymmetryTaxData.getWageBaseAnnual().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseAnnual().compareTo(calcOn.add(getYtdCalculatedOn(gtnNonSymmetryTaxData.getTaxType(), gtnData))) > 0) {
			if (gtnNonSymmetryTaxData.getWageBaseAnnual().compareTo(getYtdCalculatedOn(gtnNonSymmetryTaxData.getTaxType(), gtnData)) <= 0) {
				calcOn = BigDecimal.ZERO;
			} else {
				calcOn = gtnNonSymmetryTaxData.getWageBaseAnnual().subtract(getYtdCalculatedOn(gtnNonSymmetryTaxData.getTaxType(), gtnData));
				if (calcOn.compareTo(BigDecimal.ZERO) < 0) {
					calcOn = BigDecimal.ZERO;
				}
			}
		}
		return calcOn;
	}

	private BigDecimal getCalculatedOnQTD(GtnGrossData gtnData, GtnNonSymmetryTaxDataDto gtnNonSymmetryTaxData, BigDecimal calcOn) {

		BigDecimal qtd = gtnData.getQtdTaxCode().compareTo(gtnNonSymmetryTaxData.getTaxType()) > 0 ? gtnData.getQtdCalculatedOn() : BigDecimal.ZERO;
		
		if (gtnNonSymmetryTaxData.getWageBaseQuarterly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseQuarterly().compareTo(calcOn.add(qtd)) < 0) {
			if (gtnNonSymmetryTaxData.getWageBaseQuarterly().compareTo(qtd) <= 0) {
				calcOn = BigDecimal.ZERO;
			} else {
				calcOn = gtnNonSymmetryTaxData.getWageBaseQuarterly().subtract(qtd);
			}
		}  
		return calcOn;
	}
	
	private BigDecimal getCalculatedOnMTD(GtnGrossData gtnData, GtnNonSymmetryTaxDataDto gtnNonSymmetryTaxData, BigDecimal calcOn) {
		
		
		BigDecimal mtd = gtnData.getMtdTaxCode().compareTo(gtnNonSymmetryTaxData.getTaxType()) > 0 ? gtnData.getMtdCalculatedOn() : BigDecimal.ZERO;
		
		if (gtnNonSymmetryTaxData.getWageBaseMonthly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseMonthly().compareTo(calcOn.add(mtd)) < 0) {

			if (gtnNonSymmetryTaxData.getWageBaseMonthly().compareTo(mtd) <= 0) {
				calcOn = BigDecimal.ZERO;
			}
			else {
				calcOn = gtnNonSymmetryTaxData.getWageBaseMonthly().subtract(mtd);
			}
		}
		return calcOn;
	}

	private BigDecimal getYtdCalculatedOn(String taxType, GtnGrossData gtnData) {
		
		BigDecimal ytd = BigDecimal.ZERO;
		
		if (taxType.substring(0, 2).equals(GtnConstants.STR_ZERO)) {
			if (taxType.equals(GtnConstants.TAX_CODE_FIT)) {
				return gtnData.getYtdErFutaCalculatedOn();
			} else if (taxType.equals(GtnConstants.TAX_CODE_FUTA)) {
				gtnData.getYtdErFutaCalculatedOn();
			} else if (taxType.equals(GtnConstants.TAX_CODE_FUTA_SUPP)) {
				return gtnData.getYtdErFutaSupCalculatedOn(); 
			} else if (taxType.contains(GtnConstants.STR_ZERO)) {
				if (taxType.equals(GtnConstants.TAX_CODE_FICA)) {
					return gtnData.getYtdFicaCalculatedOn();
				} else {
					return gtnData.getYtdErFicaCalculatedOn();
				}
			} else if (taxType.contains(GtnConstants.STR_MEDI)) {
				if (taxType.equals(GtnConstants.TAX_CODE_MEDICARE)) {
					return gtnData.getYtdMediCalculatedOn();
				} else if (taxType.equals(GtnConstants.TAX_CODE_MEDICARE2)) {
					return gtnData.getYtdMedi2CalculatedOn();
				} else {
					return gtnData.getYtdErMediCalculatedOn();
				}
			}
		} else if (gtnData.getYtdTaxCode().compareTo(taxType) == 0 && gtnData.getYtdTaxableSupplemental().compareTo(BigDecimal.ZERO) == 0) {
			return gtnData.getYtdCalculatedOn();
		}
		return ytd;
	}


	private BigDecimal findCityHours(String state, String county, String city, String workCity, String locationCode, BigDecimal workedHours) {
		BigDecimal hours = BigDecimal.ZERO;
		
		if (locationCode.substring(0, 2).compareTo(state) == 0 && (locationCode.substring(3, 6).compareTo(county) == 0 || county.compareTo("000") == 0) && workCity.equalsIgnoreCase(city)) {
			hours = hours.add(workedHours);
		}
		return hours;
	}

	private void setERSUISCTrue(String taxType) {
		//----------
		int scInd = Integer.parseInt(taxType.substring(taxType.lastIndexOf(ApplicationConstants.HYPHEN)) + 1);
		isERSUISCSet[scInd] = true;
	}

	private boolean isERSUISCSet(String taxType) {
		//----------
		boolean rc = false;
		int scInd = Integer.parseInt(taxType.substring(taxType.lastIndexOf(ApplicationConstants.HYPHEN)) + 1);
		
		if (isERSUISCSet[scInd]) {
			rc = true;
		}
		return rc;
	}

	public void addWages(GtnGrossData gtnData, TaxableGrossDto grossRow, int jeddId) {
		
		if (gtnData.getLocationGrossDetails() != null && !gtnData.getLocationGrossDetails().isEmpty()) {
			// Check for Same geocode
			for (GtnGrossDataDetail grossDetail : gtnData.getLocationGrossDetails()) {
				
				if (grossDetail.getLocationCode().equals(grossRow.getWorkGeoCode())) {
					if (grossDetail.getCountry().equals(grossRow.getWorkCountry())) {
						grossDetail.setJeddId(jeddId);
						grossDetail.setMunicipalityCode(grossRow.getWorkMunicipalityCode());
						grossDetail.setSchoolDistrictCode(grossRow.getWorkSchoolDistrictCode());
						grossDetail.setTransitCode(grossRow.getWorkTransitDistrictCode());
						grossDetail.setCountry(grossRow.getWorkCountry());
					}
					
					if (grossDetail.getIsSupplementalPay() == grossRow.getIsSupplementalPay()) {
						
						grossDetail.setWages(grossDetail.getWages().add(grossRow.getSumTaxableAmount()));
						grossDetail.setHours(grossDetail.getHours().add(grossRow.getSumActualWorkHours()));
						
						if ("CA".equalsIgnoreCase(grossRow.getWorkCountry()) || "CAN".equalsIgnoreCase(grossRow.getWorkCountry())) {
							gtnData.setCanadaFedWages(gtnData.getCanadaFedWages().add(grossRow.getSumTaxableAmount()));
						}
						
						return;
					}
				}
			}
		}
		
		// New GeoCode
		GtnGrossDataDetail grossDetail = new GtnGrossDataDetail();
		
		if ("CA".equalsIgnoreCase(grossRow.getWorkCountry()) || "CAN".equalsIgnoreCase(grossRow.getWorkCountry())) {
			gtnData.setCanadaFedWages(gtnData.getCanadaFedWages().add(grossRow.getSumTaxableAmount()));
		}
		
		grossDetail.setJeddId(jeddId);
		grossDetail.setMunicipalityCode(grossRow.getWorkMunicipalityCode());
		grossDetail.setSchoolDistrictCode(grossRow.getWorkSchoolDistrictCode());
		grossDetail.setTransitCode(grossRow.getWorkTransitDistrictCode());
		
		grossDetail.setCountry(grossRow.getWorkCountry());
		grossDetail.setLocationId(grossRow.getLocationId());
		grossDetail.setLocationCode(grossRow.getWorkGeoCode());
		grossDetail.setWorkCity(grossRow.getWorkCity());
		grossDetail.setWorkState(grossRow.getWorkState());
		
		grossDetail.setWages(grossRow.getSumTaxableAmount());
		grossDetail.setHours(grossRow.getSumActualWorkHours());
		grossDetail.setIsSupplementalPay(grossRow.getIsSupplementalPay());
		
		gtnData.getLocationGrossDetails().add(grossDetail);
			

	}
	
	// Update total for fed and state from each location
	private void updateFederalandStateWages(GtnGrossData gtnData) {
		List<GtnGrossDataDetail> grossDetails = gtnData.getLocationGrossDetails();
		if (grossDetails != null && !grossDetails.isEmpty()) {
			for (GtnGrossDataDetail gtnGrossDataDetail : grossDetails) {
				if (gtnGrossDataDetail.getIsSupplementalPay() == 0) {
					// Reg pay gross
					gtnData.setFedWages(gtnData.getFedWages().add(gtnGrossDataDetail.getWages()));
					gtnData.setFedHours(gtnData.getFedHours().add(gtnGrossDataDetail.getHours()));

					addWagesToState(gtnData, gtnGrossDataDetail);
					
				} else {
					// Supplemental pay gross
					gtnData.setFedSupplementalWages(gtnData.getFedSupplementalWages().add(gtnGrossDataDetail.getWages()));
					addWagesToStateSupplemental(gtnData, gtnGrossDataDetail);
				}
			}
		}
	}
	
	
	private void addWagesToState(GtnGrossData gtnData, GtnGrossDataDetail grossDetail) {
		List<GtnStateGrossDataDetails> stateGrossDetails  = gtnData.getStateGrossDetails();
		
		// Check for existing state
		for (GtnStateGrossDataDetails stateGross : stateGrossDetails) {
			if (stateGross.getStateCode().equals(grossDetail.getLocationCode().substring(0, 2))) {
				stateGross.setStateWages(stateGross.getStateWages().add(grossDetail.getWages()));
				stateGross.setStateHours(stateGross.getStateHours().add(grossDetail.getHours()));
				return;
			}
		}
		
		// New State
		GtnStateGrossDataDetails stateGross = new GtnStateGrossDataDetails();
		stateGross.setStateCalculationMethod(CalcMethod.ANNUALIZED);
		stateGross.setStateCode(grossDetail.getLocationCode().substring(0, 2));
		stateGross.setStateWages(grossDetail.getWages());
		stateGross.setStateHours(grossDetail.getHours());
		stateGrossDetails.add(stateGross);
	}
	
	private void addWagesToStateSupplemental(GtnGrossData gtnData, GtnGrossDataDetail grossDetail) {
		
		List<GtnStateGrossDataDetails> stateSuppGrossDetails  = gtnData.getStateSuppGrossDetails();
		
		// Check for existing state
		for (GtnStateGrossDataDetails stateSuppGross : stateSuppGrossDetails) {
			if (stateSuppGross.getStateCode().equals(grossDetail.getLocationCode().substring(0, 2))) {
				stateSuppGross.setStateWages(stateSuppGross.getStateWages().add(grossDetail.getWages()));
				stateSuppGross.setStateHours(stateSuppGross.getStateHours().add(grossDetail.getHours()));
				return;
			}
		}
		
		// New State
		GtnStateGrossDataDetails stateSuppGross = new GtnStateGrossDataDetails();
		
		stateSuppGross.setStateCode(grossDetail.getLocationCode().substring(0, 2));
		stateSuppGross.setStateWages(grossDetail.getWages());
		stateSuppGross.setStateHours(grossDetail.getHours());
		
		if (!stateSuppGross.getStateCode().equals("13") // //Georgia  
				&& !stateSuppGross.getStateCode().equals("54")  //West Virginia 
				&& !stateSuppGross.getStateCode().equals("55")) { //Wisconsin
			stateSuppGross.setStateCalculationMethod(CalcMethod.FLAT);
		} else {
			stateSuppGross.setStateCalculationMethod(CalcMethod.CURRENTAGGREGATION);
		}
		stateSuppGrossDetails.add(stateSuppGross);
	}
	
	private String getStateByCode(String stateCode) {
		switch (stateCode) {
			case "01":
				return "AL";
			case "02":
				return "AK";
			case "03":
				return "AZ";
				
			case "42":
				return "PA";
			default:
				return null;
		}
	}

	public void setSymmetryTaxCalculationService(SymmetryTaxCalculationService symmetryTaxCalculationService) {
		this.symmetryTaxCalculationService = symmetryTaxCalculationService;
	}
}
