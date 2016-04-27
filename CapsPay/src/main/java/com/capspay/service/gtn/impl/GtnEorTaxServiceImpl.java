package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;
import java.util.TreeMap;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dto.gtn.GtnFcrData;
import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.dto.gtn.GtnGrossDataDetail;
import com.capspay.dto.gtn.GtnNonSymmetryTaxDataDto;
import com.capspay.dto.gtn.GtnStateGrossDataDetails;
import com.capspay.dto.gtn.StateTranslationData;
import com.capspay.dto.gtn.TaxableGrossDto;
import com.capspay.model.eor.EorTax;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnEorTaxService;
import com.capspay.service.symmetry.SymmetryTaxCalculationService;
import com.capspay.utils.ApplicationConstants;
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
	
	
	int lastTaxPerPayCard = -1;
	
	@Override
	public void processEmployees(Long invoiceGroupId, String payDate) throws Exception {
		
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
				
				
				// TODO:
				
				grossRow.setEorId(1);
				
				Integer previousEorEmployeeId = grossRow.getEorEmployeeId();
				gtnData.setInvoiceGroupId(invoiceGroupId);
				gtnData.setPayDate(payDate);
				
				gtnData.setEorId(grossRow.getEorId());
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
							calculateNonSymmetryTaxes(gtnData);
							saveOrUpdateTaxes(gtnData);
							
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
					
					String savedWorkState = "";
					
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
								&& prevPayPeriod == grossRow.getPayPeriod() && prevWorkPeriod == grossRow.getWorkPeriod()) {
							
							gtnData.setPayPeriod(grossRow.getPayPeriod());
							gtnData.setPayMonth(grossRow.getPayMonth());
							gtnData.setPayQuarter(grossRow.getPayQuarter());
							
							gtnData.setWorkPeriod(grossRow.getWorkPeriod());
							gtnData.setWorkMonth(grossRow.getWorkMonth());
							gtnData.setWorkQuarter(grossRow.getWorkQuarter());
							
							if (!savedWorkState.equals(grossRow.getWorkState()) && !gtnData.getResState().equals(grossRow.getWorkState())) {
								//Load State W-4 Info, if required
								gtnCalculationService.loadStateW4Info(gtnData, grossRow.getWorkState());
	            				savedWorkState = grossRow.getWorkState();
							}
							
							gtnData.setTimecardHeaderId(grossRow.getTimecardHeaderId());
							gtnData.setWcCode(grossRow.getWcCode());
							
							// Load current period for employee
							gtnCalculationService.loadEorEmployeeCurrentPeriodList(gtnData);
						
							if (!grossRow.getWorkCountry().equalsIgnoreCase("USA") && !grossRow.getWorkCountry().equalsIgnoreCase("US")) {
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
						
						symmetryTaxCalculationService.calculateTaxes(gtnData, false);
						
						gtnData = null;
					}
				}
			}
		}
		
	}
	
	
	
	
	private void saveOrUpdateTaxes(GtnGrossData gtnData) {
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
				taxData.setCountry("US");
			} else {
				taxData.setCountry(gtnData.getTaxType().substring(12, 14));
			}
			taxData.setAmount(gtnData.getTaxAmount());
			
			if (gtnData.getTaxType().contains("-SIT-") && gtnData.getTaxGeoCode().substring(0, 2).equals(gtnData.getResStateCode())) {
				BigDecimal wages = stateNonResWageReporting(gtnData.getResStateCode(), gtnData.getTaxGrossSubjectWages());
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
			
			if (gtnData.getTaxType().substring(3, 11).equals("000-0000") || gtnData.getTaxAmount().compareTo(new BigDecimal("0.00")) != 0 || gtnData.getTaxGrossSubjectWages().compareTo(new BigDecimal("0.00")) != 0) {
				if (gtnData.getTaxType().contains("-SIT-") || stateHasSWT(gtnData.getTaxType().substring(0, 2))) {
					gtnCalculationDao.saveOrUpdateEorTaxes(taxData);
				}
			}
		}
	}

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
			
			if (getSupplementalRate(gtnData.getTaxType().substring(0, 2)).compareTo(new BigDecimal("0.00")) >= 0) {
				taxRate = getSupplementalRate(gtnData.getTaxType().substring(0, 2)).multiply(new BigDecimal("100"));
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



	private BigDecimal getSupplementalRate(String stateCode) {
		BigDecimal rate = new BigDecimal("-1.00");
		// TODO
		return rate;
	}




	private BigDecimal stateNonResWageReporting(String resStateCode, BigDecimal taxGrossSubjectWages) {
		// TODO
		return taxGrossSubjectWages;
	}




	private void calculateNonSymmetryTaxes(GtnGrossData gtnData) {
		// Load Non Symmetry tax
		List<GtnNonSymmetryTaxDataDto> eorNonSymmetryTaxList = gtnCalculationDao.getNonSymmetryTaxList(gtnData.getInvoiceGroupId(), gtnData.getPayDate(), GtnConstants.EOR);
		
		
		if (eorNonSymmetryTaxList != null && !eorNonSymmetryTaxList.isEmpty()) {
			for (GtnNonSymmetryTaxDataDto gtnNonSymmetryTaxData : eorNonSymmetryTaxList) {
				
				if (((gtnNonSymmetryTaxData.getEmployeeTypeId() == -1 && gtnNonSymmetryTaxData.getIsAllEmployeeTypesExceptCorp() == 1) || (gtnNonSymmetryTaxData.getEmployeeTypeId() == gtnData.getEmployeeTypeId()) 
						|| (gtnNonSymmetryTaxData.getIsAllEmployeeTypesExceptCorp() == 0 && gtnNonSymmetryTaxData.getEmployeeTypeId().equals(GtnConstants.EMPLOYEE_CORP)))
						&& (gtnNonSymmetryTaxData.getWcCode() == null || gtnNonSymmetryTaxData.getWcCode().compareTo(ApplicationConstants.EMPTY_SPACE) <= 0 || gtnNonSymmetryTaxData.getWcCode().equalsIgnoreCase(gtnData.getWcCode()))
						&& (gtnNonSymmetryTaxData.getExcludeWcCode() == null || gtnNonSymmetryTaxData.getExcludeWcCode().compareTo(ApplicationConstants.EMPTY_SPACE) <= 0 || !gtnNonSymmetryTaxData.getExcludeWcCode().equalsIgnoreCase(gtnData.getWcCode()))) {
					
					//lookup wages for country / state / location
					String geoCode = gtnNonSymmetryTaxData.getStateCode() + "-000-0000";
					String state = gtnNonSymmetryTaxData.getStateCode();
					String county = "000";
					String feature = "0000";
					String city = ApplicationConstants.EMPTY_STRING;
					Integer locationId = -1;
					String municipalityCode = "";
					String schoolDistrictCode = "";
					String transitCode = "";
					String locLocalTaxCode = "";
					
					BigDecimal tax = BigDecimal.ZERO;
					BigDecimal calcOn = BigDecimal.ZERO;
					BigDecimal taxable = BigDecimal.ZERO;
					BigDecimal hours = BigDecimal.ZERO;
					BigDecimal calcPercent = BigDecimal.ZERO;
					BigDecimal taxRate = gtnNonSymmetryTaxData.getTaxRate();
					String calculateBy = "%";
					
					
					if (!gtnNonSymmetryTaxData.getCountry().equals("US") && !gtnNonSymmetryTaxData.getCountry().equals("USA")) {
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
							municipalityCode = "";
						} else if (gtnNonSymmetryTaxData.getLocationLevel() == 5) {
							schoolDistrictCode = "";
						} else if (gtnNonSymmetryTaxData.getLocationLevel() == 6) {
							transitCode = "";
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
					} else if (gtnNonSymmetryTaxData.getCountry().equals("US") || gtnNonSymmetryTaxData.getCountry().equals("USA")) {
						// TODO 
					}
				}
			}
		}
	}

	private void addWages(GtnGrossData gtnData, TaxableGrossDto grossRow, int jeddId) {
		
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




	public void setSymmetryTaxCalculationService(SymmetryTaxCalculationService symmetryTaxCalculationService) {
		this.symmetryTaxCalculationService = symmetryTaxCalculationService;
	}
}
