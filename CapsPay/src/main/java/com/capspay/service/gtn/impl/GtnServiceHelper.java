package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.capspay.dto.gtn.GtnCalculatedTaxData;
import com.capspay.dto.gtn.GtnFcrData;
import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.dto.gtn.GtnGrossDataDetail;
import com.capspay.dto.gtn.GtnGrossYtdData;
import com.capspay.dto.gtn.GtnNonSymmetryTaxDataDto;
import com.capspay.dto.gtn.GtnStateGrossDataDetails;
import com.capspay.dto.gtn.TaxableGrossDto;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.GtnConstants;
import com.symmetry.ste.CalcMethod;


public class GtnServiceHelper {

	private static final Logger logger = LoggerFactory.getLogger(GtnServiceHelper.class);
	
	public static void addWages(GtnGrossData gtnData, TaxableGrossDto grossRow, int jeddId) {
		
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
	public static void updateFederalandStateWages(GtnGrossData gtnData) {
		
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
	
	private static void addWagesToState(GtnGrossData gtnData, GtnGrossDataDetail grossDetail) {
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
	
	private static void addWagesToStateSupplemental(GtnGrossData gtnData, GtnGrossDataDetail grossDetail) {
		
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
	
	public static String getStateByCode(String stateCode) {
		switch (stateCode) {
			case "01":
				return "AL";
			case "02":
				return "AK";
			case "03":
				return "AZ";
			case "04":
				return "AZ";
			case "05":
				return "AZ";
			case "06":
				return "CA";
			case "42":
				return "PA";
			default:
				return null;
		}
	}
	
	public static boolean stateHasSwt(String stateCode) {
		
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
	
	public static void calculateNonSymmetryTaxes(GtnGrossData gtnData) {
		
		boolean isEESDISet = false;
		boolean isERSDISet = false;
		boolean isERCATSet = false;
		boolean isEEFLISet = false;
		boolean isEESUISet = false;
		boolean isERSUISet = false;
		boolean isERNVMBTSet = false;
		
		Map<String, Boolean> isSuiSet = new HashMap<String, Boolean>();
		
		// Load Non Symmetry tax
		final List<GtnNonSymmetryTaxDataDto> nonSymmetryTaxList = gtnData.getNonSymmetryTaxes();
		
		if (nonSymmetryTaxList != null && !nonSymmetryTaxList.isEmpty()) {
			
			for (GtnNonSymmetryTaxDataDto gtnNonSymmetryTaxData : nonSymmetryTaxList) {
				
				if (((gtnNonSymmetryTaxData.getEmployeeTypeId() == -1 && gtnNonSymmetryTaxData.getIsAllEmployeeTypesExceptCorp() == 1) || (gtnNonSymmetryTaxData.getEmployeeTypeId() == gtnData.getEmployeeTypeId()) 
						|| (gtnNonSymmetryTaxData.getIsAllEmployeeTypesExceptCorp() == 0 && gtnNonSymmetryTaxData.getEmployeeTypeId().equals(GtnConstants.CORP_EMPLOYEE)))
						&& (gtnNonSymmetryTaxData.getWcCode() == null || gtnNonSymmetryTaxData.getWcCode().compareTo(ApplicationConstants.EMPTY_SPACE) <= 0 || gtnNonSymmetryTaxData.getWcCode().equalsIgnoreCase(gtnData.getWcCode()))
						&& (gtnNonSymmetryTaxData.getExcludeWcCode() == null || gtnNonSymmetryTaxData.getExcludeWcCode().compareTo(ApplicationConstants.EMPTY_SPACE) <= 0 || !gtnNonSymmetryTaxData.getExcludeWcCode().equalsIgnoreCase(gtnData.getWcCode()))) {
					
					//lookup wages for country / state / location
					String geoCode = gtnNonSymmetryTaxData.getStateCode() + "-000-0000";
					String state = gtnNonSymmetryTaxData.getStateCode();
					String county = GtnConstants.STR_3_ZERO;
					String feature = GtnConstants.STR_4_ZERO;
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
										((gtnNonSymmetryTaxData.getTaxType().contains("-SDI-") && !isEESDISet) || (gtnNonSymmetryTaxData.getTaxType().contains(GtnConstants.TAX_CODE_ER_POP) && !isERNVMBTSet) || 
												(gtnNonSymmetryTaxData.getTaxType().contains("-ER_CAT-") && !isERCATSet) || (gtnNonSymmetryTaxData.getTaxType().contains("-ER_SDI-") && !isERSDISet) ||
												(gtnNonSymmetryTaxData.getTaxType().contains("-ER_TDI-") && !isERSDISet) || (gtnNonSymmetryTaxData.getTaxType().contains("-FLI-") && !isEEFLISet) ||
												(gtnNonSymmetryTaxData.getTaxType().contains("-SUI-") && !isEESUISet) || (gtnNonSymmetryTaxData.getTaxType().contains("-ER_SUTA-") && !isERSUISet) ||
												(gtnNonSymmetryTaxData.getTaxType().contains("-ER_SUTA_SC") && !isSuiSet.containsKey(gtnNonSymmetryTaxData.getTaxType()))))) {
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
								} else if (gtnNonSymmetryTaxData.getTaxType().equals(GtnConstants.TAX_CODE_ER_POP)) {
									isERNVMBTSet = true;
								} else if (gtnNonSymmetryTaxData.getTaxType().contains("-ER_SUTA_SC")) {
									isSuiSet.put(gtnNonSymmetryTaxData.getTaxType(), true);
								} 
							} 
						} else {
							if (gtnData.getSutaStateCode().compareTo(GtnConstants.STR_ZERO) > 0 
									&& !gtnData.getSutaStateCode().equals(state) 
									&& (gtnNonSymmetryTaxData.getTaxType().contains("-SDI-")
											|| gtnNonSymmetryTaxData.getTaxType().contains(GtnConstants.TAX_CODE_ER_POP) 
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
								
								//State / Local wages  
								taxable = findLocationWages(locationId, gtnData.getLocationGrossDetails());
								
								if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									if (locationId == gtnData.getLocationId()) {
										//State / Local hours
										hours = findLocationHours(locationId, gtnData.getLocationGrossDetails());
										calculateBy = GtnConstants.STR_HOURS;
									}
								}
							} else if (city.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0) {
								//State / Local wages  
								taxable = findWages(state, county, feature, gtnData.getLocationGrossDetails());
								
								// Hours
								if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									hours = findHours(state, county, feature, gtnData.getLocationGrossDetails());
									calculateBy = GtnConstants.STR_HOURS;
								}
							} else {
								//State / Local wages  
                        		taxable = findCityWages(state, county, city, gtnData.getLocationGrossDetails());
								
								if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									hours = findCityHours(state, county, city, gtnData.getLocationGrossDetails());
									calculateBy = GtnConstants.STR_HOURS;
								}
							}
						}
						if (gtnData.getEmployeeType().equals(GtnConstants.CORP_EMPLOYEE)) { 
							// CORP
							if (state.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0 || state.equals(GtnConstants.STR_ZERO)) {
								//FWT
								if (!gtnData.getCitizenStatus().equals(GtnConstants.NON_CITIZEN)) {
									taxable = BigDecimal.ZERO;
								}
								// SWT
							} else if ((county.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0 || county.equals(GtnConstants.STR_3_ZERO)) 
									&& (feature.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0 || feature.equals(GtnConstants.STR_4_ZERO))) {
								
								//This will generate a "zero" row for Registered Corps as well as regular rows for Unregistered Corps
								if (gtnNonSymmetryTaxData.getTaxType().endsWith(GtnConstants.TAX_SIT_CORP_END) && !state.equals(GtnConstants.GEORGIA) && !state.equals(GtnConstants.MASSACHUSETTS) && !getStateUnregisteredCorp(state, gtnData.getStateUnregisteredCorps())) {
									//GA & MA Corps always have SWT
									taxable = BigDecimal.ZERO;
								}
							} else if (locationId > 0) {
								//Local wages  
								taxable = findLocationWages(locationId, gtnData.getLocationGrossDetails());
								
								if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									hours = findLocationHours(locationId, gtnData.getLocationGrossDetails());
									calculateBy = GtnConstants.STR_HOURS;
								}
								
							} else if (city.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0) {
								//State / Local wages  
								taxable = findWages(state, county, feature, gtnData.getLocationGrossDetails());
								//State / Local Hours  
								if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									hours = findHours(state, county, feature, gtnData.getLocationGrossDetails());
									calculateBy = GtnConstants.STR_HOURS;
								}
							} else if (city.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0) {
								//State / Local wages
								taxable = findCityWages(state, county, feature, gtnData.getLocationGrossDetails());
								
								if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									//State / Local Hours
									hours = findCityHours(state, county, feature, gtnData.getLocationGrossDetails());
									calculateBy = GtnConstants.STR_HOURS;
								}
							} /*else {
								if (gtnData.getLocationCode().substring(0, 2).compareTo(state) == 0 && (gtnData.getLocationCode().substring(3, 6).compareTo(county) == 0 || (county.compareTo(GtnConstants.STR_3_ZERO) == 0)) && gtnData.getWorkCity().equalsIgnoreCase(city)) {
									taxable = BigDecimal.ZERO.add(gtnData.getWages());
								} else {
									taxable = BigDecimal.ZERO;
								}
								if (gtnNonSymmetryTaxData.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									hours = findCityHours(state, county, city, gtnData.getLocationGrossDetails());
									calculateBy = GtnConstants.STR_HOURS;
								}
							}*/
						}
					} else {
						//Non US tax
						taxable = findWagesForCountry(gtnNonSymmetryTaxData.getCountry(), gtnData);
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
									//Resident Tax
									if (gtnNonSymmetryTaxData.getCalculatedOn().equals(GtnConstants.RESIDENT_STATE) && !gtnData.getResStateCode().equalsIgnoreCase(state)) {
										hours = BigDecimal.ZERO;
	                    				taxable = BigDecimal.ZERO;
									} else if (gtnData.getResStateCode().equalsIgnoreCase(state)) {
										//Must be Resident of Locality
										if ((gtnNonSymmetryTaxData.getCalculatedOn().equals(GtnConstants.RESIDENT_LOCATION) && gtnNonSymmetryTaxData.getLocationLevel() == 1 
												&& !gtnData.getResLocationCode().equalsIgnoreCase(gtnNonSymmetryTaxData.getGeocode()))									 										//Geocode Level
												|| (gtnNonSymmetryTaxData.getCalculatedOn().equals(GtnConstants.RESIDENT_CITY) && gtnData.getResCity().equalsIgnoreCase(gtnNonSymmetryTaxData.getCity()))) 		//City Level
										{
											hours = BigDecimal.ZERO;
		                    				taxable = BigDecimal.ZERO;
										} else if (gtnNonSymmetryTaxData.getCalculatedOn().equals(GtnConstants.RESIDENT_COUNTY)) {     // County Level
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
									//Non Resident Tax
									if (gtnNonSymmetryTaxData.getCalculatedOn().equals("NS")) {
										//Must be Non Resident of State
										if (gtnData.getResStateCode().equalsIgnoreCase(state)) {
											hours = BigDecimal.ZERO;
		                    				taxable = BigDecimal.ZERO;
										}
									} else if (gtnData.getResStateCode().equalsIgnoreCase(state)) {  //Must be Non Resident of Locality
										if (gtnNonSymmetryTaxData.getCalculatedOn().equals("NL")) {
											//Geocode Level
											if (gtnData.getResLocationCode().equalsIgnoreCase(gtnNonSymmetryTaxData.getGeocode())) {
												hours = BigDecimal.ZERO;
			                    				taxable = BigDecimal.ZERO;
											}
										} else if (gtnNonSymmetryTaxData.getCalculatedOn().equals("NC")) {
											//City Level
											if (gtnData.getResCity().equalsIgnoreCase(gtnNonSymmetryTaxData.getCity())) {
												hours = BigDecimal.ZERO;
			                    				taxable = BigDecimal.ZERO;
											}
										} else if (gtnNonSymmetryTaxData.getCalculatedOn().equals("NO")) {
											//County Level
											String resCounty = gtnData.getResLocationCode().substring(3);
											resCounty = resCounty.substring(0, resCounty.indexOf("-"));
											if (resCounty.equalsIgnoreCase(county)) {
												hours = BigDecimal.ZERO;
			                    				taxable = BigDecimal.ZERO;
											}
										}
									}
								}
							}
						}
					}
					
					if (gtnNonSymmetryTaxData.getTaxType().equals(GtnConstants.TAX_CODE_CA_FIT) && (gtnData.isExemptW4Cfwt())) {
						
						//Employee has Waiver for CFWT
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
								                 		|| gtnNonSymmetryTaxData.getTaxType().equals(GtnConstants.TAX_CODE_ER_POP)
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
	
	private static BigDecimal findCityHours(String state, String county, String city, List<GtnGrossDataDetail> locationGrossDetails) {
		BigDecimal hours = BigDecimal.ZERO;
		for (GtnGrossDataDetail gtnGrossDataDetail : locationGrossDetails) {
			if (gtnGrossDataDetail.getLocationCode().substring(0, 2).compareTo(state) == 0 && 
					(gtnGrossDataDetail.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) &&
					gtnGrossDataDetail.getWorkCity().equalsIgnoreCase(city)) {
				//Tax Found
				hours = hours.add(gtnGrossDataDetail.getHours());
			}
		}
		return hours;
	}

	private static BigDecimal findCityWages(String state, String county, String city, List<GtnGrossDataDetail> locationGrossDetails) {
		BigDecimal wages = BigDecimal.ZERO;
		for (GtnGrossDataDetail gtnGrossDataDetail : locationGrossDetails) {
			if (gtnGrossDataDetail.getLocationCode().substring(0, 2).compareTo(state) == 0 && 
					(gtnGrossDataDetail.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) &&
					gtnGrossDataDetail.getWorkCity().equalsIgnoreCase(city)) {
				//Tax Found
				wages = wages.add(gtnGrossDataDetail.getWages());
			}
		}
		return wages;
	}

	private static BigDecimal findHours(String state, String county, String feature, List<GtnGrossDataDetail> locationGrossDetails) {
		BigDecimal hours = BigDecimal.ZERO;
		for (GtnGrossDataDetail gtnGrossDataDetail : locationGrossDetails) {
			if (gtnGrossDataDetail.getLocationCode().substring(0, 2).compareTo(state) == 0 && 
					(gtnGrossDataDetail.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) &&
					(gtnGrossDataDetail.getLocationCode().substring(7).compareTo(feature) == 0 || feature.compareTo(GtnConstants.STR_3_ZERO) == 0 || feature.compareTo(GtnConstants.STR_4_ZERO) == 0 || feature.compareTo(GtnConstants.STR_5_ZERO) == 0) &&
					(gtnGrossDataDetail.getIsSupplementalPay() == 0)) {
				// Tax Found
				hours = hours.add(gtnGrossDataDetail.getHours());
			}
		}
		return hours;
	}

	private static BigDecimal findWages(String state, String county, String feature, List<GtnGrossDataDetail> locationGrossDetails) {
		BigDecimal wages = BigDecimal.ZERO;
		for (GtnGrossDataDetail gtnGrossDataDetail : locationGrossDetails) {
			if (gtnGrossDataDetail.getLocationCode().substring(0, 2).compareTo(state) == 0 && 
					(gtnGrossDataDetail.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) &&
					(gtnGrossDataDetail.getLocationCode().substring(7).compareTo(feature) == 0 || feature.compareTo(GtnConstants.STR_3_ZERO) == 0 || feature.compareTo(GtnConstants.STR_4_ZERO) == 0 || feature.compareTo(GtnConstants.STR_5_ZERO) == 0) &&
					(gtnGrossDataDetail.getIsSupplementalPay() == 0)) {
				// Tax Found
				wages = wages.add(gtnGrossDataDetail.getWages());
			}
		}
		return wages;
	}

	private static BigDecimal findLocationHours(Integer locationId, List<GtnGrossDataDetail> locationGrossDetails) {
		BigDecimal hours = BigDecimal.ZERO;
		for (GtnGrossDataDetail grossDataDetail : locationGrossDetails) {
			if (grossDataDetail.getLocationId() == locationId) {
				hours = hours.add(grossDataDetail.getHours());
			}
		}
		return hours;
	}

	private static BigDecimal findLocationWages(Integer locationId, List<GtnGrossDataDetail> locationGrossDetails) {
		BigDecimal wages = BigDecimal.ZERO;
		for (GtnGrossDataDetail grossDataDetail : locationGrossDetails) {
			if (grossDataDetail.getLocationId() == locationId) {
				wages = wages.add(grossDataDetail.getWages());
			}
		}
		return wages;
	}
	
	private static boolean getStateUnregisteredCorp(String state, List<String> unregisteredCorps) {
		for (int i = 0; i <= unregisteredCorps.size(); i++) {
			if (unregisteredCorps.get(i).equals(state)) {
				return true;
			}
		}
		return false;
	}

	

	private static BigDecimal getCalculatedOnAmount(GtnGrossData gtnData, GtnNonSymmetryTaxDataDto gtnNonSymmetryTaxData, BigDecimal calcOn) {
		logger.info("GtnServiceHelper -> getCalculatedOnAmount");
		
		if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_DAY)) {
			
			if (gtnNonSymmetryTaxData.getWageBaseDay().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseDay().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseDay();
			}
			calcOn = getCalculatedOnMtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_WEEKLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumWeek().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageMinimumWeek().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			} 
			if (gtnNonSymmetryTaxData.getWageBaseWeek().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseWeek().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseWeek();
			}
			calcOn = getCalculatedOnMtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_BIWEEKLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumByWeekly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageMinimumByWeekly().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			if (gtnNonSymmetryTaxData.getWageBaseByWeekly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseByWeekly().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseByWeekly();
			}
			calcOn = getCalculatedOnMtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_SEMI_MONTHLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumSemiMonthly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageMinimumSemiMonthly().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			if (gtnNonSymmetryTaxData.getWageBaseSemiMonthly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseSemiMonthly().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseSemiMonthly();
			}
			calcOn = getCalculatedOnMtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_MONTHLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumMonthly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageMinimumMonthly().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			calcOn = getCalculatedOnMtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_QUERTERLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumQuarterly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageMinimumQuarterly().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			if (gtnNonSymmetryTaxData.getWageBaseQuarterly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseQuarterly().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseQuarterly();
			}
			calcOn = getCalculatedOnQtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_SEMI_ANNUALLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumSemiAnnual().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageMinimumSemiAnnual().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			if (gtnNonSymmetryTaxData.getWageBaseSemiAnnual().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseSemiAnnual().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseSemiAnnual();
			}
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else {
			if (gtnNonSymmetryTaxData.getWageMinimumAnnual().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageMinimumAnnual().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
		}
		return calcOn;
	}

	private static BigDecimal getCalculatedOnYtd(GtnGrossData gtnData, GtnNonSymmetryTaxDataDto gtnNonSymmetryTaxData, BigDecimal calcOn) {
		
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
	
	public static void clearMtdTaxes(GtnGrossData gtnData) {
		
		gtnData.setMtdFitTaxes(BigDecimal.ZERO);
		gtnData.setMtdFitWages(BigDecimal.ZERO);
		
		gtnData.setMtdErFutaTaxes(BigDecimal.ZERO);
		gtnData.setMtdErFutaWages(BigDecimal.ZERO);
		gtnData.setMtdErFutaCalculatedOn(BigDecimal.ZERO);
		
		gtnData.setMtdFicaTaxes(BigDecimal.ZERO);
		gtnData.setMtdFicaWages(BigDecimal.ZERO);
		gtnData.setMtdFicaCalculatedOn(BigDecimal.ZERO);
		
		gtnData.setMtdFicaCalculatedOn(BigDecimal.ZERO);
		gtnData.setMtdFicaWages(BigDecimal.ZERO);
		gtnData.setMtdFicaTaxes(BigDecimal.ZERO);
		
		gtnData.setMtdMediTaxes(BigDecimal.ZERO);
		gtnData.setMtdMediWages(BigDecimal.ZERO);
		gtnData.setMtdMediCalculatedOn(BigDecimal.ZERO);
		
		gtnData.setMtdMediTaxes(BigDecimal.ZERO);
		gtnData.setMtdMediWages(BigDecimal.ZERO);
		gtnData.setMtdMediCalculatedOn(BigDecimal.ZERO);
		
		if (gtnData.getMtdStateTaxGross() != null && !gtnData.getMtdStateTaxGross().isEmpty()) {
			
			Map<String, GtnGrossYtdData> mtdStateTaxGross = gtnData.getMtdStateTaxGross();
			for (int i = 0 ; i < mtdStateTaxGross.size(); i++) {
				mtdStateTaxGross.get(i).setCalculatedOn(BigDecimal.ZERO);
				mtdStateTaxGross.get(i).setTaxable(BigDecimal.ZERO);
				mtdStateTaxGross.get(i).setTaxes(BigDecimal.ZERO);
				mtdStateTaxGross.get(i).setTaxCode(ApplicationConstants.EMPTY_STRING);
			}
		}
	}
	
	public static void clearQtdTaxes(GtnGrossData gtnData) {
		
		gtnData.setQtdFitTaxes(BigDecimal.ZERO);
		gtnData.setQtdFitWages(BigDecimal.ZERO);
		
		gtnData.setQtdErFutaTaxes(BigDecimal.ZERO);
		gtnData.setQtdErFutaWages(BigDecimal.ZERO);
		gtnData.setQtdErFutaCalculatedOn(BigDecimal.ZERO);
		
		gtnData.setQtdFicaTaxes(BigDecimal.ZERO);
		gtnData.setQtdFicaWages(BigDecimal.ZERO);
		gtnData.setQtdFicaCalculatedOn(BigDecimal.ZERO);
		
		gtnData.setQtdFicaCalculatedOn(BigDecimal.ZERO);
		gtnData.setQtdFicaWages(BigDecimal.ZERO);
		gtnData.setQtdFicaTaxes(BigDecimal.ZERO);
		
		gtnData.setQtdMediTaxes(BigDecimal.ZERO);
		gtnData.setQtdMediWages(BigDecimal.ZERO);
		gtnData.setQtdMediCalculatedOn(BigDecimal.ZERO);
		
		gtnData.setQtdMediTaxes(BigDecimal.ZERO);
		gtnData.setQtdMediWages(BigDecimal.ZERO);
		gtnData.setQtdMediCalculatedOn(BigDecimal.ZERO);
		
		
		if (gtnData.getQtdStateTaxGross() != null && !gtnData.getQtdStateTaxGross().isEmpty()) {
			
			Map<String, GtnGrossYtdData> qtdStateTaxGross = gtnData.getQtdStateTaxGross();
			for (int i = 0 ; i < qtdStateTaxGross.size(); i++) {
				qtdStateTaxGross.get(i).setCalculatedOn(BigDecimal.ZERO);
				qtdStateTaxGross.get(i).setTaxable(BigDecimal.ZERO);
				qtdStateTaxGross.get(i).setTaxes(BigDecimal.ZERO);
				qtdStateTaxGross.get(i).setTaxCode(ApplicationConstants.EMPTY_STRING);
			}
		}
	}
	
	public static void updateMtdTaxes(GtnGrossData gtnData) {
		
		//State and Local Taxes
		for (GtnCalculatedTaxData gtnCalculatedTaxData : gtnData.getCalculatedTaxList()) {
			
			if (gtnCalculatedTaxData.getTaxId().substring(0, 2).equals(GtnConstants.STR_ZERO)) {
				//Federal Taxes
				if (gtnCalculatedTaxData.getTaxId().equals(GtnConstants.TAX_CODE_CA_FIT)) {
					gtnData.setMtdFitTaxes(gtnData.getMtdFitTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
					gtnData.setMtdFitWages(gtnData.getMtdFitWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
					
				} else if (gtnCalculatedTaxData.getTaxId().equals(GtnConstants.TAX_CODE_FUTA)) {
					gtnData.setMtdErFutaTaxes(gtnData.getMtdErFutaTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
					gtnData.setMtdErFutaWages(gtnData.getMtdErFutaWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
					gtnData.setMtdErFutaCalculatedOn(gtnData.getMtdErFutaCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
							
				} else if (gtnCalculatedTaxData.getTaxId().contains("-FICA-")) {
					if (gtnCalculatedTaxData.getTaxId().equals(GtnConstants.TAX_CODE_FICA)) {
						gtnData.setMtdFicaTaxes(gtnData.getMtdFicaTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
						gtnData.setMtdFicaWages(gtnData.getMtdFicaWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
						gtnData.setMtdFicaCalculatedOn(gtnData.getMtdFicaCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					} else {
						gtnData.setMtdErFicaTaxes(gtnData.getMtdErFicaTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
						gtnData.setMtdErFicaWages(gtnData.getMtdErFicaWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
						gtnData.setMtdErFicaCalculatedOn(gtnData.getMtdErFicaCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					}
				} else if (gtnCalculatedTaxData.getTaxId().contains("-MEDI-")) {
					if (gtnCalculatedTaxData.getTaxId().equals(GtnConstants.TAX_CODE_MEDICARE)) {
						gtnData.setMtdMediTaxes(gtnData.getMtdMediTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
						gtnData.setMtdMediWages(gtnData.getMtdMediWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
						gtnData.setMtdMediCalculatedOn(gtnData.getMtdMediCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					} else {
						gtnData.setMtdErMediTaxes(gtnData.getMtdErMediTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
						gtnData.setMtdErMediWages(gtnData.getMtdErMediWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
						gtnData.setMtdErMediCalculatedOn(gtnData.getMtdErMediCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					}
				}
			} else {
				
				Map<String, GtnGrossYtdData> mtdStateTaxGross = gtnData.getMtdStateTaxGross();
				
				if (mtdStateTaxGross != null && !mtdStateTaxGross.isEmpty()) {
					int i = 0;
					for (i = 0; i < mtdStateTaxGross.size(); i++) {
						
						if (mtdStateTaxGross.get(i).getTaxCode().equals(gtnCalculatedTaxData.getTaxId())) {
							
							mtdStateTaxGross.get(i).setCalculatedOn(mtdStateTaxGross.get(i).getCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
							mtdStateTaxGross.get(i).setTaxable(mtdStateTaxGross.get(i).getTaxable().add(gtnCalculatedTaxData.getTaxGrossWages()));
							mtdStateTaxGross.get(i).setTaxes(mtdStateTaxGross.get(i).getTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
							break;
						}
					}
					if (i > mtdStateTaxGross.size() /*&& mtdStateTaxGross.size() + 1 < 100*/) { // TODO :Check this if condition line # 3713 in PaycardData
						mtdStateTaxGross.get(i).setCalculatedOn(gtnCalculatedTaxData.getTaxSubjectWages());
						mtdStateTaxGross.get(i).setTaxable(gtnCalculatedTaxData.getTaxGrossWages());
						mtdStateTaxGross.get(i).setTaxes(gtnCalculatedTaxData.getTaxAmount());
						mtdStateTaxGross.get(i).setTaxCode(gtnCalculatedTaxData.getTaxId());
					}
				}
			}
		}
	}
	
	public static void updateQtdTaxes(GtnGrossData gtnData) {
		
		//State and Local Taxes
		for (GtnCalculatedTaxData gtnCalculatedTaxData : gtnData.getCalculatedTaxList()) {
			
			if (gtnCalculatedTaxData.getTaxId().substring(0, 2).equals(GtnConstants.STR_ZERO)) {
				//Federal Taxes
				if (gtnCalculatedTaxData.getTaxId().equals(GtnConstants.TAX_CODE_CA_FIT)) {
					gtnData.setQtdFitTaxes(gtnData.getQtdFitTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
					gtnData.setQtdFitWages(gtnData.getQtdFitWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
					
				} else if (gtnCalculatedTaxData.getTaxId().equals(GtnConstants.TAX_CODE_FUTA)) {
					gtnData.setQtdErFutaTaxes(gtnData.getQtdErFutaTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
					gtnData.setQtdErFutaWages(gtnData.getQtdErFutaWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
					gtnData.setQtdErFutaCalculatedOn(gtnData.getQtdErFutaCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
							
				} else if (gtnCalculatedTaxData.getTaxId().contains("-FICA-")) {
					if (gtnCalculatedTaxData.getTaxId().equals(GtnConstants.TAX_CODE_FICA)) {
						gtnData.setQtdFicaTaxes(gtnData.getQtdFicaTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
						gtnData.setQtdFicaWages(gtnData.getQtdFicaWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
						gtnData.setQtdFicaCalculatedOn(gtnData.getQtdFicaCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					} else {
						gtnData.setQtdErFicaTaxes(gtnData.getQtdErFicaTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
						gtnData.setQtdErFicaWages(gtnData.getQtdErFicaWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
						gtnData.setQtdErFicaCalculatedOn(gtnData.getQtdErFicaCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					}
				} else if (gtnCalculatedTaxData.getTaxId().contains("-MEDI-")) {
					if (gtnCalculatedTaxData.getTaxId().equals(GtnConstants.TAX_CODE_MEDICARE)) {
						gtnData.setQtdMediTaxes(gtnData.getQtdMediTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
						gtnData.setQtdMediWages(gtnData.getQtdMediWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
						gtnData.setQtdMediCalculatedOn(gtnData.getQtdMediCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					} else {
						gtnData.setQtdErMediTaxes(gtnData.getQtdErMediTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
						gtnData.setQtdErMediWages(gtnData.getQtdErMediWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
						gtnData.setQtdErMediCalculatedOn(gtnData.getQtdErMediCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					}
				}
			} else {
				
				Map<String, GtnGrossYtdData> qtdStateTaxGross = gtnData.getQtdStateTaxGross();
				if (qtdStateTaxGross != null && !qtdStateTaxGross.isEmpty()) {
					int i = 0;
					for (i = 0; i < qtdStateTaxGross.size(); i++) {
						if (qtdStateTaxGross.get(i).getTaxCode().equals(gtnCalculatedTaxData.getTaxId())) {
							
							qtdStateTaxGross.get(i).setCalculatedOn(qtdStateTaxGross.get(i).getCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
							qtdStateTaxGross.get(i).setTaxable(qtdStateTaxGross.get(i).getTaxable().add(gtnCalculatedTaxData.getTaxGrossWages()));
							qtdStateTaxGross.get(i).setTaxes(qtdStateTaxGross.get(i).getTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
							break;
						}
					}
					if (i > qtdStateTaxGross.size() /*&& mtdStateTaxGross.size() + 1 < 100*/) { // TODO :Check this if condition line # 3713 in PaycardData
						qtdStateTaxGross.get(i).setCalculatedOn(gtnCalculatedTaxData.getTaxSubjectWages());
						qtdStateTaxGross.get(i).setTaxable(gtnCalculatedTaxData.getTaxGrossWages());
						qtdStateTaxGross.get(i).setTaxes(gtnCalculatedTaxData.getTaxAmount());
						qtdStateTaxGross.get(i).setTaxCode(gtnCalculatedTaxData.getTaxId());
					}
				}
			} 
		}
	}
	
	
	public static void updateYtdTaxes(GtnGrossData gtnData) {
		
		//State and Local Taxes
		for (GtnCalculatedTaxData gtnCalculatedTaxData : gtnData.getCalculatedTaxList()) {
			
			if (gtnCalculatedTaxData.getTaxId().substring(0, 2).equals(GtnConstants.STR_ZERO)) {
				//Federal Taxes
				if (gtnCalculatedTaxData.getTaxId().equals(GtnConstants.TAX_CODE_CA_FIT)) {
					gtnData.setYtdFitTaxes(gtnData.getYtdFitTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
					gtnData.setYtdFitWages(gtnData.getYtdFitWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
					
				} else if (gtnCalculatedTaxData.getTaxId().equals(GtnConstants.TAX_CODE_FUTA)) {
					gtnData.setYtdErFutaTaxes(gtnData.getYtdErFutaTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
					gtnData.setYtdErFutaWages(gtnData.getYtdErFutaWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
					gtnData.setYtdErFutaCalculatedOn(gtnData.getYtdErFutaCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
							
				} else if (gtnCalculatedTaxData.getTaxId().contains("-FICA-")) {
					if (gtnCalculatedTaxData.getTaxId().equals(GtnConstants.TAX_CODE_FICA)) {
						gtnData.setYtdFicaTaxes(gtnData.getYtdFicaTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
						gtnData.setYtdFicaWages(gtnData.getYtdFicaWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
						gtnData.setYtdFicaCalculatedOn(gtnData.getYtdFicaCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					} else {
						gtnData.setYtdErFicaTaxes(gtnData.getYtdErFicaTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
						gtnData.setYtdErFicaWages(gtnData.getYtdErFicaWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
						gtnData.setYtdErFicaCalculatedOn(gtnData.getYtdErFicaCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					}
				} else if (gtnCalculatedTaxData.getTaxId().contains("-MEDI-")) {
					if (gtnCalculatedTaxData.getTaxId().equals(GtnConstants.TAX_CODE_MEDICARE)) {
						gtnData.setYtdMediTaxes(gtnData.getYtdMediTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
						gtnData.setYtdMediWages(gtnData.getYtdMediWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
						gtnData.setYtdMediCalculatedOn(gtnData.getYtdMediCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					} else {
						gtnData.setYtdErMediTaxes(gtnData.getYtdErMediTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
						gtnData.setYtdErMediWages(gtnData.getYtdErMediWages().add(gtnCalculatedTaxData.getTaxGrossWages()));
						gtnData.setYtdErMediCalculatedOn(gtnData.getYtdErMediCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					}
				}
			} else {
				Map<String, GtnGrossYtdData> ytdStateTaxGross = gtnData.getYtdStateTaxGross();
				if (ytdStateTaxGross != null && !ytdStateTaxGross.isEmpty()) {
					int i = 0;
					for (i = 0; i < ytdStateTaxGross.size(); i++) {
						if (ytdStateTaxGross.get(i).getTaxCode().equals(gtnCalculatedTaxData.getTaxId())) {
							ytdStateTaxGross.get(i).setCalculatedOn(ytdStateTaxGross.get(i).getCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
							ytdStateTaxGross.get(i).setTaxable(ytdStateTaxGross.get(i).getTaxable().add(gtnCalculatedTaxData.getTaxGrossWages()));
							ytdStateTaxGross.get(i).setTaxes(ytdStateTaxGross.get(i).getTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
							break;
						}
					}
					if (i > ytdStateTaxGross.size() /*&& mtdStateTaxGross.size() + 1 < 100*/) { // TODO :Check this if condition line # 3713 in PaycardData
						ytdStateTaxGross.get(i).setCalculatedOn(gtnCalculatedTaxData.getTaxSubjectWages());
						ytdStateTaxGross.get(i).setTaxable(gtnCalculatedTaxData.getTaxGrossWages());
						ytdStateTaxGross.get(i).setTaxes(gtnCalculatedTaxData.getTaxAmount());
						ytdStateTaxGross.get(i).setTaxCode(gtnCalculatedTaxData.getTaxId());
					}
				}
			} 
		}
	}
	
	

	private static BigDecimal getCalculatedOnQtd(GtnGrossData gtnData, GtnNonSymmetryTaxDataDto gtnNonSymmetryTaxData, BigDecimal calcOn) {

		BigDecimal qtd = getQtdCalculatedOn(gtnData, gtnNonSymmetryTaxData.getTaxType());
		
		if (gtnNonSymmetryTaxData.getWageBaseQuarterly().compareTo(BigDecimal.ZERO) > 0 && gtnNonSymmetryTaxData.getWageBaseQuarterly().compareTo(calcOn.add(qtd)) < 0) {
			if (gtnNonSymmetryTaxData.getWageBaseQuarterly().compareTo(qtd) <= 0) {
				calcOn = BigDecimal.ZERO;
			} else {
				calcOn = gtnNonSymmetryTaxData.getWageBaseQuarterly().subtract(qtd);
			}
		}  
		return calcOn;
	}
	
	private static BigDecimal getCalculatedOnMtd(GtnGrossData gtnData, GtnNonSymmetryTaxDataDto gtnNonSymmetryTaxData, BigDecimal calcOn) {
		
		BigDecimal mtd = getMtdCalculatedOn(gtnData, gtnNonSymmetryTaxData.getTaxType());
		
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
	
	
	private static BigDecimal getMtdCalculatedOn(GtnGrossData gtnData, String locTaxCode) {
		
		BigDecimal mtd = BigDecimal.ZERO;
		
		for (int i = 0; i < gtnData.getMtdStateTaxGross().size(); i++) {
			if (gtnData.getMtdStateTaxGross().get(i).getTaxCode().contains(locTaxCode)) {
				return gtnData.getMtdStateTaxGross().get(i).getCalculatedOn(); 
			}
		}
		return mtd;
	}
	
	private static BigDecimal getQtdCalculatedOn(GtnGrossData gtnData, String locTaxCode) {
		
		BigDecimal qtd = BigDecimal.ZERO;
		
		for (int i = 0; i < gtnData.getQtdStateTaxGross().size(); i++) {
			if (gtnData.getQtdStateTaxGross().get(i).getTaxCode().contains(locTaxCode)) {
				return gtnData.getQtdStateTaxGross().get(i).getCalculatedOn(); 
			}
		}
		return qtd;
	}

	private static BigDecimal getYtdCalculatedOn(String taxType, GtnGrossData gtnData) {
		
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
		} else {
			for (int i = 0; i < gtnData.getYtdStateTaxGross().size(); i++) {
				GtnGrossYtdData gtnGrossYtdData = gtnData.getYtdStateTaxGross().get(i);
				if (gtnGrossYtdData.getTaxCode().compareTo(taxType) == 0 && gtnGrossYtdData.getTaxableSupplemental().compareTo(BigDecimal.ZERO) == 0) {
					//Tax Found
					return gtnGrossYtdData.getCalculatedOn();
				}
			}
		}
		return ytd;
	}
	
	private static void addTaxes(GtnGrossData gtnData, String taxType, String geoCode, BigDecimal taxable, BigDecimal calculatedOn, BigDecimal tax, String taxDescription, BigDecimal calcPercent, String calculateBy) {
		
		
		for (GtnCalculatedTaxData gtnCalculatedTaxData : gtnData.getCalculatedTaxList()) {
			if (gtnCalculatedTaxData.getTaxId().equals(taxType) && gtnCalculatedTaxData.getTaxGeoCode().equals(geoCode) && gtnCalculatedTaxData.getTaxPayType().equals(taxDescription)) {
				gtnCalculatedTaxData.setTaxGrossWages(gtnCalculatedTaxData.getTaxGrossWages().add(taxable));
				gtnCalculatedTaxData.setTaxSubjectWages(gtnCalculatedTaxData.getTaxSubjectWages().add(calculatedOn));
				gtnCalculatedTaxData.setTaxAmount(gtnCalculatedTaxData.getTaxAmount().add(tax));
				gtnCalculatedTaxData.setTaxPercentage(calcPercent);
			}
		}
		//TODO if 
	}

	private static BigDecimal findWagesForCountry(String country, GtnGrossData gtnData) {
		BigDecimal wages = BigDecimal.ZERO;
		
		if (GtnConstants.CNTRY_CA.equalsIgnoreCase(country) || GtnConstants.CNTRY_CAN.equalsIgnoreCase(country)) {
			return gtnData.getCanadaFedWages(); // Verify Line #1393
		}
		for (GtnGrossDataDetail gtnGrossDataDetail : gtnData.getLocationGrossDetails()) {
			if (gtnGrossDataDetail.getCountry().compareTo(country) == 0) {
				return gtnGrossDataDetail.getWages();
			}
		}
		return wages;
	}
	
	public static BigDecimal getFcrRate(GtnGrossData gtnData, String state) {
		List<GtnFcrData> fcrList =  gtnData.getFcrList();
		
		for (GtnFcrData gtnFcrData : fcrList) {
			if (gtnFcrData.getState().equals(state)) {
				return gtnFcrData.getRateFCR();
			}
		}
		return BigDecimal.ZERO;
	}
	
	
	public static BigDecimal getSutaRate(GtnGrossData gtnData, String sutaState) {
		if (gtnData.getSutaRates().containsKey(sutaState)) {
			return gtnData.getSutaRates().get(sutaState);
		}
		return BigDecimal.ZERO;
	}
	
	public static void resetData(GtnGrossData gtnData) {
		gtnData.setFedWages(BigDecimal.ZERO);
		gtnData.setFedHours(BigDecimal.ZERO);
		gtnData.setFedSupplementalWages(BigDecimal.ZERO);
		
		gtnData.setLocationGrossDetails(new ArrayList<GtnGrossDataDetail>());
		gtnData.setStateGrossDetails(new ArrayList<GtnStateGrossDataDetails>());
	}
	
	public static BigDecimal getTaxRateIfAny(GtnGrossData gtnData, String taxId, String payType) {
		
		BigDecimal taxRate = null;
		
		if (taxId.endsWith("-000-0000-ER_FUTA-000")) {
			taxRate = gtnData.getFutaRate().multiply(new BigDecimal("100"));
		} else if (taxId.endsWith("-000-0000-ER_FUTA-SUP")) {
			taxRate = getFcrRate(gtnData, taxId.substring(0, 2)).multiply(new BigDecimal("100"));
		} else if (taxId.endsWith("-000-0000-ER_SUTA-000")) {
			taxRate = getSutaRate(gtnData, taxId.substring(0, 2));
		} else if ((taxId.endsWith("-000-0000-FIT-000") || taxId.endsWith("-000-0000-SIT-000")) &&  payType.equals("SUPPLEMENTAL")) {

			// TODO: Get SUPPLEMENTAL rate line #1863 TaxIOserviceImpl
			/*BigDecimal rate = BigDecimal.ZERO;
			
			if (gtnData.getSupplementalRateStateCode().equals(taxId.substring(0, 2))) {
				rate = gtnData.getSupplementalRate();
			}
			
			if (rate.compareTo(BigDecimal.ZERO) >= 0) {
				taxRate = rate.multiply(new BigDecimal("100"));
			}*/
		}
		return taxRate;
	}

}
