package com.capspay.service.gtn.impl;

import static com.capspay.utils.GtnConstants.STR_FICA;
import static com.capspay.utils.GtnConstants.STR_MEDI;
import static com.capspay.utils.GtnConstants.STR_ZERO;
import static com.capspay.utils.GtnConstants.TAX_CODE_FICA;
import static com.capspay.utils.GtnConstants.TAX_CODE_FIT;
import static com.capspay.utils.GtnConstants.TAX_CODE_FUTA;
import static com.capspay.utils.GtnConstants.TAX_CODE_FUTA_SUPP;
import static com.capspay.utils.GtnConstants.TAX_CODE_MEDICARE;
import static com.capspay.utils.GtnConstants.TAX_CODE_MEDICARE2;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.capspay.dto.gtn.AdjustmentDto;
import com.capspay.dto.gtn.GtnCalculatedTaxData;
import com.capspay.dto.gtn.GtnEmployeePaymentDto;
import com.capspay.dto.gtn.GtnFcrData;
import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.dto.gtn.GtnGrossDataDetail;
import com.capspay.dto.gtn.GtnGrossYtdData;
import com.capspay.dto.gtn.GtnNonSymmetryTaxDataDto;
import com.capspay.dto.gtn.GtnStateGrossDataDetails;
import com.capspay.dto.gtn.GtnYtdTaxGrossDto;
import com.capspay.dto.gtn.MtdLocalTaxLimitData;
import com.capspay.dto.gtn.TaxableGrossDto;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.GtnConstants;
import com.symmetry.ste.CalcMethod;


public class GtnServiceHelper {

	private static final Logger logger = LoggerFactory.getLogger(GtnServiceHelper.class);
	
	public static void addWages(GtnGrossData gtnData, TaxableGrossDto grossRow, int jeddId) {
		logger.info("addWages - Started");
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
					
					if (grossRow.getIsWorkedHours() == 0) {
						grossDetail.setNonWorkedHours(grossDetail.getNonWorkedHours().add(grossRow.getSumActualWorkHours()));
						grossDetail.setNonWorkedWages(grossDetail.getNonWorkedWages().add(grossRow.getSumTaxableAmount()));
					}
					if (grossDetail.getIsSupplementalPay() == grossRow.getIsSupplementalPay()) {
						
						grossDetail.setWages(grossDetail.getWages().add(grossRow.getSumTaxableAmount()));
						grossDetail.setHours(grossDetail.getHours().add(grossRow.getSumActualWorkHours()));
						grossDetail.setIsWorkedHours(grossRow.getIsWorkedHours());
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
		grossDetail.setIsWorkedHours(grossRow.getIsWorkedHours());
		
		if (grossRow.getIsWorkedHours() == 0) {
			grossDetail.setNonWorkedWages(grossRow.getSumTaxableAmount());
			grossDetail.setNonWorkedHours(grossRow.getSumActualWorkHours());
		}
		
		gtnData.getLocationGrossDetails().add(grossDetail);
			
		logger.info("addWages - Completed");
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
	
	public static String getStateCodeByState(String state) {
		switch (state) {
			case "AL":
				return "01";
			case "AK":
				return "02";
			case "AZ":
				return "04";
			case "AR":
				return "05";
			case "CA":
				return "06";
			case "CO":
				return "08";
			case "CT":
				return "09";
			case "DE":
				return "10";
			case "DC":
				return "11";
			case "FL":
				return "12";
			case "GA":
				return "13";
			case "HI":
				return "15";
			case "ID":
				return "16";
			case "IL":
				return "17";
			case "IN":
				return "18";
			case "IA":
				return "19";
			case "KS":
				return "20";
			case "KY":
				return "21";
			case "LA":
				return "22";
			case "ME":
				return "23";
			case "MD":
				return "24";
			case "MA":
				return "25";
			case "MI":
				return "26";
			case "MN":
				return "27";
			case "MS":
				return "28";
			case "MO":
				return "29";
			case "MT":
				return "30";
			case "NE":
				return "31";
			case "NV":
				return "32";
			case "NH":
				return "33";
			case "NJ":
				return "34";
			case "NM":
				return "35";
			case "NY":
				return "36";
			case "NC":
				return "37";
			case "ND":
				return "38";
			case "OH":
				return "39";
			case "OK":
				return "40";
			case "OR":
				return "41";
			case "PA":
				return "42";
			case "RI":
				return "44";
			case "SC":
				return "45";
			case "SD":
				return "46";
			case "TN":
				return "47";
			case "TX":
				return "48";
			case "UT":
				return "49";
			case "VT":
				return "50";
			case "VA":
				return "51";
			case "WA":
				return "53";
			case "WV":
				return "54";
			case "WI":
				return "55";
			case "WY":
				return "56";
			case "AS":
				return "60";
			case "GU":
				return "66";
			case "MP":
				return "69";
			case "PW":
				return "70";
			case "PR":
				return "72";
			case "VI":
				return "78";
			default:
				return state;
		}
	}
		
	public static String getStateByCode(String stateCode) {
		switch (stateCode) {
			case "01":
				return "AL";
			case "02":
				return "AK";
			case "04":
				return "AZ";
			case "05":
				return "AR";
			case "06":
				return "CA";
			case "08":
				return "CO";
			case "09":
				return "CT";
			case "10":
				return "DE";
			case "11":
				return "DC";
			case "12":
				return "FL";
			case "13":
				return "GA";
			case "15":
				return "HI";
			case "16":
				return "ID";
			case "17":
				return "IL";
			case "18":
				return "IN";
			case "19":
				return "IA";
			case "20":
				return "KS";
			case "21":
				return "KY";
			case "22":
				return "LA";
			case "23":
				return "ME";
			case "24":
				return "MD";
			case "25":
				return "MA";
			case "26":
				return "MI";
			case "27":
				return "MN";
			case "28":
				return "MS";
			case "29":
				return "MO";
			case "30":
				return "MT";
			case "31":
				return "NE";
			case "32":
				return "NV";
			case "33":
				return "NH";
			case "34":
				return "NJ";
			case "35":
				return "NM";
			case "36":
				return "NY";
			case "37":
				return "NC";
			case "38":
				return "ND";
			case "39":
				return "OH";
			case "40":
				return "OK";
			case "41":
				return "OR";
			case "42":
				return "PA";
			case "44":
				return "RI";
			case "45":
				return "SC";
			case "46":
				return "SD";
			case "47":
				return "TN";
			case "48":
				return "TX";
			case "49":
				return "UT";
			case "50":
				return "VT";
			case "51":
				return "VA";
			case "53":
				return "WA";
			case "54":
				return "WV";
			case "55":
				return "WI";
			case "56":
				return "WY";
			case "60":
				return "AS";
			case "66":
				return "GU";
			case "69":
				return "MP";
			case "70":
				return "PW";
			case "72":
				return "PR";
			case "78":
				return "VI";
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
		logger.info("calculateNonSymmetryTaxes - Started");
		boolean isEeSdiSet = false;
		boolean isErSdiSet = false;
		boolean isErCatSet = false;
		boolean isEeFliSet = false;
		boolean isEeSuiSet = false;
		boolean isErSuiSet = false;
		boolean isErNvMbtSet = false;
		
		Map<String, Boolean> isSuiSet = new HashMap<String, Boolean>();
		String employeeTypeId = Integer.toString(gtnData.getEmployeeTypeId());
		// Load Non Symmetry tax
		final List<GtnNonSymmetryTaxDataDto> nonSymmetryTaxList = gtnData.getNonSymmetryTaxes();
		
		
		if (nonSymmetryTaxList != null && !nonSymmetryTaxList.isEmpty()) {
			
			for (GtnNonSymmetryTaxDataDto nonSymmetryTax : nonSymmetryTaxList) {
				
				List<String> employeeTypes = new ArrayList<String>();
				
				if (StringUtils.isNotBlank(nonSymmetryTax.getEmployeeTypes())) {
					employeeTypes = Arrays.asList(nonSymmetryTax.getEmployeeTypes().split(ApplicationConstants.STR_COMMA));
				}
						
				if ((employeeTypes == null || employeeTypes.isEmpty() // If Any employee Type
							|| employeeTypes.contains(employeeTypeId)) // Or matching employee Type 
						&& (nonSymmetryTax.getWcCode() == null 
								|| nonSymmetryTax.getWcCode().compareTo(ApplicationConstants.EMPTY_SPACE) <= 0 
								|| nonSymmetryTax.getWcCode().equalsIgnoreCase(gtnData.getWcCode()))
						&& (nonSymmetryTax.getExcludeWcCode() == null  // //also check for matching WC code, if any
								|| StringUtils.isBlank(nonSymmetryTax.getExcludeWcCode())
								|| !nonSymmetryTax.getExcludeWcCode().equalsIgnoreCase(gtnData.getWcCode()))) {
					
					//lookup wages for country / state / location
					String geoCode = nonSymmetryTax.getStateCode() + "-000-0000";
					String state = nonSymmetryTax.getStateCode();
					String county = GtnConstants.STR_3_ZERO;
					String feature = GtnConstants.STR_4_ZERO;
					String city = ApplicationConstants.EMPTY_STRING;
					Integer locationId = -1;
					
					BigDecimal tax = BigDecimal.ZERO;
					BigDecimal calculatedOn = BigDecimal.ZERO;
					BigDecimal taxable = BigDecimal.ZERO;
					BigDecimal hours = BigDecimal.ZERO;
					BigDecimal calcPercent = BigDecimal.ZERO;
					BigDecimal taxRate = nonSymmetryTax.getTaxRate();
					
					String calculateBy = "%";
					
					if (nonSymmetryTax.getIsBasedOnLocation() == 1) {
						
						if (nonSymmetryTax.getLocationLevel() == 0 || nonSymmetryTax.getLocationLevel() == 1) {
							// Location Name / GeoCode Level
							if (nonSymmetryTax.getLocationLevel() == 0) {
								locationId = nonSymmetryTax.getLocationId();
							}
							geoCode = nonSymmetryTax.getGeocode();
							county = nonSymmetryTax.getGeocode().substring(3);
							feature = county;
							county = county.substring(0, county.indexOf(ApplicationConstants.HYPHEN));
							feature = feature.substring(0, feature.indexOf(ApplicationConstants.HYPHEN) + 1);
							
						} else if (nonSymmetryTax.getLocationLevel() == 2) {
							// City Level 
							city = nonSymmetryTax.getCity();
							county = nonSymmetryTax.getGeocode().substring(3);
							county = county.substring(0, county.indexOf(ApplicationConstants.HYPHEN));
						} else if (nonSymmetryTax.getLocationLevel() == 3) {
							county = nonSymmetryTax.getGeocode().substring(3);
							county = county.substring(0, county.indexOf(ApplicationConstants.HYPHEN));
						} 
						
						// Rest of options not currently used
						// TODO: Revisit again for the requirement
						/*else if (gtnNonSymmetryTaxData.getLocationLevel() == 4) {
							//municipalityCode = ApplicationConstants.EMPTY_STRING;
						} else if (gtnNonSymmetryTaxData.getLocationLevel() == 5) {
							//schoolDistrictCode = ApplicationConstants.EMPTY_STRING;
						} else if (gtnNonSymmetryTaxData.getLocationLevel() == 6) {
							//transitCode = ApplicationConstants.EMPTY_STRING;
						} else if (gtnNonSymmetryTaxData.getLocationLevel() == 7) {
							//locLocalTaxCode = gtnNonSymmetryTaxData.getLocLocalTaxCode();
						} */
						
					}
					
					if (!nonSymmetryTax.getCountry().equals(GtnConstants.CNTRY_US) && !nonSymmetryTax.getCountry().equals(GtnConstants.CNTRY_USA)) {
						geoCode = "99-000-0000"; //All Foreign Country withholdings will be set-up with a code of 99-000-0000-XX where XX is the country code
					} else if (nonSymmetryTax.getIsBasedOnLocation() == 1 && nonSymmetryTax.getGeocode().length() >= 7) {
						
						String temp = nonSymmetryTax.getGeocode().substring(3);
    					int pos = temp.indexOf(ApplicationConstants.HYPHEN);
    					if (pos > 0) {
    						county = temp.substring(0, pos);
    						if (pos + 1 < temp.length()) {
    							feature = temp.substring(pos + 1);
    						}
    					}
    					
    					geoCode = nonSymmetryTax.getStateCode() + ApplicationConstants.HYPHEN + county + ApplicationConstants.HYPHEN + feature;
					}
					
					if (nonSymmetryTax.getCountry().equals(GtnConstants.CNTRY_US) || nonSymmetryTax.getCountry().equals(GtnConstants.CNTRY_USA)) {
						// US Tax
						// First get Taxable amount / Hours for location
						if (StringUtils.isBlank(state) 
								|| state.equals(GtnConstants.STR_ZERO) 
								|| (!GtnConstants.STR_ZERO.equals(gtnData.getSutaStateCode()) 
										&& gtnData.getSutaStateCode().equals(state) 
										&& ((nonSymmetryTax.getTaxType().contains("-SDI-") && !isEeSdiSet) 
												|| (nonSymmetryTax.getTaxType().contains(GtnConstants.TAX_CODE_ER_POP) && !isErNvMbtSet) 
												|| (nonSymmetryTax.getTaxType().contains("-ER_CAT-") && !isErCatSet) 
												|| (nonSymmetryTax.getTaxType().contains("-ER_SDI-") && !isErSdiSet) 
												|| (nonSymmetryTax.getTaxType().contains("-ER_TDI-") && !isErSdiSet) 
												|| (nonSymmetryTax.getTaxType().contains("-FLI-") && !isEeFliSet) 
												|| (nonSymmetryTax.getTaxType().contains("-SUI-") && !isEeSuiSet) 
												|| (nonSymmetryTax.getTaxType().contains("-ER_SUTA-") && !isErSuiSet) 
												|| (nonSymmetryTax.getTaxType().contains("-ER_SUTA_SC") 
														&& !isSuiSet.containsKey(nonSymmetryTax.getTaxType()))))) {
							//Federal wages
							taxable = gtnData.getFedWages().add(gtnData.getFedSupplementalWages());
							
							if (nonSymmetryTax.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
								// Federal hours
								hours = gtnData.getFedHours(); 
								calculateBy = GtnConstants.STR_HOURS;
							}
							
							// Force to Resident/Specified State - configurable at EOR EMPLOYEE 
							if (!GtnConstants.STR_ZERO.equals(gtnData.getSutaStateCode()) && gtnData.getSutaStateCode().equals(state)) {
								
								if (nonSymmetryTax.getTaxType().contains("-SDI-")) {
									isEeSdiSet = true;
								} else if (nonSymmetryTax.getTaxType().contains("-ER_SDI-") || nonSymmetryTax.getTaxType().contains("-ER_TDI-")) {
									isErSdiSet = true;
								} else if (nonSymmetryTax.getTaxType().contains("-FLI-")) {
									isEeFliSet = true;
								} else if (nonSymmetryTax.getTaxType().contains("-SUI-")) {
									isEeSuiSet = true;
								} else if (nonSymmetryTax.getTaxType().contains("-ER_SUTA-")) {
									isErSuiSet = true;
								} else if (nonSymmetryTax.getTaxType().contains("-ER_CAT-")) {
									isErCatSet = true;
								} else if (nonSymmetryTax.getTaxType().equals(GtnConstants.TAX_CODE_ER_POP)) {
									isErNvMbtSet = true;
								} else if (nonSymmetryTax.getTaxType().contains("-ER_SUTA_SC")) {
									isSuiSet.put(nonSymmetryTax.getTaxType(), true);
								} 
								
							} 
						} else {
							
							if (StringUtils.isNotBlank(gtnData.getSutaStateCode()) && !GtnConstants.STR_ZERO.equals(gtnData.getSutaStateCode()) // Force to Resident/Specified State
									&& !gtnData.getSutaStateCode().equals(state)          // and not matching State
									&& (nonSymmetryTax.getTaxType().contains("-SDI-")
											|| nonSymmetryTax.getTaxType().contains(GtnConstants.TAX_CODE_ER_POP) 
											|| nonSymmetryTax.getTaxType().contains("-ER_CAT-") 
											|| nonSymmetryTax.getTaxType().contains("-ER_SDI-") 
											|| nonSymmetryTax.getTaxType().contains("-ER_TDI-") 
											|| nonSymmetryTax.getTaxType().contains("-FLI-") 
											|| nonSymmetryTax.getTaxType().contains("-SUI-") 
											|| nonSymmetryTax.getTaxType().contains("-ER_SUTA-") 
											|| nonSymmetryTax.getTaxType().contains("-ER_SUTA_SC"))) {
								
								taxable = BigDecimal.ZERO;
								hours = BigDecimal.ZERO;
								
							} else if (locationId > 0) {
								
								// State / Local wages  
								taxable = findLocationWages(locationId, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
								
								if (nonSymmetryTax.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									// State / Local hours
									hours = findLocationHours(locationId, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
									calculateBy = GtnConstants.STR_HOURS;
								}
							} else if (city.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0) {
								// State / Local wages

								if (nonSymmetryTax.getTaxType().equals("36-000-0000-FLI-000")) {
									taxable = findWagesForNY(state, county, feature, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
								} else {
									taxable = findWages(state, county, feature, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
								}

								// Hours
								if (nonSymmetryTax.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									hours = findHours(state, county, feature, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
									calculateBy = GtnConstants.STR_HOURS;
								}
							} else {
								// State / Local wages  
                        		taxable = findCityWages(state, county, city, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
								
								if (nonSymmetryTax.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									hours = findCityHours(state, county, city, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
									calculateBy = GtnConstants.STR_HOURS;
								}
							}
						}
						
						if (GtnConstants.CORP_EMPLOYEE.equals(gtnData.getEmployeeType())) { 
							// CORP
							if ((StringUtils.isBlank(state) || state.equals(GtnConstants.STR_ZERO)) 
									&& !gtnData.getCitizenStatus().equals(GtnConstants.NON_CITIZEN)) {
								//FWT
								taxable = BigDecimal.ZERO;
							} else if ((StringUtils.isBlank(county) || county.equals(GtnConstants.STR_3_ZERO)) 
									&& (StringUtils.isBlank(feature) || feature.equals(GtnConstants.STR_4_ZERO))) {
								// SWT
								
								//This will generate a "zero" row for Registered Corps as well as regular rows for Unregistered Corps
								if (nonSymmetryTax.getTaxType().endsWith(GtnConstants.TAX_SIT_CORP_END) 
										&& !state.equals(GtnConstants.GEORGIA) 
										&& !state.equals(GtnConstants.MASSACHUSETTS) 
										&& !getStateUnregisteredCorp(state, gtnData.getStateUnregisteredCorps())) {
									//GA & MA Corps always have SWT
									taxable = BigDecimal.ZERO;
								}
								
							} else if (locationId > 0) {
								//Local wages  
								taxable = findLocationWages(locationId, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
								
								if (nonSymmetryTax.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									hours = findLocationHours(locationId, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
									calculateBy = GtnConstants.STR_HOURS;
								}
								
							} else if (city.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0) {
								//State / Local wages  
								taxable = findWages(state, county, feature, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
								//State / Local Hours  
								if (nonSymmetryTax.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									hours = findHours(state, county, feature, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
									calculateBy = GtnConstants.STR_HOURS;
								}
							} else if (city.compareTo(ApplicationConstants.EMPTY_SPACE) <= 0) {
								//State / Local wages
								taxable = findCityWages(state, county, feature, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
								
								if (nonSymmetryTax.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									//State / Local Hours
									hours = findCityHours(state, county, feature, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
									calculateBy = GtnConstants.STR_HOURS;
								}
							} else {
								//State / Local wages  
								taxable = findCityWages(state, county, feature, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
								
								if (nonSymmetryTax.getCalculatedBy().equals(GtnConstants.STR_HOURS)) {
									//State / Local Hours
									hours = findCityHours(state, county, feature, gtnData.getLocationGrossDetails(), nonSymmetryTax.getIsBasedOnWorkedHours());
									calculateBy = GtnConstants.STR_HOURS;
								}
							}
						}
					} else {
						//Non US tax
						taxable = findWagesForCountry(nonSymmetryTax.getCountry(), gtnData, nonSymmetryTax.getIsBasedOnWorkedHours());
					}
					
					if ((nonSymmetryTax.getIsEorTax() == 1 && gtnData.getIsBilling() == 1) || (nonSymmetryTax.getIsBillingTax() == 1 && gtnData.getIsBilling() == 0)) {
						hours = BigDecimal.ZERO;
						taxable = BigDecimal.ZERO;
					} 
					
					//Next, zero Taxable/Hours when they don't meet conditions
					if (taxable.compareTo(BigDecimal.ZERO) > 0 || hours.compareTo(BigDecimal.ZERO) > 0) {
						
						// USA Taxes
						if (nonSymmetryTax.getCountry().equals(GtnConstants.CNTRY_US) || nonSymmetryTax.getCountry().equals(GtnConstants.CNTRY_USA)) {
							
							if (StringUtils.isNotBlank(nonSymmetryTax.getCalculatedOn()) && !GtnConstants.PAY_FREQUENCY_ANNUALLY.equals(nonSymmetryTax.getCalculatedOn())) {
								//Now determine if we should calculate the tax based on Res / Non-Res
								
								if (nonSymmetryTax.getCalculatedOn().startsWith(GtnConstants.CALC_ON_R)) {
									
									// TODO : verify this block
									if (nonSymmetryTax.getCalculatedOn().equals(GtnConstants.RESIDENT_STATE) && !gtnData.getResStateCode().equalsIgnoreCase(state)) {
										// Resident Tax and Must be Resident of State
										hours = BigDecimal.ZERO;
	                    				taxable = BigDecimal.ZERO;
									} else if (gtnData.getResStateCode().equalsIgnoreCase(state)) {
										// Check for resident state
										if ((GtnConstants.RESIDENT_LOCATION.equals(nonSymmetryTax.getCalculatedOn()) 
												&& nonSymmetryTax.getLocationLevel() == 1 
												&& !gtnData.getResLocationCode().equalsIgnoreCase(nonSymmetryTax.getGeocode()))	//Geocode Level
												|| (GtnConstants.RESIDENT_CITY.equals(nonSymmetryTax.getCalculatedOn()) && !gtnData.getResCity().equalsIgnoreCase(nonSymmetryTax.getCity()))) {		
											// City Level OR Must be Resident of Locality
											hours = BigDecimal.ZERO;
		                    				taxable = BigDecimal.ZERO;
										} else if (GtnConstants.RESIDENT_COUNTY.equals(nonSymmetryTax.getCalculatedOn())) {    
											// County Level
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
								} else if (nonSymmetryTax.getCalculatedOn().startsWith(GtnConstants.CALC_ON_N)) {
									// Non Resident Tax
									if ("NS".equals(nonSymmetryTax.getCalculatedOn()) && gtnData.getResStateCode().equalsIgnoreCase(state)) {
										// Must be Non Resident of State
										hours = BigDecimal.ZERO;
	                    				taxable = BigDecimal.ZERO;
									} else if (gtnData.getResStateCode().equalsIgnoreCase(state)) {  
										// Must be Non Resident of Locality
										if ("NL".equals(nonSymmetryTax.getCalculatedOn()) && gtnData.getResLocationCode().equalsIgnoreCase(nonSymmetryTax.getGeocode())) {
											// Geocode Level
											hours = BigDecimal.ZERO;
		                    				taxable = BigDecimal.ZERO;
										} else if ("NC".equals(nonSymmetryTax.getCalculatedOn()) && gtnData.getResCity().equalsIgnoreCase(nonSymmetryTax.getCity())) {
											// City Level
											hours = BigDecimal.ZERO;
		                    				taxable = BigDecimal.ZERO;
										} else if ("NO".equals(nonSymmetryTax.getCalculatedOn())) {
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
					
					if (nonSymmetryTax.getTaxType().equals(GtnConstants.TAX_CODE_CA_FIT) && gtnData.getIsCfwExempt() == 1) {
						
						//Employee has Waiver for CFWT
						hours = BigDecimal.ZERO;
        				taxable = BigDecimal.ZERO;
					}
					
					// Finally if there's any Taxable amount, calculate taxes and apply any wage base
					
					if (taxable.compareTo(BigDecimal.ZERO) > 0) {
						
						calculatedOn = getCalculatedOnAmount(gtnData, nonSymmetryTax, taxable);
						
						if (nonSymmetryTax.getCalculatedBy().equals(GtnConstants.PAY_RATE_PERCENT)) {
							// Percent
							if (taxRate.compareTo(BigDecimal.ZERO) != 0) {
								tax = calculatedOn.multiply(nonSymmetryTax.getTaxRate().divide(new BigDecimal("100.00"), 6, RoundingMode.HALF_UP));
								calcPercent = nonSymmetryTax.getTaxRate();
							} else {
								tax = BigDecimal.ZERO;
								calcPercent = BigDecimal.ZERO;
							}
							
						} else if (nonSymmetryTax.getCalculatedBy().equals(GtnConstants.PAY_RATE_FLAT)) {
<<<<<<< HEAD
							// Flat
							BigDecimal tmpTax = BigDecimal.ZERO;
||||||| ecab656d31... re #3933 Changes for Non Symmetry Flat cap Fields
							BigDecimal tmpTax = BigDecimal.ZERO;
							// flat
=======
							// flat
>>>>>>> parent of ecab656d31... re #3933 Changes for Non Symmetry Flat cap Fields
							tax = calculatedOn.compareTo(BigDecimal.ZERO) > 0 ? nonSymmetryTax.getTaxRate() : BigDecimal.ZERO;
<<<<<<< HEAD
							GtnYtdTaxGrossDto gtnTaxGrossDto = gtnData.getEorBillingTaxFlatList().get(nonSymmetryTax.getTaxType());
							
							if (nonSymmetryTax.getFlatCapDaily().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_DAY)) {
								
								if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapDaily().compareTo(tax) <= 0) {
									tmpTax = tax.subtract(nonSymmetryTax.getFlatCapDaily());
									tax = tax.subtract(tmpTax);
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapDaily().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
									tax = BigDecimal.ZERO;
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapDaily().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
									tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapDaily());
									tax = tax.subtract(tmpTax);
								}
<<<<<<< HEAD
							}
							boolean isCapReached = false;
							if (tax.compareTo(BigDecimal.ZERO) > 0) {
								//Daily
								if (nonSymmetryTax.getFlatCapDaily().compareTo(BigDecimal.ZERO) > 0) {
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapDaily().compareTo(tax) <= 0) {
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapDaily());
										tax = tax.subtract(tmpTax);
										isCapReached = true;
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapDaily().compareTo(gtnTaxGrossDto.getDayAmount()) <= 0) {
										tax = BigDecimal.ZERO;
										isCapReached = true;
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapDaily().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0) {
										tmpTax = gtnTaxGrossDto.getDayAmount().add(tax).subtract(nonSymmetryTax.getFlatCapDaily());
										tax = tax.subtract(tmpTax);
										isCapReached = true;
									}
								} 
								// Weekly
								if (nonSymmetryTax.getFlatCapWeekly().compareTo(BigDecimal.ZERO) > 0 && !isCapReached) {
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapWeekly().compareTo(tax) <= 0) {
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapWeekly());
										tax = tax.subtract(tmpTax);
										isCapReached = true;
									} else if (gtnTaxGrossDto != null && (nonSymmetryTax.getFlatCapWeekly().compareTo(gtnTaxGrossDto.getDayAmount()) <= 0 || nonSymmetryTax.getFlatCapWeekly().compareTo(gtnTaxGrossDto.getWeekAmount()) <= 0)) {
										tax = BigDecimal.ZERO;
										isCapReached = true;
									} else if (gtnTaxGrossDto != null && (nonSymmetryTax.getFlatCapWeekly().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0 
											|| nonSymmetryTax.getFlatCapWeekly().compareTo(gtnTaxGrossDto.getWeekAmount().add(tax)) < 0)) {
										BigDecimal weekTax = BigDecimal.ZERO;
										weekTax = nonSymmetryTax.getFlatCapWeekly().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0 ? gtnTaxGrossDto.getDayAmount() : gtnTaxGrossDto.getWeekAmount();
										tmpTax = weekTax.add(tax).subtract(nonSymmetryTax.getFlatCapWeekly());
										tax = tax.subtract(tmpTax);
										isCapReached = true;
									}
								} 
								// Biweekly
								if (nonSymmetryTax.getFlatCapBiWeekly().compareTo(BigDecimal.ZERO) > 0 && !isCapReached) {
									
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapBiWeekly().compareTo(tax) <= 0) {
										
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapBiWeekly());
										tax = tax.subtract(tmpTax);
										isCapReached = true;
										
									} else if (gtnTaxGrossDto != null && (nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getDayAmount()) <= 0 
											|| nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getWeekAmount()) <= 0 
											|| nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getBiweekAmount()) <= 0)) {
										
										tax = BigDecimal.ZERO;
										isCapReached = true;
										
									} else if (gtnTaxGrossDto != null && (nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0 
											|| nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getWeekAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getBiweekAmount().add(tax)) < 0)) {
										
										BigDecimal weekTax = BigDecimal.ZERO;
										
										if (nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getDayAmount().add(tax).subtract(nonSymmetryTax.getFlatCapBiWeekly());
										} else if (nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getWeekAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getWeekAmount().add(tax).subtract(nonSymmetryTax.getFlatCapBiWeekly());
										} else if (nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getBiweekAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getBiweekAmount().add(tax).subtract(nonSymmetryTax.getFlatCapBiWeekly());
										}
										tax = tax.subtract(weekTax);
										isCapReached = true;
									}
								}
								
								//SemiMonthly
								if (nonSymmetryTax.getFlatCapSemiMonthly().compareTo(BigDecimal.ZERO) > 0 && !isCapReached) {
									
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapSemiMonthly().compareTo(tax) <= 0) {
										
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapSemiMonthly());
										tax = tax.subtract(tmpTax);
										isCapReached = true;
										
									} else if (gtnTaxGrossDto != null && (nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getDayAmount()) <= 0 
											|| nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getWeekAmount()) <= 0 
											|| nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getBiweekAmount()) <= 0
											|| nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getSemiMonthAmount()) <= 0)) {
										
										tax = BigDecimal.ZERO;
										isCapReached = true;
										
									} else if (gtnTaxGrossDto != null && (nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0 
											|| nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getWeekAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getBiweekAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getSemiMonthAmount().add(tax)) < 0)) {
										
										BigDecimal weekTax = BigDecimal.ZERO;
										
										if (nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getDayAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiMonthly());
										} else if (nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getWeekAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getWeekAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiMonthly());
										} else if (nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getBiweekAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getBiweekAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiMonthly());
										} else if (nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getSemiMonthAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getSemiMonthAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiMonthly());
										}
										
										tax = tax.subtract(weekTax);
										isCapReached = true;
									}
								}
								
								//Monthly
								if (nonSymmetryTax.getFlatCapMonthly().compareTo(BigDecimal.ZERO) > 0 && !isCapReached) {
									
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapMonthly().compareTo(tax) <= 0) {
										
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapMonthly());
										tax = tax.subtract(tmpTax);
										isCapReached = true;
										
									} else if (gtnTaxGrossDto != null && (nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getDayAmount()) <= 0 
											|| nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getWeekAmount()) <= 0 
											|| nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getBiweekAmount()) <= 0
											|| nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getSemiMonthAmount()) <= 0
											|| nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getMonthAmount()) <= 0)) {
										
										tax = BigDecimal.ZERO;
										isCapReached = true;
										
									} else if (gtnTaxGrossDto != null && (nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0 
											|| nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getWeekAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getBiweekAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getSemiMonthAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getMonthAmount().add(tax)) < 0)) {
										
										BigDecimal weekTax = BigDecimal.ZERO;
										
										if (nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getDayAmount().add(tax).subtract(nonSymmetryTax.getFlatCapMonthly());
										} else if (nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getWeekAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getWeekAmount().add(tax).subtract(nonSymmetryTax.getFlatCapMonthly());
										} else if (nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getBiweekAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getBiweekAmount().add(tax).subtract(nonSymmetryTax.getFlatCapMonthly());
										} else if (nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getSemiMonthAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getSemiMonthAmount().add(tax).subtract(nonSymmetryTax.getFlatCapMonthly());
										} else if (nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getMonthAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getMonthAmount().add(tax).subtract(nonSymmetryTax.getFlatCapMonthly());
										}
										
										tax = tax.subtract(weekTax);
										isCapReached = true;
									}
								}
								
								//Quarterly
								if (nonSymmetryTax.getFlatCapQuarterly().compareTo(BigDecimal.ZERO) > 0 && !isCapReached) {
									
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapQuarterly().compareTo(tax) <= 0) {
										
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapQuarterly());
										tax = tax.subtract(tmpTax);
										isCapReached = true;
										
									} else if (gtnTaxGrossDto != null && (nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getDayAmount()) <= 0 
											|| nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getWeekAmount()) <= 0 
											|| nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getBiweekAmount()) <= 0
											|| nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getSemiMonthAmount()) <= 0
											|| nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getMonthAmount()) <= 0
											|| nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getQuarterAmount()) <= 0)) {
										
										tax = BigDecimal.ZERO;
										isCapReached = true;
										
									} else if (gtnTaxGrossDto != null && (nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0 
											|| nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getWeekAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getBiweekAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getSemiMonthAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getMonthAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getQuarterAmount().add(tax)) < 0)) {
										
										BigDecimal weekTax = BigDecimal.ZERO;
										
										if (nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getDayAmount().add(tax).subtract(nonSymmetryTax.getFlatCapQuarterly());
										} else if (nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getWeekAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getWeekAmount().add(tax).subtract(nonSymmetryTax.getFlatCapQuarterly());
										} else if (nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getBiweekAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getBiweekAmount().add(tax).subtract(nonSymmetryTax.getFlatCapQuarterly());
										} else if (nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getSemiMonthAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getSemiMonthAmount().add(tax).subtract(nonSymmetryTax.getFlatCapQuarterly());
										} else if (nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getMonthAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getMonthAmount().add(tax).subtract(nonSymmetryTax.getFlatCapQuarterly());
										} else if (nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getQuarterAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getQuarterAmount().add(tax).subtract(nonSymmetryTax.getFlatCapQuarterly());
										}
										
										tax = tax.subtract(weekTax);
										isCapReached = true;
									}
								}
								
								//SemiAnnual
								if (nonSymmetryTax.getFlatCapSemiAnnual().compareTo(BigDecimal.ZERO) > 0 && !isCapReached) {
									
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapSemiAnnual().compareTo(tax) <= 0) {
										
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapSemiAnnual());
										tax = tax.subtract(tmpTax);
										isCapReached = true;
										
									} else if (gtnTaxGrossDto != null && (nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getDayAmount()) <= 0 
											|| nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getWeekAmount()) <= 0 
											|| nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getBiweekAmount()) <= 0
											|| nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getSemiMonthAmount()) <= 0
											|| nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getMonthAmount()) <= 0
											|| nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getQuarterAmount()) <= 0
											|| nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getSemiAnnualAmount()) <= 0)) {
										tax = BigDecimal.ZERO;
										isCapReached = true;
										
									} else if (gtnTaxGrossDto != null && (nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0 
											|| nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getWeekAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getBiweekAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getSemiMonthAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getMonthAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getQuarterAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getSemiAnnualAmount().add(tax)) < 0)) {
										
										BigDecimal weekTax = BigDecimal.ZERO;
										if (nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getDayAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiAnnual());
										} else if (nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getWeekAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getWeekAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiAnnual());
										} else if (nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getBiweekAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getBiweekAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiAnnual());
										} else if (nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getSemiMonthAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getSemiMonthAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiAnnual());
										} else if (nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getMonthAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getMonthAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiAnnual());
										} else if (nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getQuarterAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getQuarterAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiAnnual());
										} else if (nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getSemiAnnualAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getSemiAnnualAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiAnnual());
										}
										tax = tax.subtract(weekTax);
										isCapReached = true;
									}
								}
								
								//Annual
								if (nonSymmetryTax.getFlatCapAnnual().compareTo(BigDecimal.ZERO) > 0 && !isCapReached) {
									
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapAnnual().compareTo(tax) <= 0) {
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapAnnual());
										tax = tax.subtract(tmpTax);
										isCapReached = true;
									} else if (gtnTaxGrossDto != null && (nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getDayAmount()) <= 0 
											|| nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getWeekAmount()) <= 0 
											|| nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getBiweekAmount()) <= 0
											|| nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getSemiMonthAmount()) <= 0
											|| nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getMonthAmount()) <= 0
											|| nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getQuarterAmount()) <= 0
											|| nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getSemiAnnualAmount()) <= 0
											|| nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getAnnualAmount()) <= 0)) {
										tax = BigDecimal.ZERO;
										isCapReached = true;
									} else if (gtnTaxGrossDto != null && (nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0 
											|| nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getWeekAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getBiweekAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getSemiMonthAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getMonthAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getQuarterAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getSemiAnnualAmount().add(tax)) < 0
											|| nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getAnnualAmount().add(tax)) < 0)) {
										BigDecimal weekTax = BigDecimal.ZERO;
										if (nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getDayAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getDayAmount().add(tax).subtract(nonSymmetryTax.getFlatCapAnnual());
										} else if (nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getWeekAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getWeekAmount().add(tax).subtract(nonSymmetryTax.getFlatCapAnnual());
										} else if (nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getBiweekAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getBiweekAmount().add(tax).subtract(nonSymmetryTax.getFlatCapAnnual());
										} else if (nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getSemiMonthAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getSemiMonthAmount().add(tax).subtract(nonSymmetryTax.getFlatCapAnnual());
										} else if (nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getMonthAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getMonthAmount().add(tax).subtract(nonSymmetryTax.getFlatCapAnnual());
										} else if (nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getQuarterAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getQuarterAmount().add(tax).subtract(nonSymmetryTax.getFlatCapAnnual());
										} else if (nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getSemiAnnualAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getSemiAnnualAmount().add(tax).subtract(nonSymmetryTax.getFlatCapAnnual());
										} else if (nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getAnnualAmount().add(tax)) < 0) {
											weekTax = gtnTaxGrossDto.getAnnualAmount().add(tax).subtract(nonSymmetryTax.getFlatCapAnnual());
										}
										tax = tax.subtract(weekTax);
										isCapReached = true;
									}
||||||| d44ee34134... re #3933 Changes for Multiple TC in One Batch
							}
							
							if (tax.compareTo(BigDecimal.ZERO) > 0) {
								if (nonSymmetryTax.getFlatCapDaily().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_DAY)) {
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapDaily().compareTo(tax) <= 0) {
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapDaily());
										tax = tax.subtract(tmpTax);
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapDaily().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
										tax = BigDecimal.ZERO;
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapDaily().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
										tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapDaily());
										tax = tax.subtract(tmpTax);
									}
								} else if (nonSymmetryTax.getFlatCapWeekly().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_WEEKLY)) {
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapWeekly().compareTo(tax) <= 0) {
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapWeekly());
										tax = tax.subtract(tmpTax);
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapWeekly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
										tax = BigDecimal.ZERO;
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapWeekly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
										tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapWeekly());
										tax = tax.subtract(tmpTax);
									}
								} else if (nonSymmetryTax.getFlatCapBiWeekly().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_BIWEEKLY)) {
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapBiWeekly().compareTo(tax) <= 0) {
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapBiWeekly());
										tax = tax.subtract(tmpTax);
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
										tax = BigDecimal.ZERO;
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
										tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapBiWeekly());
										tax = tax.subtract(tmpTax);
									}
								} else if (nonSymmetryTax.getFlatCapMonthly().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_MONTHLY)) {
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapMonthly().compareTo(tax) <= 0) {
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapMonthly());
										tax = tax.subtract(tmpTax);
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
										tax = BigDecimal.ZERO;
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
										tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapMonthly());
										tax = tax.subtract(tmpTax);
									}
								} else if (nonSymmetryTax.getFlatCapSemiMonthly().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_SEMI_MONTHLY)) {
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapSemiMonthly().compareTo(tax) <= 0) {
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapSemiMonthly());
										tax = tax.subtract(tmpTax);
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
										tax = BigDecimal.ZERO;
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
										tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiMonthly());
										tax = tax.subtract(tmpTax);
									}
								} else if (nonSymmetryTax.getFlatCapSemiAnnual().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_SEMI_ANNUALLY)) {
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapSemiAnnual().compareTo(tax) <= 0) {
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapSemiAnnual());
										tax = tax.subtract(tmpTax);
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
										tax = BigDecimal.ZERO;
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
										tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiAnnual());
										tax = tax.subtract(tmpTax);
									}
								} else if (nonSymmetryTax.getFlatCapQuarterly().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_QUERTERLY)) {
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapQuarterly().compareTo(tax) <= 0) {
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapQuarterly());
										tax = tax.subtract(tmpTax);
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
										tax = BigDecimal.ZERO;
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
										tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapQuarterly());
										tax = tax.subtract(tmpTax);
									}
								} else if (nonSymmetryTax.getFlatCapAnnual().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_ANNUALLY)) {
									if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapAnnual().compareTo(tax) <= 0) {
										tmpTax = tax.subtract(nonSymmetryTax.getFlatCapAnnual());
										tax = tax.subtract(tmpTax);
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
										tax = BigDecimal.ZERO;
									} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
										tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapAnnual());
										tax = tax.subtract(tmpTax);
									}
=======
							} else if (nonSymmetryTax.getFlatCapWeekly().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_WEEKLY)) {
								if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapWeekly().compareTo(tax) <= 0) {
									tmpTax = tax.subtract(nonSymmetryTax.getFlatCapWeekly());
									tax = tax.subtract(tmpTax);
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapWeekly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
									tax = BigDecimal.ZERO;
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapWeekly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
									tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapWeekly());
									tax = tax.subtract(tmpTax);
								}
							} else if (nonSymmetryTax.getFlatCapBiWeekly().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_BIWEEKLY)) {
								if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapBiWeekly().compareTo(tax) <= 0) {
									tmpTax = tax.subtract(nonSymmetryTax.getFlatCapBiWeekly());
									tax = tax.subtract(tmpTax);
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
									tax = BigDecimal.ZERO;
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
									tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapBiWeekly());
									tax = tax.subtract(tmpTax);
								}
							} else if (nonSymmetryTax.getFlatCapMonthly().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_MONTHLY)) {
								if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapMonthly().compareTo(tax) <= 0) {
									tmpTax = tax.subtract(nonSymmetryTax.getFlatCapMonthly());
									tax = tax.subtract(tmpTax);
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
									tax = BigDecimal.ZERO;
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
									tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapMonthly());
									tax = tax.subtract(tmpTax);
								}
							} else if (nonSymmetryTax.getFlatCapSemiMonthly().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_SEMI_MONTHLY)) {
								if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapSemiMonthly().compareTo(tax) <= 0) {
									tmpTax = tax.subtract(nonSymmetryTax.getFlatCapSemiMonthly());
									tax = tax.subtract(tmpTax);
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
									tax = BigDecimal.ZERO;
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
									tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiMonthly());
									tax = tax.subtract(tmpTax);
								}
							} else if (nonSymmetryTax.getFlatCapSemiAnnual().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_SEMI_ANNUALLY)) {
								if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapSemiAnnual().compareTo(tax) <= 0) {
									tmpTax = tax.subtract(nonSymmetryTax.getFlatCapSemiAnnual());
									tax = tax.subtract(tmpTax);
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
									tax = BigDecimal.ZERO;
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
									tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiAnnual());
									tax = tax.subtract(tmpTax);
								}
							} else if (nonSymmetryTax.getFlatCapQuarterly().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_QUERTERLY)) {
								if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapQuarterly().compareTo(tax) <= 0) {
									tmpTax = tax.subtract(nonSymmetryTax.getFlatCapQuarterly());
									tax = tax.subtract(tmpTax);
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
									tax = BigDecimal.ZERO;
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
									tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapQuarterly());
									tax = tax.subtract(tmpTax);
								}
							} else if (nonSymmetryTax.getFlatCapAnnual().compareTo(BigDecimal.ZERO) > 0 && gtnData.getPayFrequncey().equals(PAY_FREQUENCY_ANNUALLY)) {
								if (gtnTaxGrossDto == null && nonSymmetryTax.getFlatCapAnnual().compareTo(tax) <= 0) {
									tmpTax = tax.subtract(nonSymmetryTax.getFlatCapAnnual());
									tax = tax.subtract(tmpTax);
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
									tax = BigDecimal.ZERO;
								} else if (gtnTaxGrossDto != null && nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
									tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapAnnual());
									tax = tax.subtract(tmpTax);
>>>>>>> parent of d44ee34134... re #3933 Changes for Multiple TC in One Batch
								}
							}
							
||||||| ecab656d31... re #3933 Changes for Non Symmetry Flat cap Fields
							
							if (gtnData.getEorBillingTaxFlatList() != null && !gtnData.getEorBillingTaxFlatList().isEmpty()) {
								GtnYtdTaxGrossDto gtnTaxGrossDto = gtnData.getEorBillingTaxFlatList().get(nonSymmetryTax.getTaxType());
								if (gtnTaxGrossDto.getAmount().compareTo(BigDecimal.ZERO) > 0) {
									if (gtnData.getPayFrequncey().equals(PAY_FREQUENCY_DAY)) {
										if (nonSymmetryTax.getFlatCapDaily().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
											tax = BigDecimal.ZERO;
										} else if (nonSymmetryTax.getFlatCapDaily().compareTo(gtnTaxGrossDto.getAmount().add(tax)) > 1) {
											tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapDaily());
											tax = tax.subtract(tmpTax);
										}
									} else if (gtnData.getPayFrequncey().equals(PAY_FREQUENCY_WEEKLY)) {
										if (nonSymmetryTax.getFlatCapWeekly().compareTo(BigDecimal.ZERO) > 0 && nonSymmetryTax.getFlatCapWeekly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
											tax = BigDecimal.ZERO;
										} else if (nonSymmetryTax.getFlatCapWeekly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 0) {
											tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapWeekly());
											tax = tax.subtract(tmpTax);
										}
									} else if (gtnData.getPayFrequncey().equals(PAY_FREQUENCY_BIWEEKLY)) {
										if (nonSymmetryTax.getFlatCapBiWeekly().compareTo(BigDecimal.ZERO) > 0 && nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
											tax = BigDecimal.ZERO;
										} else if (nonSymmetryTax.getFlatCapBiWeekly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 1) {
											tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapBiWeekly());
											tax = tax.subtract(tmpTax);
										}
									} else if (gtnData.getPayFrequncey().equals(PAY_FREQUENCY_MONTHLY)) {
										if (nonSymmetryTax.getFlatCapMonthly().compareTo(BigDecimal.ZERO) > 0 && nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
											tax = BigDecimal.ZERO;
										} else if (nonSymmetryTax.getFlatCapMonthly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 1) {
											tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapMonthly());
											tax = tax.subtract(tmpTax);
										}
									} else if (gtnData.getPayFrequncey().equals(PAY_FREQUENCY_SEMI_MONTHLY)) {
										if (nonSymmetryTax.getFlatCapSemiMonthly().compareTo(BigDecimal.ZERO) > 0 && nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
											tax = BigDecimal.ZERO;
										} else if (nonSymmetryTax.getFlatCapSemiMonthly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 1) {
											tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiMonthly());
											tax = tax.subtract(tmpTax);
										}
									} else if (gtnData.getPayFrequncey().equals(PAY_FREQUENCY_SEMI_ANNUALLY)) {
										if (nonSymmetryTax.getFlatCapSemiAnnual().compareTo(BigDecimal.ZERO) > 0 && nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
											tax = BigDecimal.ZERO;
										} else if (nonSymmetryTax.getFlatCapSemiAnnual().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 1) {
											tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapSemiAnnual());
											tax = tax.subtract(tmpTax);
										}
									} else if (gtnData.getPayFrequncey().equals(PAY_FREQUENCY_QUERTERLY)) {
										if (nonSymmetryTax.getFlatCapQuarterly().compareTo(BigDecimal.ZERO) > 0 && nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
											tax = BigDecimal.ZERO;
										} else if (nonSymmetryTax.getFlatCapQuarterly().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 1) {
											tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapQuarterly());
											tax = tax.subtract(tmpTax);
										}
									} else if (gtnData.getPayFrequncey().equals(PAY_FREQUENCY_ANNUALLY)) {
										if (nonSymmetryTax.getFlatCapAnnual().compareTo(BigDecimal.ZERO) > 0 && nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getAmount()) <= 0) {
											tax = BigDecimal.ZERO;
										} else if (nonSymmetryTax.getFlatCapAnnual().compareTo(gtnTaxGrossDto.getAmount().add(tax)) < 1) {
											tmpTax = gtnTaxGrossDto.getAmount().add(tax).subtract(nonSymmetryTax.getFlatCapAnnual());
											tax = tax.subtract(tmpTax);
										}
									}
								}
							}
							
=======
>>>>>>> parent of ecab656d31... re #3933 Changes for Non Symmetry Flat cap Fields
							calcPercent = BigDecimal.ZERO;
							calculateBy = GtnConstants.PAY_RATE_FLAT;
							calcPercent = nonSymmetryTax.getTaxRate();
						} else {
							// Per hour
							calculateBy = GtnConstants.STR_HOURS;
							calculatedOn = calculatedOn.compareTo(taxable) == 0 ? hours : BigDecimal.ZERO; 		 //Substitute Hours for calculation : Wage Base reached
							
							tax = (calculatedOn.multiply(nonSymmetryTax.getTaxRate())).setScale(2, RoundingMode.HALF_UP);
							calcPercent = BigDecimal.ZERO;
							calculateBy = GtnConstants.STR_HOURS;
							calcPercent = nonSymmetryTax.getTaxRate();
						}
						
						if ((nonSymmetryTax.getTaxTypeIdToReplace() == null || nonSymmetryTax.getTaxTypeIdToReplace() < 1) && nonSymmetryTax.getIsReplaceOtherLocalTax() == 0) {
							// no need to replace symmetry taxes. always insert new tax
							if (gtnData.getIsCombineTaxesForEmployee() == 1) {
								//addTaxes(gtnData, gtnNonSymmetryTaxData.getTaxType(), geoCode, taxable, calculatedOn, tax, gtnNonSymmetryTaxData.getTaxDescription(), calcPercent, calculateBy);
							} else {
								GtnCalculatedTaxData calculatedTax = new GtnCalculatedTaxData();
								calculatedTax.setTimecardHeaderId(gtnData.getTimecardHeaderId());
								calculatedTax.setTaxId(nonSymmetryTax.getTaxType());
								calculatedTax.setTaxGeoCode(geoCode);
								calculatedTax.setTaxGrossWages(taxable);
								calculatedTax.setTaxGrossSubjectWages(taxable);
								calculatedTax.setTaxSubjectWages(calculatedOn);
								calculatedTax.setTaxAmount(tax);
								calculatedTax.setTaxDescription(nonSymmetryTax.getTaxDescription());
								calculatedTax.setTaxPercentage(calcPercent);
								calculatedTax.setCalcBy(calculateBy);
								calculatedTax.setTaxTypeId(nonSymmetryTax.getTaxTypeId());
								calculatedTax.setIsHeadTax(nonSymmetryTax.getIsHeadTax());
                                calculatedTax.setWageBaseWeek(nonSymmetryTax.getWageBaseWeek());
								calculatedTax.setTaxPayType("");
								gtnData.getCalculatedTaxList().add(calculatedTax);
							}
						} else {
							boolean taxFound = false;
							
							List<GtnCalculatedTaxData> calculatedTaxList = gtnData.getCalculatedTaxList();
							
							if (calculatedTaxList != null && !calculatedTaxList.isEmpty()) {
								// locate symmetry calculated tax and replace
								
								for (GtnCalculatedTaxData calculatedTax : calculatedTaxList) {
									calculatedTax.setTaxTypeId(nonSymmetryTax.getTaxTypeId());
									if (nonSymmetryTax.getReplaceTaxType() != null
											&& calculatedTax.getTaxId().equals(nonSymmetryTax.getReplaceTaxType())
											&& nonSymmetryTax.getIsReplaceOtherLocalTax() == 0
											&& (!GtnConstants.PAY_TYPE_SUP.equals(calculatedTax.getTaxPayType()) 
													|| GtnConstants.STATE_PR.equalsIgnoreCase(nonSymmetryTax.getState()))) {
										
										// Force to Resident/Specified State
										if (StringUtils.isNotBlank(gtnData.getSutaStateCode()) && gtnData.getSutaStateCode().equals(state)
												&& (nonSymmetryTax.getTaxType().contains("-SDI-")
								                 		|| nonSymmetryTax.getTaxType().equals(GtnConstants.TAX_CODE_ER_POP)
								                 		|| nonSymmetryTax.getTaxType().contains("-ER_CAT-")
								              			|| nonSymmetryTax.getTaxType().contains("-ER_SDI-")
								              			|| nonSymmetryTax.getTaxType().contains("-ER_TDI-")
								              			|| nonSymmetryTax.getTaxType().contains("-FLI-")
								              			|| nonSymmetryTax.getTaxType().contains("-SUI-")
								            			|| nonSymmetryTax.getTaxType().contains("-ER_SUTA-")
								            			|| nonSymmetryTax.getTaxType().contains("-ER_SUTA_SC"))) {
											
											calculatedTax.setTaxGrossWages(taxable);
											calculatedTax.setTaxGrossSubjectWages(taxable);
											calculatedTax.setTaxSubjectWages(calculatedOn);
										}
										
										calculatedTax.setTaxId(nonSymmetryTax.getTaxType());
										calculatedTax.setTaxAmount(tax);
										calculatedTax.setTaxTypeId(nonSymmetryTax.getTaxTypeId());
						
										
										if (tax.compareTo(BigDecimal.ZERO) > 0) {
											//Only set if Taxes not being zeroed out
			    							taxFound = true;
			    							break;
										}
									} else if (nonSymmetryTax.getIsReplaceOtherLocalTax() == 1) {
										String nsStr = "X";
										String taxStr = "Y";
										int pos = -1;
										
										if (!nonSymmetryTax.getTaxType().substring(0, 2).equals(GtnConstants.STR_ZERO)    // Exclude Federal taxes
												&& nonSymmetryTax.getTaxType().substring(0, 2).equals(calculatedTax.getTaxId().substring(0, 2)) // AND ensure same State
												&& !calculatedTax.getTaxId().substring(3, 11).equals("000-0000") // AND only Local taxes
												&& calculatedTax.getTaxId().contains("-EIT-") // AND PA EIT is the only tax to exclude at this time
												&& ((nonSymmetryTax.getTaxType().contains("-ER_") && calculatedTax.getTaxId().contains("-ER_")) // AND either employee
														|| (!nonSymmetryTax.getTaxType().contains("-ER_") && !calculatedTax.getTaxId().contains("-ER_")))) {  //  OR employer taxes
											
											if (GtnConstants.RESIDENT_LOCATION.equals(nonSymmetryTax.getCalculatedOn()) || "NL".equals(nonSymmetryTax.getCalculatedOn())) {
												// RESIDENT LOCATION OR NON RESIDNENT LOCATION
												taxStr = "X";
											} else if ((GtnConstants.RESIDENT_CITY.equals(nonSymmetryTax.getCalculatedOn())  || "NC".equals(nonSymmetryTax.getCalculatedOn())) 
													&& gtnData.getTaxDescription().contains(nonSymmetryTax.getCity())) {
												// RESIDENT CITY OR NON-RESIDENT CITY 
												 nsStr = "MATCH";
		    	    							 taxStr = "MATCH";
											} else if (GtnConstants.RESIDENT_COUNTY.equals(nonSymmetryTax.getCalculatedOn())  || "NO".equals(nonSymmetryTax.getCalculatedOn())) {
												// RESIDENT COUNTY OR NON-RESIDENT COUNTY 
												String resStr = gtnData.getResLocationCode().substring(3);
												pos = resStr.indexOf(ApplicationConstants.HYPHEN);
												
												if (pos > 0) {
													resStr = resStr.substring(0, pos); // Res County Code
												}
												
												nsStr = nonSymmetryTax.getTaxType().substring(3);
												pos = nsStr.indexOf(ApplicationConstants.HYPHEN);
												
												if (pos > 0) {
													nsStr = nsStr.substring(0, pos); // Non  Symmetry Tax  County Code
												}
												
												taxStr = calculatedTax.getTaxId().substring(3);
												pos = taxStr.indexOf(ApplicationConstants.HYPHEN);
												
												if (pos > 0) {
													taxStr = taxStr.substring(0, pos); // Calculated Tax County Code
												}
												
												if ((GtnConstants.RESIDENT_COUNTY.equals(nonSymmetryTax.getCalculatedOn()) && !nsStr.equals(resStr))
														|| ("NO".equals(nonSymmetryTax.getCalculatedOn()) && nsStr.equals(resStr))) {
													nsStr = "X";
												}
											}
										}
										
										 if (nsStr.equalsIgnoreCase(taxStr) 
												 && ((!nonSymmetryTax.getTaxType().contains("-ER_") && !calculatedTax.getTaxId().contains("-ER_"))
														 || (nonSymmetryTax.getTaxType().contains("-ER_") && calculatedTax.getTaxId().contains("-ER_")))) {
											 	// Zero other Local Tax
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
									calculatedTax.setTimecardHeaderId(gtnData.getTimecardHeaderId());
									calculatedTax.setTaxId(nonSymmetryTax.getTaxType());
									calculatedTax.setTaxGeoCode(geoCode);
									calculatedTax.setTaxGrossWages(taxable);
									calculatedTax.setTaxGrossSubjectWages(taxable);
									calculatedTax.setTaxSubjectWages(calculatedOn);
									calculatedTax.setTaxAmount(tax);
									calculatedTax.setTaxDescription(nonSymmetryTax.getTaxDescription());
									calculatedTax.setTaxPercentage(calcPercent);
									calculatedTax.setCalcBy(calculateBy);
									calculatedTax.setIsAllowOptOut(nonSymmetryTax.getIsAllowOptOut());
									calculatedTax.setIsHeadTax(nonSymmetryTax.getIsHeadTax());
									calculatedTax.setTaxTypeId(nonSymmetryTax.getTaxTypeId());
									gtnData.getCalculatedTaxList().add(calculatedTax);
								}
							}
						}
						
						if (!nonSymmetryTax.getCountry().equals(GtnConstants.CNTRY_US) && !nonSymmetryTax.getCountry().equals(GtnConstants.CNTRY_USA) && nonSymmetryTax.getIsCreditFWT() == 1) {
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
										
										break;
									}
								}
							}

						}
					}
				}
			}
		}
		logger.info("calculateNonSymmetryTaxes - Completed");
	}
	
	private static BigDecimal findWagesForNY(String state, String county, String feature,
			List<GtnGrossDataDetail> locationGrossDetails, Integer isBasedOnWorkedHours) {
		BigDecimal wages = BigDecimal.ZERO;
		for (GtnGrossDataDetail gtnGrossDataDetail : locationGrossDetails) {
			if (gtnGrossDataDetail.getLocationCode().substring(0, 2).compareTo(state) == 0 && 
					(gtnGrossDataDetail.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) &&
					(gtnGrossDataDetail.getLocationCode().substring(7).compareTo(feature) == 0 || feature.compareTo(GtnConstants.STR_3_ZERO) == 0 || feature.compareTo(GtnConstants.STR_4_ZERO) == 0 || feature.compareTo(GtnConstants.STR_5_ZERO) == 0) 
					) {
				// Tax Found
				if (isBasedOnWorkedHours == 1) {
					wages = wages.add(gtnGrossDataDetail.getWages().subtract(gtnGrossDataDetail.getNonWorkedWages()));
				} else {
					wages = wages.add(gtnGrossDataDetail.getWages());
				}
			}
		}
		return wages;
	}

	private static BigDecimal findCityHours(String state, String county, String city, List<GtnGrossDataDetail> locationGrossDetails, Integer isBasedOnWorkedHours) {
		BigDecimal hours = BigDecimal.ZERO;
		for (GtnGrossDataDetail gtnGrossDataDetail : locationGrossDetails) {
			if (gtnGrossDataDetail.getLocationCode().substring(0, 2).compareTo(state) == 0 && 
					(gtnGrossDataDetail.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) &&
					gtnGrossDataDetail.getWorkCity().equalsIgnoreCase(city)) {
				//Tax Found
				if (isBasedOnWorkedHours == 1) {
					hours = hours.add(gtnGrossDataDetail.getHours().subtract(gtnGrossDataDetail.getNonWorkedHours()));
				} else {
					hours = hours.add(gtnGrossDataDetail.getHours());
				}
			}
		}
		return hours;
	}

	private static BigDecimal findCityWages(String state, String county, String city, List<GtnGrossDataDetail> locationGrossDetails, Integer isBasedOnWorkedHours) {
		BigDecimal wages = BigDecimal.ZERO;
		for (GtnGrossDataDetail gtnGrossDataDetail : locationGrossDetails) {
			if (gtnGrossDataDetail.getLocationCode().substring(0, 2).compareTo(state) == 0 && 
					(gtnGrossDataDetail.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) &&
					gtnGrossDataDetail.getWorkCity().equalsIgnoreCase(city)) {
				//Tax Found
				if (isBasedOnWorkedHours == 1) {
					wages = wages.add(gtnGrossDataDetail.getWages().subtract(gtnGrossDataDetail.getNonWorkedWages()));
				} else {
					wages = wages.add(gtnGrossDataDetail.getWages());
				}
			}
		}
		return wages;
	}

	private static BigDecimal findHours(String state, String county, String feature, List<GtnGrossDataDetail> locationGrossDetails, Integer isBasedOnWorkedHours) {
		BigDecimal hours = BigDecimal.ZERO;
		for (GtnGrossDataDetail gtnGrossDataDetail : locationGrossDetails) {
			if (gtnGrossDataDetail.getLocationCode().substring(0, 2).compareTo(state) == 0 && 
					(gtnGrossDataDetail.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) &&
					(gtnGrossDataDetail.getLocationCode().substring(7).compareTo(feature) == 0 || feature.compareTo(GtnConstants.STR_3_ZERO) == 0 || feature.compareTo(GtnConstants.STR_4_ZERO) == 0 || feature.compareTo(GtnConstants.STR_5_ZERO) == 0) &&
					(gtnGrossDataDetail.getIsSupplementalPay() == 0)) {
				// Tax Found
				if (isBasedOnWorkedHours == 1) {
					hours = hours.add(gtnGrossDataDetail.getHours().subtract(gtnGrossDataDetail.getNonWorkedHours()));
				} else {
					hours = hours.add(gtnGrossDataDetail.getHours());
				}
			}
		}
		return hours;
	}

	public static BigDecimal findWages(String state, String county, String feature, List<GtnGrossDataDetail> locationGrossDetails, Integer isBasedOnWorkedHours) {
		BigDecimal wages = BigDecimal.ZERO;
		for (GtnGrossDataDetail gtnGrossDataDetail : locationGrossDetails) {
			if (gtnGrossDataDetail.getLocationCode().substring(0, 2).compareTo(state) == 0 && 
					(gtnGrossDataDetail.getLocationCode().substring(3, 6).compareTo(county) == 0 || county.compareTo(GtnConstants.STR_3_ZERO) == 0) &&
					(gtnGrossDataDetail.getLocationCode().substring(7).compareTo(feature) == 0 || feature.compareTo(GtnConstants.STR_3_ZERO) == 0 || feature.compareTo(GtnConstants.STR_4_ZERO) == 0 || feature.compareTo(GtnConstants.STR_5_ZERO) == 0) &&
					(gtnGrossDataDetail.getIsSupplementalPay() == 0)) {
				// Tax Found
				if (isBasedOnWorkedHours == 1) {
					wages = wages.add(gtnGrossDataDetail.getWages().subtract(gtnGrossDataDetail.getNonWorkedWages()));
				} else {
					wages = wages.add(gtnGrossDataDetail.getWages());
				}
			}
		}
		return wages;
	}

	private static BigDecimal findLocationHours(Integer locationId, List<GtnGrossDataDetail> locationGrossDetails, Integer isBasedOnWorkedHours) {
		BigDecimal hours = BigDecimal.ZERO;
		for (GtnGrossDataDetail grossDataDetail : locationGrossDetails) {
			if (grossDataDetail.getLocationId() != null && grossDataDetail.getLocationId() == locationId) {
				if (isBasedOnWorkedHours == 1) {
					hours = hours.add(grossDataDetail.getHours().subtract(grossDataDetail.getNonWorkedHours()));
				} else {
					hours = hours.add(grossDataDetail.getHours());
				}
				
			}
		}
		return hours;
	}

	private static BigDecimal findLocationWages(Integer locationId, List<GtnGrossDataDetail> locationGrossDetails, Integer isBasedOnWorkedHours) {
		BigDecimal wages = BigDecimal.ZERO;
		for (GtnGrossDataDetail grossDataDetail : locationGrossDetails) {
			if (grossDataDetail.getLocationId() != null && grossDataDetail.getLocationId() == locationId) {
				if (isBasedOnWorkedHours == 1) {
					wages = wages.add(grossDataDetail.getWages().subtract(grossDataDetail.getNonWorkedWages()));
				} else {
					wages = wages.add(grossDataDetail.getWages());
				}
				
			}
		}
		return wages;
	}
	
	private static boolean getStateUnregisteredCorp(String state, List<String> unregisteredCorps) {
		
		if (unregisteredCorps != null && !unregisteredCorps.isEmpty()) {
			for (String unRegisterState : unregisteredCorps) {
				if (state.equals(unRegisterState)) {
					return true;
				}
			}
		}
		return false;
	}

	

	private static BigDecimal getCalculatedOnAmount(GtnGrossData gtnData, GtnNonSymmetryTaxDataDto gtnNonSymmetryTaxData, BigDecimal calcOn) {
		logger.info("getCalculatedOnAmount - Started");
		
		if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_DAY)) {
			
			if (gtnNonSymmetryTaxData.getWageBaseDay().compareTo(BigDecimal.ZERO) > 0 
					&& gtnNonSymmetryTaxData.getWageBaseDay().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseDay();
			}
			calcOn = getCalculatedOnMtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_WEEKLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumWeek().compareTo(BigDecimal.ZERO) > 0 
					&& gtnNonSymmetryTaxData.getWageMinimumWeek().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			} 
			
			if (gtnNonSymmetryTaxData.getWageBaseWeek().compareTo(BigDecimal.ZERO) > 0 
					&& gtnNonSymmetryTaxData.getWageBaseWeek().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseWeek();
			}
			calcOn = getCalculatedOnMtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_BIWEEKLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumByWeekly().compareTo(BigDecimal.ZERO) > 0 
					&& gtnNonSymmetryTaxData.getWageMinimumByWeekly().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			if (gtnNonSymmetryTaxData.getWageBaseByWeekly().compareTo(BigDecimal.ZERO) > 0 
					&& gtnNonSymmetryTaxData.getWageBaseByWeekly().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseByWeekly();
			}
			calcOn = getCalculatedOnMtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_SEMI_MONTHLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumSemiMonthly().compareTo(BigDecimal.ZERO) > 0 
					&& gtnNonSymmetryTaxData.getWageMinimumSemiMonthly().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			if (gtnNonSymmetryTaxData.getWageBaseSemiMonthly().compareTo(BigDecimal.ZERO) > 0 
					&& gtnNonSymmetryTaxData.getWageBaseSemiMonthly().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseSemiMonthly();
			}
			calcOn = getCalculatedOnMtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_MONTHLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumMonthly().compareTo(BigDecimal.ZERO) > 0 
					&& gtnNonSymmetryTaxData.getWageMinimumMonthly().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			calcOn = getCalculatedOnMtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnQtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_QUERTERLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumQuarterly().compareTo(BigDecimal.ZERO) > 0 
					&& gtnNonSymmetryTaxData.getWageMinimumQuarterly().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			if (gtnNonSymmetryTaxData.getWageBaseQuarterly().compareTo(BigDecimal.ZERO) > 0 
					&& gtnNonSymmetryTaxData.getWageBaseQuarterly().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseQuarterly();
			}
			calcOn = getCalculatedOnQtd(gtnData, gtnNonSymmetryTaxData, calcOn);
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else if (gtnData.getPayFrequncey().equals(GtnConstants.PAY_FREQUENCY_SEMI_ANNUALLY)) {
			
			if (gtnNonSymmetryTaxData.getWageMinimumSemiAnnual().compareTo(BigDecimal.ZERO) > 0 
					&& gtnNonSymmetryTaxData.getWageMinimumSemiAnnual().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			if (gtnNonSymmetryTaxData.getWageBaseSemiAnnual().compareTo(BigDecimal.ZERO) > 0 
					&& gtnNonSymmetryTaxData.getWageBaseSemiAnnual().compareTo(calcOn) < 0) {
				calcOn = gtnNonSymmetryTaxData.getWageBaseSemiAnnual();
			}
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
		} else {
			if (gtnNonSymmetryTaxData.getWageMinimumAnnual().compareTo(BigDecimal.ZERO) > 0 
					&& gtnNonSymmetryTaxData.getWageMinimumAnnual().compareTo(calcOn) > 0) {
				return BigDecimal.ZERO;
			}
			calcOn = getCalculatedOnYtd(gtnData, gtnNonSymmetryTaxData, calcOn);
		}
		logger.info("getCalculatedOnAmount - Completed");
		return calcOn;
	}

	private static BigDecimal getCalculatedOnYtd(GtnGrossData gtnData, GtnNonSymmetryTaxDataDto gtnNonSymmetryTaxData, BigDecimal calcOn) {
		logger.info("getCalculatedOnYtd - Started");
		
		if (gtnNonSymmetryTaxData.getWageBaseAnnual().compareTo(BigDecimal.ZERO) > 0 
				&& gtnNonSymmetryTaxData.getWageBaseAnnual().compareTo(calcOn.add(getYtdCalculatedOn(gtnNonSymmetryTaxData.getTaxType(), gtnData))) < 0) {
			if (gtnNonSymmetryTaxData.getWageBaseAnnual().compareTo(getYtdCalculatedOn(gtnNonSymmetryTaxData.getTaxType(), gtnData)) <= 0) {
				calcOn = BigDecimal.ZERO;
			} else {
				calcOn = gtnNonSymmetryTaxData.getWageBaseAnnual().subtract(getYtdCalculatedOn(gtnNonSymmetryTaxData.getTaxType(), gtnData));
				if (calcOn.compareTo(BigDecimal.ZERO) < 0) {
					calcOn = BigDecimal.ZERO;
				}
			}
		}
		logger.info("getCalculatedOnYtd - Completed");
		return calcOn;
	}
	
	public static void clearMtdTaxes(GtnGrossData gtnData) {
		logger.info("clearMtdTaxes - Started");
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
		
		gtnData.setMtdStateTaxGross(new HashMap<String, GtnGrossYtdData>());
		
		logger.info("clearMtdTaxes - Completed");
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
			gtnData.setQtdStateTaxGross(new HashMap<String, GtnGrossYtdData>());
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
				
				Map<String, GtnGrossYtdData> mtdStateTaxGrosses = gtnData.getMtdStateTaxGross();
				
				if (mtdStateTaxGrosses != null && mtdStateTaxGrosses.containsKey(gtnCalculatedTaxData.getTaxId())) {
					// If tax found, update the tax					
					GtnGrossYtdData mtdStateGrossData = mtdStateTaxGrosses.get(gtnCalculatedTaxData.getTaxId());
					
					mtdStateGrossData.setCalculatedOn(mtdStateGrossData.getCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					mtdStateGrossData.setTaxable(mtdStateGrossData.getTaxable().add(gtnCalculatedTaxData.getTaxGrossWages()));
					mtdStateGrossData.setTaxes(mtdStateGrossData.getTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
					
				} else { 	
					// If tax not found, new tax add to list
					GtnGrossYtdData mtdStateGrossData = new GtnGrossYtdData();
					mtdStateGrossData.setCalculatedOn(gtnCalculatedTaxData.getTaxSubjectWages());
					mtdStateGrossData.setTaxable(gtnCalculatedTaxData.getTaxGrossWages());
					mtdStateGrossData.setTaxes(gtnCalculatedTaxData.getTaxAmount());
					mtdStateGrossData.setTaxCode(gtnCalculatedTaxData.getTaxId());
					mtdStateTaxGrosses.put(mtdStateGrossData.getTaxCode(), mtdStateGrossData);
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
				
				Map<String, GtnGrossYtdData> qtdStateTaxGrosses = gtnData.getQtdStateTaxGross();
				
				if (qtdStateTaxGrosses != null && qtdStateTaxGrosses.containsKey(gtnCalculatedTaxData.getTaxId())) {
					// If tax found, update the tax					
					GtnGrossYtdData qtdStateGrossData = qtdStateTaxGrosses.get(gtnCalculatedTaxData.getTaxId());
					
					qtdStateGrossData.setCalculatedOn(qtdStateGrossData.getCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					qtdStateGrossData.setTaxable(qtdStateGrossData.getTaxable().add(gtnCalculatedTaxData.getTaxGrossWages()));
					qtdStateGrossData.setTaxes(qtdStateGrossData.getTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
					
				} else { 	
					// If tax not found, new tax add to list
					GtnGrossYtdData qtdStateGrossData = new GtnGrossYtdData();
					qtdStateGrossData.setCalculatedOn(gtnCalculatedTaxData.getTaxSubjectWages());
					qtdStateGrossData.setTaxable(gtnCalculatedTaxData.getTaxGrossWages());
					qtdStateGrossData.setTaxes(gtnCalculatedTaxData.getTaxAmount());
					qtdStateGrossData.setTaxCode(gtnCalculatedTaxData.getTaxId());
					qtdStateTaxGrosses.put(qtdStateGrossData.getTaxCode(), qtdStateGrossData);
				}
			} 
		}
	}
	
	
	public static void updateYtdTaxes(GtnGrossData gtnData) {
		
		//State and Local Taxes
		for (GtnCalculatedTaxData gtnCalculatedTaxData : gtnData.getCalculatedTaxList()) {
			
			if (gtnCalculatedTaxData.getTaxId().substring(0, 2).equals(GtnConstants.STR_ZERO)) {
				//Federal Taxes
				if (gtnCalculatedTaxData.getTaxId().equals(GtnConstants.TAX_CODE_FIT)) {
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
				
				Map<String, GtnGrossYtdData> ytdStateTaxGrosses = gtnData.getYtdStateTaxGross();
				
				if (ytdStateTaxGrosses != null && ytdStateTaxGrosses.containsKey(gtnCalculatedTaxData.getTaxId())) {
					// If tax found, update the tax					
					GtnGrossYtdData ytdStateGrossData = ytdStateTaxGrosses.get(gtnCalculatedTaxData.getTaxId());
					
					ytdStateGrossData.setCalculatedOn(ytdStateGrossData.getCalculatedOn().add(gtnCalculatedTaxData.getTaxSubjectWages()));
					ytdStateGrossData.setTaxable(ytdStateGrossData.getTaxable().add(gtnCalculatedTaxData.getTaxGrossWages()));
					ytdStateGrossData.setTaxes(ytdStateGrossData.getTaxes().add(gtnCalculatedTaxData.getTaxAmount()));
					
				} else { 	
					// If tax not found, new tax add to list
					GtnGrossYtdData ytdStateGrossData = new GtnGrossYtdData();
					ytdStateGrossData.setCalculatedOn(gtnCalculatedTaxData.getTaxSubjectWages());
					ytdStateGrossData.setTaxable(gtnCalculatedTaxData.getTaxGrossWages());
					ytdStateGrossData.setTaxes(gtnCalculatedTaxData.getTaxAmount());
					ytdStateGrossData.setTaxCode(gtnCalculatedTaxData.getTaxId());
					ytdStateTaxGrosses.put(ytdStateGrossData.getTaxCode(), ytdStateGrossData);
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
		
		Map<String, GtnGrossYtdData> mtdStateTaxes = gtnData.getMtdStateTaxGross();
		
		if (mtdStateTaxes.containsKey(locTaxCode)) {
			return mtdStateTaxes.get(locTaxCode).getCalculatedOn();
		}		
		return BigDecimal.ZERO;
	}
	
	public static BigDecimal getQtdCalculatedOn(GtnGrossData gtnData, String locTaxCode) {
		
		Map<String, GtnGrossYtdData> qtdStateTaxes = gtnData.getQtdStateTaxGross();
		if (qtdStateTaxes.containsKey(locTaxCode)) {
			return qtdStateTaxes.get(locTaxCode).getCalculatedOn();
		}	
		return BigDecimal.ZERO;
	}
	
	public static BigDecimal getQtdTaxes(GtnGrossData gtnData, String locTaxCode) {
		
		Map<String, GtnGrossYtdData> qtdStateTaxes = gtnData.getQtdStateTaxGross();
		if (qtdStateTaxes.containsKey(locTaxCode)) {
			return qtdStateTaxes.get(locTaxCode).getTaxes();
		}	
		return BigDecimal.ZERO;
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
			Map<String, GtnGrossYtdData> ytdStateTaxes = gtnData.getYtdStateTaxGross();
			
			if (ytdStateTaxes.containsKey(taxType)) {
				return ytdStateTaxes.get(taxType).getCalculatedOn();
			}	
		}
		return ytd;
	}
	
	/*private static void addTaxes(GtnGrossData gtnData, String taxType, String geoCode, BigDecimal taxable, BigDecimal calculatedOn, BigDecimal tax, String taxDescription, BigDecimal calcPercent, String calculateBy) {
		
		
		for (GtnCalculatedTaxData gtnCalculatedTaxData : gtnData.getCalculatedTaxList()) {
			if (gtnCalculatedTaxData.getTaxId().equals(taxType) && gtnCalculatedTaxData.getTaxGeoCode().equals(geoCode) && gtnCalculatedTaxData.getTaxPayType().equals(taxDescription)) {
				gtnCalculatedTaxData.setTaxGrossWages(gtnCalculatedTaxData.getTaxGrossWages().add(taxable));
				gtnCalculatedTaxData.setTaxSubjectWages(gtnCalculatedTaxData.getTaxSubjectWages().add(calculatedOn));
				gtnCalculatedTaxData.setTaxAmount(gtnCalculatedTaxData.getTaxAmount().add(tax));
				gtnCalculatedTaxData.setTaxPercentage(calcPercent);
			}
		}
		//TODO if 
	}*/

	private static BigDecimal findWagesForCountry(String country, GtnGrossData gtnData, Integer isBasedOnWorkedHours) {
		BigDecimal wages = BigDecimal.ZERO;
		
		if (GtnConstants.CNTRY_CA.equalsIgnoreCase(country) || GtnConstants.CNTRY_CAN.equalsIgnoreCase(country)) {
			return gtnData.getCanadaFedWages(); // Verify Line #1393
		}
		for (GtnGrossDataDetail gtnGrossDataDetail : gtnData.getLocationGrossDetails()) {
			if (gtnGrossDataDetail.getCountry().compareTo(country) == 0) {
				if (isBasedOnWorkedHours == 1) {
					return gtnGrossDataDetail.getWages().subtract(gtnGrossDataDetail.getNonWorkedWages());
				} else {
					return gtnGrossDataDetail.getWages();
				}
				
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
		gtnData.setCanadaFedWages(BigDecimal.ZERO);
		
		gtnData.setLocationGrossDetails(new ArrayList<GtnGrossDataDetail>());
		gtnData.setStateGrossDetails(new ArrayList<GtnStateGrossDataDetails>());
		gtnData.setStateSuppGrossDetails(new ArrayList<GtnStateGrossDataDetails>());
	}
	
	public static BigDecimal getTaxRateIfAny(GtnGrossData gtnData, String taxId, String payType) {
		
		BigDecimal taxRate = null;
		
		if (taxId.endsWith("-000-0000-ER_FUTA-000")) {
			taxRate = gtnData.getFutaRate().multiply(new BigDecimal("100"));
		} else if (taxId.endsWith("-000-0000-ER_FUTA-SUP")) {
			taxRate = getFcrRate(gtnData, taxId.substring(0, 2)).multiply(new BigDecimal("100"));
		} else if (taxId.endsWith("-000-0000-ER_SUTA-000")) {
			taxRate = getSutaRate(gtnData, taxId.substring(0, 2)).multiply(new BigDecimal("100"));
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

	public static BigDecimal getStateGrossWages(GtnGrossData gtnData, String state) {
		
		for (GtnStateGrossDataDetails stateGrossDto : gtnData.getStateGrossDetails()) {
			if (state.equals(stateGrossDto.getStateCode())) {
				return stateGrossDto.getStateWages();
			}
		}
		
		return BigDecimal.ZERO;
	}
	
	public static String getTransitCode(GtnGrossData gtnData, String state, String county, String feature) {
		for (GtnGrossDataDetail locCodeDto : gtnData.getLocationGrossDetails()) {
			if (locCodeDto.getLocationCode().substring(0, 2).equals(state)
					&& (locCodeDto.getLocationCode().substring(3, 6).equals(county) || county.equals("000"))
					&& (feature.equals("000") || feature.equals("0000") || feature.equals("00000") || locCodeDto.getLocationCode().substring(7).equals(feature))) {
				// Transit Code found
				return locCodeDto.getTransitCode();
			}
		}
		return ApplicationConstants.EMPTY_STRING;
	}
	
	public static String getTransitCodeLocationCode(GtnGrossData gtnData, String state, String transitCode) {
		for (GtnGrossDataDetail locCodeDto : gtnData.getLocationGrossDetails()) {
			if (locCodeDto.getLocationCode().substring(0, 2).equals(state)
					&& transitCode.equals(locCodeDto.getTransitCode())) {
				// Transit Code found
				return locCodeDto.getLocationCode();
			}
		}
		return ApplicationConstants.EMPTY_STRING;
	}
	
	
	// Returns Er-POP location 
	public static String getErPopLocation(GtnGrossData gtnData, String stateCode, String fullLocation, boolean isBasedOnWorkLocation) {
		if (!isBasedOnWorkLocation && stateCode.equals(gtnData.getResStateCode())) {
			return gtnData.getResLocationCode();
		}
	
		for (GtnGrossDataDetail locCodeDto : gtnData.getLocationGrossDetails()) {
			if (locCodeDto.getLocationCode().substring(0, 2).equals(stateCode)) {
				return locCodeDto.getLocationCode();
			}
		}
		
		if (isBasedOnWorkLocation && stateCode.equals(gtnData.getResStateCode())) {
			return gtnData.getResLocationCode();
		}
		return fullLocation;
	}
	
	
	// Returns MCMT location 
	public static String getErPopMcMtLocation(GtnGrossData gtnData, String stateCode, String fullLocation) {
		for (GtnGrossDataDetail locCodeDto : gtnData.getLocationGrossDetails()) {
			String countyCode = locCodeDto.getLocationCode().substring(3, 6);
			// Must be in a MCTMT County
			if (locCodeDto.getLocationCode().substring(0, 2).equals(stateCode) 
					&& (countyCode.equals("005")
							|| countyCode.equals("005")
							|| countyCode.equals("027")
							|| countyCode.equals("047")
							|| countyCode.equals("059")
							|| countyCode.equals("061")
							|| countyCode.equals("071")
							|| countyCode.equals("081")
							|| countyCode.equals("085")
							|| countyCode.equals("087")
							|| countyCode.equals("119")
							|| countyCode.equals("103"))) {
				return locCodeDto.getLocationCode();
			}
		}
		
		return null;
	}
	
	// Get Mtd taxes
	public static BigDecimal getMtdTaxes(GtnGrossData gtnData, String locTaxCode) {
		
		Map<String, GtnGrossYtdData> mtdStateTaxes = gtnData.getMtdStateTaxGross();
		if (mtdStateTaxes.containsKey(locTaxCode)) {
			return mtdStateTaxes.get(locTaxCode).getTaxes();
		}		
		return BigDecimal.ZERO;
	}
	
	// Get Mtd taxes
	public static GtnGrossYtdData getMtdTaxDto(GtnGrossData gtnData, String locTaxCode) {
		Map<String, GtnGrossYtdData> mtdStateTaxes = gtnData.getMtdStateTaxGross();
		if (mtdStateTaxes.containsKey(locTaxCode)) {
			return mtdStateTaxes.get(locTaxCode);
		}		
		return new GtnGrossYtdData();
	}
	
	// This method gives Mtd taxes which we have overridden
	public static MtdLocalTaxLimitData getMtdLocalTaxLimits(GtnGrossData gtnData, String localTaxCode) {
		Map<String, MtdLocalTaxLimitData> mtdLocalTaxes = gtnData.getMtdLocalTaxes();
		if (mtdLocalTaxes != null) {
			return mtdLocalTaxes.get(localTaxCode);
		} 
		
		return null;
	}
	
	
	public static void addYtdGrossForEmployee(GtnGrossData gtnData, GtnYtdTaxGrossDto ytdGross) {
		logger.info("addYtdGrossForEmployee - Started");
		if (ytdGross.getTaxType().substring(0, 2).equals(STR_ZERO)) {
			// FED TAX
			if (TAX_CODE_FIT.equals(ytdGross.getTaxType())) {
				if (ytdGross.getIsSupplemental() == 1) {
					gtnData.setYtdFitSupplementalWages(ytdGross.getTaxable());
				}
				else {
					gtnData.setYtdFitTaxes(ytdGross.getAmount());
					gtnData.setYtdFitWages(ytdGross.getTaxable());
					gtnData.setYtdFitCalculatedOn(ytdGross.getTaxable());
				}
			} else if (TAX_CODE_FUTA.equals(ytdGross.getTaxType())) {
				
				gtnData.setYtdErFutaTaxes(ytdGross.getAmount());
				gtnData.setYtdErFutaWages(ytdGross.getTaxable());
				gtnData.setYtdErFutaCalculatedOn(ytdGross.getCalculatedOn());
				
			} else if (TAX_CODE_FUTA_SUPP.equals(ytdGross.getTaxType())) {
				
				gtnData.setYtdErFutaSupTaxes(ytdGross.getAmount());
				gtnData.setYtdErFutaSupWages(ytdGross.getTaxable());
				gtnData.setYtdErFutaSupCalculatedOn(ytdGross.getCalculatedOn());
				
			} else if (ytdGross.getTaxType().contains(STR_FICA)) {
				
				if (TAX_CODE_FICA.equals(ytdGross.getTaxType())) {
					gtnData.setYtdFicaTaxes(ytdGross.getAmount());
					gtnData.setYtdFicaWages(ytdGross.getTaxable());
					gtnData.setYtdFicaCalculatedOn(ytdGross.getCalculatedOn());
				} else {
					gtnData.setYtdErFicaTaxes(ytdGross.getAmount());
					gtnData.setYtdErFicaWages(ytdGross.getTaxable());
					gtnData.setYtdErFicaCalculatedOn(ytdGross.getCalculatedOn());
				}
				
			} else if (ytdGross.getTaxType().contains(STR_MEDI)) {
				
				if (TAX_CODE_MEDICARE.equals(ytdGross.getTaxType())) {
					gtnData.setYtdMediTaxes(ytdGross.getAmount());
					gtnData.setYtdMediWages(ytdGross.getTaxable());
					gtnData.setYtdMediCalculatedOn(ytdGross.getCalculatedOn());
				} else if (TAX_CODE_MEDICARE2.equals(ytdGross.getTaxType())) {
					gtnData.setYtdMedi2Taxes(ytdGross.getAmount());
					gtnData.setYtdMedi2Wages(ytdGross.getTaxable());
					gtnData.setYtdMedi2CalculatedOn(ytdGross.getCalculatedOn());
				} else {
					gtnData.setYtdErMediTaxes(ytdGross.getAmount());
					gtnData.setYtdErMediWages(ytdGross.getTaxable());
					gtnData.setYtdErMediCalculatedOn(ytdGross.getCalculatedOn());
				}
			} 
		} else {
			// STATE TAx
			GtnGrossYtdData  grossYtdData = new  GtnGrossYtdData();
			grossYtdData.setTaxable(ytdGross.getTaxable());
			grossYtdData.setCalculatedOn(ytdGross.getCalculatedOn());
			grossYtdData.setTaxes(ytdGross.getAmount());
			grossYtdData.setTaxCode(ytdGross.getTaxType());
			
			if (ytdGross.getIsSupplemental() == 1) {
				grossYtdData.setTaxableSupplemental(ytdGross.getTaxable());
			}
			
			gtnData.getYtdStateTaxGross().put(ytdGross.getTaxType(), grossYtdData);
		}
		logger.info("addYtdGrossForEmployee - Completed");
	}
	
	
	public static BigDecimal getDiff(GtnGrossData taxes, String taxType, BigDecimal ytdLimit) {
		BigDecimal overWageBase = BigDecimal.ZERO;

		if (taxType.substring(0, 2).equals("00")) {
			// Federal Taxes
			if (taxType.equals("00-000-0000-FIT-000")) {
				// No Cut-Off
				taxes.setOverWageBase(overWageBase);
				return BigDecimal.ZERO;
			} else {
				if (taxType.equals("00-000-0000-ER_FUTA-000")) {
					if (taxes.getYtdErFutaCalculatedOn().abs().compareTo(ytdLimit) < 0) {
						taxes.setOverWageBase(overWageBase);
						return taxes.getYtdErFutaWages().abs().subtract(taxes.getYtdErFutaCalculatedOn().abs());
					} 
					overWageBase = taxes.getYtdErFutaCalculatedOn().abs().subtract(ytdLimit);
					taxes.setOverWageBase(overWageBase);
					return taxes.getYtdErFutaWages().abs().subtract(ytdLimit);
				} else if (taxType.equals("00-000-0000-ER_FUTA-SUP")) {
					if (taxes.getYtdErFutaSupCalculatedOn().abs().compareTo(ytdLimit) < 0) {
						taxes.setOverWageBase(overWageBase);
						return taxes.getYtdErFutaSupWages().abs().subtract(taxes.getYtdErFutaSupCalculatedOn().abs());
					}
					overWageBase = taxes.getYtdErFutaSupCalculatedOn().abs().subtract(ytdLimit);
					taxes.setOverWageBase(overWageBase);
					return taxes.getYtdErFutaSupWages().abs().subtract(ytdLimit);
				} else if (taxType.contains("FICA-")) {
					if (taxType.equals("00-000-0000-FICA-000")) {
						if (taxes.getYtdFicaCalculatedOn().abs().compareTo(ytdLimit) < 0) {
							taxes.setOverWageBase(overWageBase);
							return taxes.getYtdFicaWages().abs().subtract(taxes.getYtdFicaCalculatedOn().abs());

						}
						overWageBase = taxes.getYtdFicaCalculatedOn().abs().subtract(ytdLimit);
						taxes.setOverWageBase(overWageBase);
						return taxes.getYtdFicaWages().abs().subtract(ytdLimit);
					} else {
						if (taxes.getYtdErFicaCalculatedOn().abs().compareTo(ytdLimit) < 0) {
							taxes.setOverWageBase(overWageBase);
							return taxes.getYtdErFicaWages().abs().subtract(taxes.getYtdErFicaCalculatedOn().abs());
						} 
						
						overWageBase = taxes.getYtdErFicaCalculatedOn().abs().subtract(ytdLimit);
						taxes.setOverWageBase(overWageBase);
						return taxes.getYtdErFicaWages().abs().subtract(ytdLimit);
					}

				} else if (taxType.contains("MEDI-")) {
					// No Cut-Off
					taxes.setOverWageBase(overWageBase);
					return BigDecimal.ZERO;
				} else {
					// Un konw tax
				}
			}
		} else {
			
			// state taxes
			GtnGrossYtdData stateTax = taxes.getYtdStateTaxGross().get(taxType);
			if (stateTax != null) {
				// Tax found
				if (stateTax.getCalculatedOn().abs().compareTo(ytdLimit) < 0) {
					taxes.setOverWageBase(overWageBase);
					return stateTax.getTaxable().abs().subtract(stateTax.getCalculatedOn().abs());
				} 
				overWageBase = stateTax.getCalculatedOn().abs().subtract(ytdLimit);
				taxes.setOverWageBase(overWageBase);
				return stateTax.getTaxable().abs().subtract(ytdLimit);
			}
		}

		taxes.setOverWageBase(overWageBase);
		return BigDecimal.ZERO;
	}
	
	
	public static AdjustmentDto updateAdjustmentTaxes(GtnGrossData taxes, Long invoiceGroupId, AdjustmentDto adjustment, BigDecimal diff) {
		AdjustmentDto adjustmentTax = new AdjustmentDto();
		try {
			adjustmentTax.setRowId(adjustment.getRowId());
			adjustmentTax.setTaxable(adjustment.getTaxable());
			adjustmentTax.setCalculatedOn(adjustment.getCalculatedOn());
			adjustmentTax.setAmount(adjustment.getAmount());
			BigDecimal rate = BigDecimal.ZERO;

			// Adjust rate
			if (adjustment.getTaxRate().compareTo(BigDecimal.ZERO) != 0) {
				rate = adjustment.getTaxRate().abs().divide(GtnConstants.NUMBER_100, 6, RoundingMode.HALF_UP);
			} else if (adjustment.getAmount().compareTo(BigDecimal.ZERO) != 0
					&& adjustment.getCalculatedOn().compareTo(BigDecimal.ZERO) != 0) {
				rate = adjustment.getAmount().abs().divide(adjustment.getCalculatedOn().abs(), 6, RoundingMode.HALF_UP);
			}

			if (diff.compareTo(BigDecimal.ZERO) == 0) {
				if (adjustment.getTaxable().compareTo(adjustment.getCalculatedOn()) != 0) {
					// Should only happen when Adjustments have been processed out of order
					adjustmentTax.setCalculatedOn(adjustment.getTaxable());
					adjustmentTax.setAmount((adjustment.getTaxable().multiply(rate)).setScale(2, RoundingMode.HALF_UP));
				}
			} else {
				
				if (diff.compareTo(adjustment.getTaxable().abs()) >= 0) {
					
					if (taxes.getOverWageBase().compareTo(BigDecimal.ZERO) > 0) {

						if (adjustment.getTaxable().abs().compareTo(taxes.getOverWageBase()) < 0) {
							adjustmentTax.setCalculatedOn(adjustment.getTaxable());
						} else {
							adjustmentTax.setCalculatedOn(taxes.getOverWageBase().negate());
						}

						adjustmentTax.setAmount(((adjustmentTax.getCalculatedOn()).abs().multiply(rate).setScale(2, RoundingMode.HALF_UP)).negate());

					} else {
						adjustmentTax.setCalculatedOn(BigDecimal.ZERO);
						adjustmentTax.setAmount(BigDecimal.ZERO);
					}

				} else {

					if (diff.compareTo(adjustment.getTaxable().abs().subtract(adjustment.getCalculatedOn().abs())) != 0) {

						if (diff.compareTo(adjustment.getCalculatedOn().abs()) <= 0) {
							adjustmentTax.setCalculatedOn((adjustment.getCalculatedOn().abs().subtract(diff)).negate());
						} else {
							adjustmentTax.setCalculatedOn(((adjustment.getTaxable().abs().subtract(diff)).negate()));
						}

						if (adjustmentTax.getCalculatedOn().abs().compareTo(adjustmentTax.getTaxable().abs()) > 0) {
							adjustmentTax.setCalculatedOn(adjustmentTax.getTaxable());
						}

						adjustmentTax.setAmount((((adjustmentTax.getCalculatedOn().abs().multiply(rate)).setScale(2, RoundingMode.HALF_UP)).negate()));
					} 
				}
			}

			GtnYtdTaxGrossDto adjustedYtdTaxes = new GtnYtdTaxGrossDto();
			adjustedYtdTaxes.setTaxType(adjustment.getRowTableType());
			adjustedYtdTaxes.setIsSupplemental(adjustment.getIsSupplementalPay());
			
			if (adjustment.getRowTableType().substring(0, 2).equals(STR_ZERO)) {
				// FED TAX
				if (TAX_CODE_FIT.equals(adjustment.getRowTableType())) {
					adjustedYtdTaxes.setAmount(taxes.getYtdFitTaxes().add(adjustmentTax.getAmount()));
					adjustedYtdTaxes.setTaxable(taxes.getYtdFitWages().add(adjustmentTax.getTaxable()));
					adjustedYtdTaxes.setCalculatedOn(taxes.getYtdFitCalculatedOn().add(adjustmentTax.getCalculatedOn()));
				} else if (TAX_CODE_FUTA.equals(adjustment.getRowTableType())) {

					adjustedYtdTaxes.setAmount(taxes.getYtdErFutaTaxes().add(adjustmentTax.getAmount()));
					adjustedYtdTaxes.setTaxable(taxes.getYtdErFutaWages().add(adjustmentTax.getTaxable()));
					adjustedYtdTaxes.setCalculatedOn(taxes.getYtdErFutaCalculatedOn().add(adjustmentTax.getCalculatedOn()));

				} else if (TAX_CODE_FUTA_SUPP.equals(adjustment.getRowTableType())) {

					adjustedYtdTaxes.setAmount(taxes.getYtdErFutaSupTaxes().add(adjustmentTax.getAmount()));
					adjustedYtdTaxes.setTaxable(taxes.getYtdErFutaSupWages().add(adjustmentTax.getTaxable()));
					adjustedYtdTaxes.setCalculatedOn(taxes.getYtdErFutaSupCalculatedOn().add(adjustmentTax.getCalculatedOn()));

				} else if (adjustment.getRowTableType().contains(STR_FICA)) {

					if (TAX_CODE_FICA.equals(adjustment.getRowTableType())) {
						adjustedYtdTaxes.setAmount(taxes.getYtdFicaTaxes().add(adjustmentTax.getAmount()));
						adjustedYtdTaxes.setTaxable(taxes.getYtdFicaWages().add(adjustmentTax.getTaxable()));
						adjustedYtdTaxes.setCalculatedOn(taxes.getYtdFicaCalculatedOn().add(adjustmentTax.getCalculatedOn()));
					} else {
						adjustedYtdTaxes.setAmount(taxes.getYtdErFicaTaxes().add(adjustmentTax.getAmount()));
						adjustedYtdTaxes.setTaxable(taxes.getYtdErFicaWages().add(adjustmentTax.getTaxable()));
						adjustedYtdTaxes.setCalculatedOn(taxes.getYtdErFicaCalculatedOn().add(adjustmentTax.getCalculatedOn()));
					}

				} else if (adjustment.getRowTableType().contains(STR_MEDI)) {

					if (TAX_CODE_MEDICARE.equals(adjustment.getRowTableType())) {
						adjustedYtdTaxes.setAmount(taxes.getYtdMediTaxes().add(adjustmentTax.getAmount()));
						adjustedYtdTaxes.setTaxable(taxes.getYtdMediWages().add(adjustmentTax.getTaxable()));
						adjustedYtdTaxes.setCalculatedOn(taxes.getYtdMediCalculatedOn().add(adjustmentTax.getCalculatedOn()));
					} else if (TAX_CODE_MEDICARE2.equals(adjustment.getRowTableType())) {
						adjustedYtdTaxes.setAmount(taxes.getYtdMedi2Taxes().add(adjustmentTax.getAmount()));
						adjustedYtdTaxes.setTaxable(taxes.getYtdMedi2Wages().add(adjustmentTax.getTaxable()));
						adjustedYtdTaxes.setCalculatedOn(taxes.getYtdMedi2CalculatedOn().add(adjustmentTax.getCalculatedOn()));
					} else {
						adjustedYtdTaxes.setAmount(taxes.getYtdErMediTaxes().add(adjustmentTax.getAmount()));
						adjustedYtdTaxes.setTaxable(taxes.getYtdErMediWages().add(adjustmentTax.getTaxable()));
						adjustedYtdTaxes.setCalculatedOn(taxes.getYtdErMediCalculatedOn().add(adjustmentTax.getCalculatedOn()));
					}
				}
			} else {
				// STATE TAx
				GtnGrossYtdData currentYtdTaxes = taxes.getYtdStateTaxGross().get(adjustment.getRowTableType());
				adjustedYtdTaxes.setAmount(currentYtdTaxes.getTaxes().add(adjustmentTax.getAmount()));
				adjustedYtdTaxes.setTaxable(currentYtdTaxes.getTaxable().add(adjustmentTax.getTaxable()));
				adjustedYtdTaxes.setCalculatedOn(currentYtdTaxes.getCalculatedOn().add(adjustmentTax.getCalculatedOn()));
			}

			GtnServiceHelper.addYtdGrossForEmployee(taxes, adjustedYtdTaxes);

			if ((diff.compareTo(BigDecimal.ZERO) == 0
					&& adjustment.getTaxable().compareTo(adjustment.getCalculatedOn()) == 0
					&& adjustment.getCalculatedOn().compareTo(adjustmentTax.getCalculatedOn()) == 0)
				|| (diff.compareTo(adjustment.getTaxable().abs().subtract(adjustment.getCalculatedOn().abs())) == 0)) {
				// Nothing to do - no update required.
				return null;
			}
			return adjustmentTax;
		} catch (Exception e) {
			logger.error(e.getMessage());
			e.printStackTrace();
		}

		return null;
	}
	
	
	public static BigDecimal getStateWages(List<GtnStateGrossDataDetails> stateGrossDetails, final String state) {
		BigDecimal stateWages = BigDecimal.ZERO;
		
		if (stateGrossDetails != null && !stateGrossDetails.isEmpty()) {
			for (GtnStateGrossDataDetails gtnStateGrossDataDetails : stateGrossDetails) {
				if (gtnStateGrossDataDetails.getStateCode().equals(state)) {
					stateWages = stateWages.add(gtnStateGrossDataDetails.getStateWages());
				}
			}
		}
		
		return stateWages;
	}
	
	public static GtnEmployeePaymentDto saveToPaymentDto(int paymentNumber, final Long paySheetId,  final String paymentType, BigDecimal netAmount, BigDecimal limitAmount, int isExpense, 
			final String bankName, final String bankRoute, final String accountType, final String BankAccount, 
			int updateUser, int isFinalized) {
		logger.info("saveToPaymentDto - Started");
		GtnEmployeePaymentDto employeePayment = new GtnEmployeePaymentDto();
		employeePayment.setPaymentNumber(paymentNumber);
		employeePayment.setPaySheetId(paySheetId);
		employeePayment.setPaymentType(paymentType);
		employeePayment.setNetAmount(netAmount);
		employeePayment.setUpdatedBy(updateUser);
		employeePayment.setLimitAmount(limitAmount);
		employeePayment.setBankAccount(BankAccount);
		employeePayment.setBankName(bankName);
		employeePayment.setBankRoute(bankRoute);
		employeePayment.setAccountType(accountType);
		employeePayment.setIsFinalize(isFinalized);
		
		logger.info("saveToPaymentDto - Completed");
		return employeePayment;
	}
}
