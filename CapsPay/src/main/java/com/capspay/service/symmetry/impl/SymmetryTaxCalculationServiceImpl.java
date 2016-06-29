package com.capspay.service.symmetry.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.GtnConstants.DEFAULT_TAX_CODE;
import static com.capspay.utils.GtnConstants.TAX_CODE_FEDERAL;
import static com.capspay.utils.GtnConstants.TAX_CODE_SIT;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.Date;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dto.gtn.GtnCalculatedTaxData;
import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.gtn.GtnFcrData;
import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.dto.gtn.GtnGrossDataDetail;
import com.capspay.dto.gtn.GtnGrossYtdData;
import com.capspay.dto.gtn.GtnStateGrossDataDetails;
import com.capspay.dto.gtn.GtnStateW4Dto;
import com.capspay.dto.gtn.MtdLocalTaxLimitData;
import com.capspay.service.gtn.impl.GtnServiceHelper;
import com.capspay.service.symmetry.SymmetryTaxCalculationService;
import com.capspay.utils.DateUtil;
import com.symmetry.ste.CalcMethod;
import com.symmetry.ste.CountyTax;
import com.symmetry.ste.FederalFilingStatus;
import com.symmetry.ste.Hours;
import com.symmetry.ste.Money;
import com.symmetry.ste.OptionType;
import com.symmetry.ste.PercentOfPayrollTax;
import com.symmetry.ste.Rate;
import com.symmetry.ste.SDITaxType;
import com.symmetry.ste.STEException;
import com.symmetry.ste.STEObjectPool;
import com.symmetry.ste.STEPayrollCalculator;
import com.symmetry.ste.StateRounding;
import com.symmetry.ste.SurchargeTaxType;
import com.symmetry.ste.TaxCalculation;
import com.symmetry.ste.TaxItem;
import com.symmetry.ste.TransitTaxType;
import com.symmetry.ste.WageType;

@Service (value = "symmetryTaxCalculationService")
public class SymmetryTaxCalculationServiceImpl implements SymmetryTaxCalculationService {

	private static final Logger logger = LoggerFactory.getLogger(SymmetryTaxCalculationServiceImpl.class);
	
	@Autowired
	STEObjectPool steObjectPool;
	
	@Override
	public List<GtnCalculatedTaxData> calculateTaxes(STEPayrollCalculator ste, GtnGrossData gtnData, boolean isAlreadyTaken) throws STEException {
		
		List<GtnCalculatedTaxData> calculatedTaxes = new ArrayList<GtnCalculatedTaxData>();
		
		try {
			ste.clearPayrollCalculations();							//Clear employee level fields
			
			gtnData.setIsNoWorkInResidentState(1);
			gtnData.setIsNoWorkInResidentLocality(1);
			
			Date convertedPayDate = null;
			int period = 0;
			try {
				if (gtnData.getOrigW4PayDate() != null && !gtnData.getOrigW4PayDate().isEmpty()) {
					convertedPayDate = DateUtil.parseDate(gtnData.getOrigW4PayDate());
				} else if (gtnData.getOrigAddressPayDate() != null && !gtnData.getOrigAddressPayDate().isEmpty()) {
					convertedPayDate = DateUtil.parseDate(gtnData.getOrigAddressPayDate());
				} else {
					convertedPayDate = DateUtil.parseDate(gtnData.getPayDate());
				}
				
				period = Integer.parseInt((EMPTY_STRING + gtnData.getWorkPeriod()).substring(4, 6));
			} catch (Exception e) {
				// should not happen
				e.printStackTrace();
				logger.error(e.getMessage());
			}
			
			ste.setPayrollRunParameters(convertedPayDate, getAnnualPeriods(gtnData.getPayFrequncey()), period);	
			
			// Load federal wages
			loadFederalWagesAndParms(ste, gtnData);
			
			
			/*ste.setStateParameters(gtnData.getResLocationCode().substring(0, 2) + TAX_CODE_SIT,
					true, false,
					StateRounding.DEFAULTROUNDING, Money.zero(), Money.zero(), Money.zero(), false);
			
			ste.setCalculationMethod(gtnData.getResLocationCode().substring(0, 2) + TAX_CODE_SIT, CalcMethod.ANNUALIZED, CalcMethod.NONE);
			ste.setWages(gtnData.getResLocationCode().substring(0, 2) + TAX_CODE_SIT, WageType.REGULAR, new Hours(0.00), new Money(0.00), Money.zero(), Money.zero(), Money.zero());*/
			
			// Set all applicable tax types from each location		
			List<GtnGrossDataDetail> locationGrossDetails =  gtnData.getLocationGrossDetails();
			for (GtnGrossDataDetail	locationGrossDetail : locationGrossDetails) {
				System.out.println(locationGrossDetail.getLocationCode());
				ste.setTaxList(locationGrossDetail.getLocationCode(), gtnData.getResLocationCode().equals(locationGrossDetail.getLocationCode()), null, null);
			}
			
			// Finally add resident location to handle resident working in other states
			ste.setTaxList(gtnData.getResLocationCode(), true, null, null);
					
			
			//Add entry for State Resident Location
			ste.setNexus(gtnData.getResStateCode(), true); 				

			//Add entry for Local Resident Location
			ste.setNexus(gtnData.getResLocationCode(), true);	
			
			
			for (GtnGrossDataDetail	locationGrossDetail : locationGrossDetails) {
				
				String locationStateCode = locationGrossDetail.getLocationCode().substring(0, 2);
				boolean isResState = locationStateCode.equals(gtnData.getResStateCode());
				boolean isResLocal = false; 
				if (isResState) {
					gtnData.setIsNoWorkInResidentState(0);
					
					if (locationGrossDetail.getLocationCode().equals(gtnData.getResLocationCode())) {
						gtnData.setIsNoWorkInResidentLocality(0);
						isResLocal = true;
					}
				}
				
				System.out.println(locationGrossDetail.getLocationCode());
				ste.setWages(locationGrossDetail.getLocationCode(), 
						WageType.REGULAR, 
						getHours(locationGrossDetail.getHours()),  // hours 
						getMoney(locationGrossDetail.getWages()),  // wages
						Money.zero(), 					  // MTD
						Money.zero(), 					  // QTD
						Money.zero()); // YTD
				
				
				if (locationStateCode.equals("26")) {
					// TODO: add muni code
				} else if (locationStateCode.equals("53")) {
					// TODO: Check washigton insrurrace
				} else if (locationStateCode.equals("54")) {
					// West Virginia Municipal Occupation Fee
					ste.setWVOccupationalParameters(locationGrossDetail.getLocationCode(), gtnData.getIsExemptLocal() == 1, locationStateCode.equals(gtnData.getResStateCode()), 0, Money.zero());
				} else if (locationStateCode.equals("42")) {
					ste.setSchoolDistrictParameters(locationGrossDetail.getLocationCode(), locationGrossDetail.getMunicipalityCode(), locationGrossDetail.getSchoolDistrictCode(), false, isResState);
					ste.setPennsylvaniaEMST(locationGrossDetail.getLocationCode(),
							locationGrossDetail.getMunicipalityCode(), locationGrossDetail.getSchoolDistrictCode(),
							gtnData.getIsExemptLocal() == 1, isResLocal, CalcMethod.EMST_FULL, Money.zero(), Money.zero(),
							false);
				}
			}
			
			// Load state wages
			loadStateWagesAndParms(ste, gtnData);
					
			// local wages, set other set State Miscellaneous Parameters, POP taxes if any
			loadLocalTaxes(ste, gtnData);
			
			if (gtnData.getIsNoWorkInResidentLocality() == 1) {
				
				if (gtnData.getResStateCode().equals("42")) {
					ste.setSchoolDistrictParameters(gtnData.getResLocationCode(), gtnData.getResMunicipalityCode(), gtnData.getResSchoolDistrictCode(), false, true);
					
					ste.setPennsylvaniaEMST(gtnData.getResLocationCode(),
							gtnData.getResMunicipalityCode(), gtnData.getResSchoolDistrictCode(),
							gtnData.getIsExemptLocal() == 1, true, CalcMethod.EMST_FULL, Money.zero(), Money.zero(),
							false);
				} else if (gtnData.getResStateCode().equals("54")) {
					ste.setWVOccupationalParameters(gtnData.getResLocationCode(), gtnData.getIsExemptLocal() == 1, true, 0, Money.zero());
				}
			}
			
			// Load pre tax deductions
			if (gtnData.getDeductionList() != null && !gtnData.getDeductionList().isEmpty()) {
				loadPreTaxDeductions(ste, gtnData, isAlreadyTaken);
			}
			
			ArrayList<TaxItem> l = (ArrayList<TaxItem>) ste.getTaxList();
			System.out.println("Number in tax list: " + l.size());
			
			Iterator<TaxItem> iter = l.iterator();
			
			while(iter.hasNext())
			{
				TaxItem tx = (TaxItem) iter.next();
				System.out.println(tx.getUniqueTaxID());
			}
			
			// calculate taxes
			ste.calculateTaxes(); //Calculate SUI Related Taxes based on Total (Federal) Gross when "Force SUI" in effect 	
			
			// retrieve taxes
			calculatedTaxes = retrieveTaxes(ste, gtnData);
			
			// Calculate Head and POP Taxes			
			if (gtnData.getHasPopTaxes() == 1 || gtnData.getHasHeadTaxes() == 1) {
				// Calculate employer taxes separately
				//ste.clearPayrollCalculations();
				ste.calculateEmployerTaxes();
				calculatedTaxes.addAll(retrievePopAndHeadTaxes(ste, gtnData));
			}
			
			
			// Calculate MEDICARE 2 taxes.
			if (gtnData.getIsExemptMedi() == 0 & gtnData.getYtdMediWages().compareTo(gtnData.getYtdFitWages()) > 0) {
				// Calculated MEDICARE and MEDICARE 2 taxes separately
				ste.clearPayrollCalculations();
				ste.setWages("00-000-0000", WageType.REGULAR, 
						new Hours(gtnData.getFedHours()),			                                    //Hours
						getMoney(gtnData.getFedWages()), 												//Wages
						Money.zero(), 																		//MTD
						Money.zero(), 																		//QTD
						getMoney(gtnData.getYtdMediWages()));											//YTD
				
				
				ste.setMedicareParameters(false, getMoney(gtnData.getYtdMediWages()));
				ste.calculateTaxes();
				
				for (GtnCalculatedTaxData calcualtedTax : calculatedTaxes) {
					if ("00-000-0000-MEDI-000".equals(calcualtedTax.getTaxId())) {
						calcualtedTax.setTaxAmount(ste.getEmployerMedicareCalc().toBigDecimal().setScale(2, RoundingMode.HALF_UP));
					}
					
					if ("00-000-0000-MEDI2-000".equals(calcualtedTax.getTaxId())) {
						calcualtedTax.setTaxAmount(ste.getAdditionalMedicareCalc().toBigDecimal().setScale(2, RoundingMode.HALF_UP));
					}
				}
				
			}
			// TODO : Calculate Non Symmetry Taxes
			
			// Check for EOR SUTA state logic - if eor employee has set up for  - specify SUTA state / SUI resident state  
			if (StringUtils.isNotBlank(gtnData.getSutaStateCode()) && !gtnData.getSutaStateCode().equals("00")  
					|| gtnData.getIsSuiResState() == 1 || gtnData.getIsForceSuiOnRes() == 1) {
				// Calculate SUTA/SUI/SDI/FLI taxes based on EOR employee SUTA state
				calculatedTaxes.addAll(loadSutaBasedTaxes(ste, gtnData));
			}
			
			// Check FUTA Supp taxes 
			if (gtnData.getHasFutaTaxes() == 1 && (gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0) && gtnData.getHasStateWithFutaCreditReduction() == 1) {
				// Process FUTA -SUP Tax
				adjustForFUTACreditReduction(gtnData, calculatedTaxes);	
			}
			
			BigDecimal canadaFitWages = BigDecimal.ZERO;
			BigDecimal canadaStateWages = BigDecimal.ZERO;
			
			int fitPosition = -1;
			int sitPosition = -1 ;
			
			for (int i = 0; i < calculatedTaxes.size(); i ++) {
				// FEDERAL TAXES
				if (calculatedTaxes.get(i).getTaxId().equals("00-000-0000-FIT-000") && !calculatedTaxes.get(i).getTaxPayType().equals("SUPPLEMENTAL")) {
					fitPosition = i;
				}
				// STATE TAXES
				if (calculatedTaxes.get(i).getTaxId() != null && gtnData.getResLocationCode() != null && calculatedTaxes.get(i).getTaxId().subSequence(0, 2).equals(gtnData.getResLocationCode().subSequence(0, 2)) && 
						calculatedTaxes.get(i).getTaxId().contains("-SIT-") && !calculatedTaxes.get(i).getTaxPayType().equals("SUPPLEMENTAL")) {
					sitPosition = i;
				}
			}
			
			// Calculate CANADA Taxes
			
			if (gtnData.getDeductionList() != null && !gtnData.getDeductionList().isEmpty() && gtnData.getCanadaFedWages().compareTo(BigDecimal.ZERO) > 0) {
				
				for (GtnDeductionDto postTaxDeduction : gtnData.getDeductionList()) {
					if (postTaxDeduction.getIsPreTax() == 0) {
						if ("CANADA TAXES".equalsIgnoreCase(postTaxDeduction.getDeductionClass()) && postTaxDeduction.getTimecardHeaderId().equals(gtnData.getTimecardHeaderId())) {
							if ("CANADA".equals(postTaxDeduction.getStrdeductionType())) {
								canadaFitWages = canadaFitWages.add(postTaxDeduction.getCalculatedDeduction());
							} else if (postTaxDeduction.getStrdeductionType().startsWith("CAN-")) {
								canadaStateWages = canadaStateWages.add(postTaxDeduction.getCalculatedDeduction());
							}
						}
					}
				}
								
				if (fitPosition != -1 && fitPosition < calculatedTaxes.size()) {
					if (canadaFitWages.compareTo(calculatedTaxes.get(fitPosition).getTaxAmount()) >= 0 ) {
						calculatedTaxes.get(fitPosition).setTaxAmount(BigDecimal.ZERO);
					} else {
						calculatedTaxes.get(fitPosition).setTaxAmount(calculatedTaxes.get(fitPosition).getTaxAmount().add(canadaFitWages));
					}
				}
				
				if (sitPosition != -1 && sitPosition < calculatedTaxes.size()) {
					if (canadaStateWages.compareTo(calculatedTaxes.get(sitPosition).getTaxAmount()) >= 0 ) {
						calculatedTaxes.get(sitPosition).setTaxAmount(BigDecimal.ZERO);
					} else {
						calculatedTaxes.get(sitPosition).setTaxAmount(calculatedTaxes.get(sitPosition).getTaxAmount().add(canadaStateWages));
					}
				}
			}
			
			/*if (gtnData.getIsCfwExempt() == 1 && canadaFitWages.compareTo(BigDecimal.ZERO) > 0 && gtnData.getCanadaFedWages().compareTo(BigDecimal.ZERO) > 0) {
				//return " is exempt from Canada taxes, please remove Canada deductions.";
			} else if (gtnData.getIsCfwExempt() == 0 && canadaFitWages.compareTo(BigDecimal.ZERO) == 0 && gtnData.getCanadaFedWages().compareTo(BigDecimal.ZERO) > 0) {
				//return " should have Canada deductions.";
			}*/
			
			if (gtnData.getFedWages().subtract(gtnData.getCanadaFedWages()).compareTo(BigDecimal.ZERO) == 0) {
				if (fitPosition != -1) {
					calculatedTaxes.get(fitPosition).setTaxAmount(BigDecimal.ZERO);
				}
				if (sitPosition != -1) {
					calculatedTaxes.get(fitPosition).setTaxAmount(BigDecimal.ZERO);
				}
			}
			
		} catch (Exception e) {
			throw e;
		} finally {
			// steObjectPool.checkIn(ste);
		}
		return calculatedTaxes;
	}
	
	
	// Load SUTA based TAXES for PAI OR based on EOR employee's specify SUI setup 
	private List<GtnCalculatedTaxData> loadSutaBasedTaxes(STEPayrollCalculator ste, GtnGrossData gtnData) throws STEException {

		// Calculate SUTA/SUI/SDI/FLI taxes based on EOR employee SUTA state
		
		ste.clearPayrollCalculations();
		
		String stateCode = gtnData.getResStateCode();
		
		if (StringUtils.isNotBlank(gtnData.getSutaStateCode()) && !gtnData.getSutaStateCode().equals("00"))  {
			stateCode = GtnServiceHelper.getStateCodeByState(gtnData.getSutaStateCode());
		}
		
		ste.setTaxList(stateCode + DEFAULT_TAX_CODE, true, null, null);
		
		boolean nonResCertificate = false;
		
		if (gtnData.getResStateCode().equals(stateCode)  && hasStateNonResCertificate(gtnData, gtnData.getResStateCode())) {
			nonResCertificate = true;
		}
		
		ste.setStateParameters(stateCode + DEFAULT_TAX_CODE,
				stateCode.equals(gtnData.getResLocationCode().substring(0, 2)),   // is Resident
				gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateCode), // is Exempt
				StateRounding.DEFAULTROUNDING, // Rounding option
				getStateAdditinalWh(gtnData, stateCode),  // Additional State Withholding 
				getYtdStateTaxable(gtnData, stateCode + TAX_CODE_SIT),  // YTD
				Money.zero(),  // Most Recent Withholding
				nonResCertificate); //Has Non Res Certificate
		
		ste.setCalculationMethod(stateCode + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.NONE);
		
		// Load state miscellaneous parameter
		loadStateMiscellaneousParams(ste, gtnData, stateCode);
		
		// SET regular wages for SDI
		ste.setWages(stateCode + DEFAULT_TAX_CODE, WageType.REGULAR, getHours(gtnData.getFedHours()), getMoney(gtnData.getFedWages()), Money.zero(), Money.zero(), Money.zero());
		
		GtnGrossYtdData ytdSutaGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + "-000-0000-ER_SUTA-000");
		
		BigDecimal ytdSutaGross = BigDecimal.ZERO;
		if (ytdSutaGrossDto != null) {
			ytdSutaGross = ytdSutaGrossDto.getCalculatedOn();
		}
		
		// Load SUTA wages for regular pay
		ste.setWages(stateCode + DEFAULT_TAX_CODE, WageType.SUTA_GROSS_WAGES, getHours(gtnData.getFedHours()), getMoney(gtnData.getFedWages()), Money.zero(), Money.zero(), getMoney(ytdSutaGross));
		ste.setUnemployment(stateCode  + DEFAULT_TAX_CODE, new Rate(GtnServiceHelper.getSutaRate(gtnData, stateCode)), gtnData.getIsExemptSuta() == 1);
		
		// FLI
		ste.setFLI(stateCode + DEFAULT_TAX_CODE, 
				new Money(gtnData.getYtdFitWages()), 
				null, 
				null, 
				gtnData.getIsExemptSdi() == 1);	
		
		// SDI
		
		GtnGrossYtdData ytdSdiGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + "-000-0000-SDI-000");
		
		BigDecimal ytdSdiGross = BigDecimal.ZERO;
		if (ytdSdiGrossDto != null) {
			ytdSdiGross = ytdSdiGrossDto.getTaxes();
		}
		
		GtnGrossYtdData cpSdiGrossDto = gtnData.getCurrentPayGrossList().get(stateCode + "-000-0000-SDI-000");
		
		BigDecimal cpSdiGross = BigDecimal.ZERO;
		if (cpSdiGrossDto != null) {
			cpSdiGross = cpSdiGrossDto.getTaxes();
		}
		
		ste.setSDI(stateCode + DEFAULT_TAX_CODE, 
				new Money(ytdSdiGross), 
				new Money(cpSdiGross),
				null, 
				null, 
				gtnData.getIsExemptSdi() == 1);	
		
		// SUI
		GtnGrossYtdData ytdSuiGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + "-000-0000-SUI-000");
		BigDecimal ytdSuiTaxAmount = BigDecimal.ZERO;
		if (ytdSuiGrossDto != null) {
			ytdSuiTaxAmount = ytdSuiGrossDto.getTaxes();
		}
		ste.setSUI(stateCode + DEFAULT_TAX_CODE, getMoney(ytdSuiTaxAmount), null, null, false);
		
		
		GtnGrossYtdData ytdErSdiGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + "-000-0000-ER_SDI");
		BigDecimal ytdErSdiTaxAmount = BigDecimal.ZERO;
		if (ytdErSdiGrossDto != null) {
			ytdErSdiTaxAmount = ytdErSdiGrossDto.getTaxes();
		}
		
		if (stateCode.equals("34")) {
			ste.setSDIEmployerExt(stateCode + DEFAULT_TAX_CODE, 
					SDITaxType.NEW_JERSEY_SDI,
					new Rate(0.005),	
					Money.zero(), getMoney(ytdErSdiTaxAmount),
					gtnData.getIsExemptSdi() == 1);	
		} else if (stateCode.equals("72")) {
			ste.setSDIEmployerExt(stateCode + DEFAULT_TAX_CODE, 
					SDITaxType.PUERTO_RICO_SDI,
					new Rate(0.00),	
					Money.zero(), getMoney(ytdErSdiTaxAmount),
					gtnData.getIsExemptSdi() == 1);	
		}
		
		// Load pre tax deductions
		if (gtnData.getDeductionList() != null && !gtnData.getDeductionList().isEmpty()) {
			loadPreTaxDeductions(ste, gtnData, false);
		}
					
		// Calculated taxes
		ste.calculateTaxes();
		
		// retrieve calculated taxes
		return retrieveEmployeeResSutaTaxes(ste, gtnData);
	}
	
	// check for FUTA - SUPP tax and adjust based on SUTA taxes
	void adjustForFUTACreditReduction (GtnGrossData gtnData, List<GtnCalculatedTaxData> calculatedTaxes) {
		for (GtnCalculatedTaxData calculatedTax : calculatedTaxes) {
			if (calculatedTax.getTaxId().endsWith("-000-0000-ER_SUTA-000") 
					&& (gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0)
					&& getRateFcr(gtnData, calculatedTax.getTaxId().substring(0, 2)).compareTo(BigDecimal.ZERO) > 0) {
				
				String taxDesc =  gtnData.getApplicableTaxList().get("00-000-0000-ER_FUTA-SUP") + " - " + calculatedTax.getTaxId().substring(0, 2);
				
				if (gtnData.getAdditionalSutaWages().add(calculatedTax.getTaxGrossSubjectWages()).compareTo(gtnData.getFutaSubjectWages()) < 0) {
					
					gtnData.setAdditionalSutaWages(gtnData.getAdditionalSutaWages().add(calculatedTax.getTaxGrossSubjectWages()));
					gtnData.setAdditionalFuta(calculatedTax.getTaxGrossSubjectWages().multiply(getRateFcr(gtnData, calculatedTax.getTaxId().substring(0, 2)).setScale(6, RoundingMode.HALF_UP)));
					
					addTax(calculatedTaxes, calculatedTax.getTaxId().substring(0, 2) + "-000-0000-ER_FUTA-SUP",
							"00-000-0000", calculatedTax.getTaxGrossWages(), calculatedTax.getTaxGrossSubjectWages(),
							calculatedTax.getTaxSubjectWages(), gtnData.getAdditionalFuta(), taxDesc, "", BigDecimal.ZERO, "%",
							gtnData.getTimecardHeaderId());
					
				} else if (gtnData.getAdditionalSutaWages().compareTo(gtnData.getFutaSubjectWages()) < 0) {
					
					gtnData.setAdditionalFuta(gtnData.getFutaSubjectWages().subtract(gtnData.getAdditionalSutaWages()).multiply(getRateFcr(gtnData, calculatedTax.getTaxId().substring(0, 2)).setScale(6, RoundingMode.HALF_UP)));
					
					addTax(calculatedTaxes, calculatedTax.getTaxId().substring(0, 2) + "-000-0000-ER_FUTA-SUP",
							"00-000-0000", calculatedTax.getTaxGrossWages(), calculatedTax.getTaxGrossSubjectWages(),
							gtnData.getFutaSubjectWages().subtract(gtnData.getAdditionalSutaWages()), gtnData.getAdditionalFuta(), taxDesc, "", BigDecimal.ZERO, "%",
							gtnData.getTimecardHeaderId());
					
					gtnData.setAdditionalSutaWages(gtnData.getFutaSubjectWages());
				} else {
					// Already Maxed Out
					
					gtnData.setAdditionalFuta(gtnData.getFutaSubjectWages().multiply(getRateFcr(gtnData, calculatedTax.getTaxId().substring(0, 2)).setScale(2, RoundingMode.HALF_UP)));
					
					addTax(calculatedTaxes, calculatedTax.getTaxId().substring(0, 2) + "-000-0000-ER_FUTA-SUP",
							"00-000-0000", calculatedTax.getTaxGrossWages(), calculatedTax.getTaxGrossSubjectWages(),
							BigDecimal.ZERO, BigDecimal.ZERO, taxDesc, "", BigDecimal.ZERO, "%",
							gtnData.getTimecardHeaderId());
				}
				
				break;
			}
		}
	}
	
	private void addTax(List<GtnCalculatedTaxData> caclulatedTaxes, final String taxId, final String taxGeoCode,
			BigDecimal taxGrossWages, BigDecimal taxGrossSubjectWages, BigDecimal taxSubjectWages, BigDecimal taxAmount,
			final String descriptin, final String payType, final BigDecimal percentage, final String calcBy,
			final Long timecardHeaderId) {
		GtnCalculatedTaxData taxData = new GtnCalculatedTaxData();
		
		taxData.setTaxId(taxId);
		taxData.setTaxGeoCode(taxGeoCode);
		taxData.setTaxGrossWages(taxGrossWages);
		taxData.setTaxGrossSubjectWages(taxGrossSubjectWages);
		taxData.setTaxSubjectWages(taxSubjectWages);
		taxData.setTaxAmount(taxAmount);
		taxData.setTaxDescription(descriptin);
		taxData.setTaxPayType(payType);
		taxData.setTaxPercentage(percentage);
		taxData.setCalcBy(calcBy);
		taxData.setTimecardHeaderId(timecardHeaderId);

		caclulatedTaxes.add(taxData);
	}
	
	private void loadPreTaxDeductions(STEPayrollCalculator ste, GtnGrossData gtnData, boolean isAlreadyTaken) throws STEException {
		
		List<GtnDeductionDto> deductionList = gtnData.getDeductionList();
		List<GtnDeductionDto> preTaxDeductionList = new ArrayList<GtnDeductionDto>();
		
		for (GtnDeductionDto deduction : deductionList) {
			if (deduction.getIsPreTax() == 1) {
				preTaxDeductionList.add(deduction);
			}
		}
		
		for (GtnDeductionDto deductionDto : preTaxDeductionList) {
			if (deductionDto.getIsNotTaken() == 0 && deductionDto.getCalcRate().compareTo(BigDecimal.ZERO) != 0) {
				
				if (isAlreadyTaken && "F".equals(deductionDto.getCalcBy())
						&& deductionDto.getEorEmployeeDeductionId() != null
						&& !"AP".equals(deductionDto.getPayCycle())) {
					continue;
				}
				
				// Always calculate dollar amount and enter as Flat, always set Percentage to zero 
				BigDecimal flat = BigDecimal.ZERO;
				
				if ("P".equals(deductionDto.getCalcBy())) {
					flat = gtnData.getFedWages().multiply(deductionDto.getCalcRate()).divide(new BigDecimal("100.00"), 2, RoundingMode.HALF_UP);							
				}
				else {
					flat = deductionDto.getCalcRate();							
				}
				
				ste.setV2Benefits(deductionDto.getDescription(), // benefitReferenceCode 
						deductionDto.getDeductionType(), //  benefitType
						true, // allowSupplementalElection 
						false, // prorateUsingStateWages
						new Money(flat), // Current amount
						Money.zero(),  // YTD
						Money.zero(),  // limit
						Money.zero(), // percent
						false,  // catchUp
						Money.zero(), // employerContribution
						Money.zero(), // employerContributionYTD
						Money.zero(), // employerContributionPercent
						Money.zero()); // catchUpOverride
			}
		}
	}
	
	@SuppressWarnings("unchecked")
	private List<GtnCalculatedTaxData> retrieveEmployeeResSutaTaxes(STEPayrollCalculator ste, GtnGrossData gtnData) {
		
		List<GtnCalculatedTaxData> calculatedTaxes = new ArrayList<GtnCalculatedTaxData>();
		
		ArrayList<TaxCalculation> symmetryTaxList = ste.getTaxCalcList();
		if (symmetryTaxList != null && !symmetryTaxList.isEmpty()) {
			for (TaxCalculation taxCalculation : symmetryTaxList) {
				
				// only resident SUTA and SUI taxes
				if (taxCalculation.getUniqueTaxID().contains("SUTA")  
						|| taxCalculation.getUniqueTaxID().contains("SUI-") 
						|| taxCalculation.getUniqueTaxID().contains("ER_SDI")
						|| (taxCalculation.getUniqueTaxID().contains("SDI-"))
						|| taxCalculation.getUniqueTaxID().contains("FLI-")) {
					boolean isValidTax = true;
					String taxDescription = "";
					int pos = -1;
					String taxId = taxCalculation.getUniqueTaxID();
					pos = taxCalculation.getUniqueTaxID().indexOf("-Res");

					if (pos <= 0) {
						pos = taxCalculation.getUniqueTaxID().indexOf("-Non");
						if (pos <= 0) {
							pos = taxCalculation.getUniqueTaxID().indexOf("-N/A");
						}
					}

					if (pos > 0) {
						taxId = taxId.substring(0, pos);
					}
				
					if (taxCalculation.getLocationCode().length() > 11) {

						int pos2 = taxCalculation.getLocationCode().substring(7).indexOf("-");
						
						if (pos2 > 0) {
							taxCalculation.setLocationCode(taxCalculation.getLocationCode().substring(0, 7 + pos2));
						}
						else if (taxCalculation.getLocationCode().length() > 19) {
							taxCalculation.setLocationCode(taxCalculation.getLocationCode().substring(0, 19));
						}
					}
					String payType = "";
					String calcBy = "%";
					BigDecimal percent = BigDecimal.ZERO;
					
					// Check whether caps allows this tax or not
					
					isValidTax = gtnData.getApplicableTaxList().containsKey(taxId);
					
					if (!isValidTax) {
						continue;
					}
					taxDescription = gtnData.getApplicableTaxList().get(taxId);
					
					if (taxId.contains("ER_EHT")) { 
						calcBy = "F";
					} else if (taxId.contains("ER_HCSO") || taxId.startsWith("53-000-0000-")) {
						calcBy = "H";
					}
					
					if (taxId.endsWith("-000-0000-ER_SUTA-000") && (gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0) && GtnServiceHelper.getFcrRate(gtnData, taxId.substring(0, 2)).compareTo(BigDecimal.ZERO) > 0) {
						gtnData.setHasStateWithFutaCreditReduction(1);	
					}
					
					GtnCalculatedTaxData taxData = new GtnCalculatedTaxData();
					
					taxData.setTaxId(taxId);
					taxData.setTaxGeoCode(taxCalculation.getLocationCode());
					taxData.setTaxGrossWages(taxCalculation.getGrossWages().toBigDecimal());
					taxData.setTaxGrossSubjectWages(taxCalculation.getGrossSubjectWages().toBigDecimal());
					taxData.setTaxSubjectWages(taxCalculation.getSubjectWages().toBigDecimal());
					taxData.setTaxAmount(taxCalculation.getTaxAmt().toBigDecimal());
					taxData.setTaxDescription(taxDescription);
					taxData.setTaxPayType(payType);
					taxData.setTaxPercentage(percent);
					taxData.setCalcBy(calcBy);
					taxData.setTimecardHeaderId(gtnData.getTimecardHeaderId());

					logger.info("taxId : " + taxId + " gross Wages : " + taxData.getTaxGrossWages() + " subject Wages: " + taxData.getTaxSubjectWages() + " tax Amount : " + taxData.getTaxAmount());
					calculatedTaxes.add(taxData);
			    }
			}
		}
		
		return calculatedTaxes;
	}
	
	@SuppressWarnings("unchecked")
	private List<GtnCalculatedTaxData> retrievePopAndHeadTaxes(STEPayrollCalculator ste, GtnGrossData gtnData) {
		
		List<GtnCalculatedTaxData> calculatedTaxes = new ArrayList<GtnCalculatedTaxData>();
		ArrayList<TaxCalculation> symmetryTaxList = ste.getTaxCalcList();
		if (symmetryTaxList != null && !symmetryTaxList.isEmpty()) {
			for (TaxCalculation taxCalculation : symmetryTaxList) {
				
				// only POP and Head taxes 
				if (taxCalculation.getUniqueTaxID().contains("ER_EHT-") 
						|| taxCalculation.getUniqueTaxID().contains("HEAD_TAX")
						|| taxCalculation.getUniqueTaxID().contains("ER_POP-")
						|| taxCalculation.getUniqueTaxID().contains("PERCENT_PAYROLL_TAX")) {
					boolean isValidTax = true;
					String taxDescription = "";
					int pos = -1;
					String taxId = taxCalculation.getUniqueTaxID();
					pos = taxCalculation.getUniqueTaxID().indexOf("-Res");

					if (pos <= 0) {
						pos = taxCalculation.getUniqueTaxID().indexOf("-Non");
						if (pos <= 0) {
							pos = taxCalculation.getUniqueTaxID().indexOf("-N/A");
						}
					}

					if (pos > 0) {
						taxId = taxId.substring(0, pos);
					}
				
					System.out.println(taxId);
					
					if (taxCalculation.getLocationCode().length() > 11) {

						int pos2 = taxCalculation.getLocationCode().substring(7).indexOf("-");
						
						if (pos2 > 0) {
							taxCalculation.setLocationCode(taxCalculation.getLocationCode().substring(0, 7 + pos2));
						}
						else if (taxCalculation.getLocationCode().length() > 19) {
							taxCalculation.setLocationCode(taxCalculation.getLocationCode().substring(0, 19));
						}
					}
					String payType = "";
					String calcBy = "%";
					BigDecimal percent = BigDecimal.ZERO;
					
					// Check whether caps allows this tax or not
					
					isValidTax = gtnData.getApplicableTaxList().containsKey(taxId);
					
					if (!isValidTax) {
						continue;
					}
					taxDescription = gtnData.getApplicableTaxList().get(taxId);
					
					if (taxId.contains("ER_EHT")) { 
						calcBy = "F";
					} else if (taxId.contains("ER_HCSO") || taxId.startsWith("53-000-0000-")) {
						calcBy = "H";
					}
					
					// Recalculate Wages and Taxes
					BigDecimal actualTaxableWages = taxCalculation.getSubjectWages().asBigDecimal();
					BigDecimal taxAmount = taxCalculation.getTaxAmt().toBigDecimal();
					
					if (taxCalculation.getUniqueTaxID().contains("ER_POP-")
						|| taxCalculation.getUniqueTaxID().contains("PERCENT_PAYROLL_TAX")) {
						actualTaxableWages = GtnServiceHelper.getStateGrossWages(gtnData, taxCalculation.getLocationCode().substring(0, 2));
						taxAmount = taxCalculation.getTaxAmt().toBigDecimal();
						
						if (taxAmount.compareTo(BigDecimal.ZERO) != 0) {
							taxAmount = ((taxAmount.setScale(2, RoundingMode.HALF_UP).multiply(actualTaxableWages.setScale(2, RoundingMode.HALF_UP))).divide(taxCalculation.getSubjectWages().asBigDecimal(), 2, RoundingMode.HALF_UP)).setScale(2, RoundingMode.HALF_UP);
						}
					}
					
					
					
					GtnCalculatedTaxData taxData = new GtnCalculatedTaxData();
					
					taxData.setTaxId(taxId);
					taxData.setTaxGeoCode(taxCalculation.getLocationCode());
					taxData.setTaxGrossWages(actualTaxableWages);
					taxData.setTaxGrossSubjectWages(actualTaxableWages);
					taxData.setTaxSubjectWages(actualTaxableWages);
					taxData.setTaxAmount(taxAmount);
					taxData.setTaxDescription(taxDescription);
					taxData.setTaxPayType(payType);
					taxData.setTaxPercentage(percent);
					taxData.setCalcBy(calcBy);
					taxData.setTimecardHeaderId(gtnData.getTimecardHeaderId());

					logger.info("taxId : " + taxId + " gross Wages : " + taxData.getTaxGrossWages() + " subject Wages: " + taxData.getTaxSubjectWages() + " tax Amount : " + taxData.getTaxAmount());
					calculatedTaxes.add(taxData);
			    }
			}
		}
		
		return calculatedTaxes;
	}
	
	@SuppressWarnings("unchecked")
	private List<GtnCalculatedTaxData> retrieveTaxes(STEPayrollCalculator ste, GtnGrossData gtnData) {
		
		List<GtnCalculatedTaxData> calculatedTaxes = new ArrayList<GtnCalculatedTaxData>();
		
		ArrayList<TaxCalculation> symmetryTaxList = ste.getTaxCalcList();

		
		
		if (symmetryTaxList != null && !symmetryTaxList.isEmpty()) {
			for (TaxCalculation taxCalculation : symmetryTaxList) {
				
				System.out.println(taxCalculation.getUniqueTaxID());
				if (taxCalculation.getUniqueTaxID().contains("SUTA")) {
					
				}
				// Don't process if POP & HEAD Taxes. POP and Head taxes are processed separately
				// OR dont process if eor employee has set up for  - specify SUTA state / Sui resisdent state  
				if ((taxCalculation.getUniqueTaxID().contains("ER_EHT-") 
						|| taxCalculation.getUniqueTaxID().contains("HEAD_TAX")
						|| taxCalculation.getUniqueTaxID().contains("ER_POP-")
						|| taxCalculation.getUniqueTaxID().contains("PERCENT_PAYROLL_TAX")) 
						
						|| (((StringUtils.isNotBlank(gtnData.getSutaStateCode()) && !gtnData.getSutaStateCode().equals("00")) || gtnData.getIsForceSuiOnRes() == 1 || gtnData.getIsSuiResState() == 1)
								&& (taxCalculation.getUniqueTaxID().contains("SUTA")  
										|| taxCalculation.getUniqueTaxID().contains("SUI-") 
										|| taxCalculation.getUniqueTaxID().contains("ER_SDI")
										|| (taxCalculation.getUniqueTaxID().contains("SDI-") && !taxCalculation.getUniqueTaxID().startsWith("53"))
										|| taxCalculation.getUniqueTaxID().contains("FLI-")))) {
					continue;
			    }
				
				boolean isValidTax = true;
				String taxDescription = "";
				int pos = -1;
				String taxId = taxCalculation.getUniqueTaxID();
				pos = taxCalculation.getUniqueTaxID().indexOf("-Res");

				if (pos <= 0) {
					pos = taxCalculation.getUniqueTaxID().indexOf("-Non");
					if (pos <= 0) {
						pos = taxCalculation.getUniqueTaxID().indexOf("-N/A");
					}
				}

				if (pos > 0) {
					taxId = taxId.substring(0, pos);
				}
			
				if (taxCalculation.getLocationCode().length() > 11) {

					int pos2 = taxCalculation.getLocationCode().substring(7).indexOf("-");
					
					if (pos2 > 0) {
						taxCalculation.setLocationCode(taxCalculation.getLocationCode().substring(0, 7 + pos2));
					}
					else if (taxCalculation.getLocationCode().length() > 19) {
						taxCalculation.setLocationCode(taxCalculation.getLocationCode().substring(0, 19));
					}
				}
				String payType = "";
				String calcBy = "%";
				BigDecimal percent = BigDecimal.ZERO;
				
				// Check whether caps allows this tax or not
				
				if (!taxId.contains("MEDI2")) {
					isValidTax = gtnData.getApplicableTaxList().containsKey(taxId);
					
					if (!isValidTax) {
						continue;
					}
					taxDescription = gtnData.getApplicableTaxList().get(taxId);
				} else {
					taxDescription = "Medicare";
				}
				
				if (taxId.equals("00-000-0000-ER_FUTA-000")) {
					//FUTA Tax found that's not totally exceeded Wage Base 
					gtnData.setHasFutaTaxes(1);
					gtnData.setFutaSubjectWages(gtnData.getFutaSubjectWages().add(taxCalculation.getSubjectWages().toBigDecimal()));
				} else if (taxId.endsWith("-000-0000-ER_SUTA-000") && (gtnData.getIsNoBillFutaCr() == 0 || gtnData.getIsBilling() == 0) && GtnServiceHelper.getFcrRate(gtnData, taxId.substring(0, 2)).compareTo(BigDecimal.ZERO) > 0) {
					gtnData.setHasStateWithFutaCreditReduction(1);	
				} else if ((taxId.endsWith("-000-0000-FIT-000") || taxId.endsWith("-000-0000-SIT-000")) && taxCalculation.getPaytype().toString().equals("SUPPLEMENTAL")) {
					payType = "SUPPLEMENTAL";
					//saveSupplementalRate(ste, gtnData, taxId);
				}
				
				if (taxId.contains("ER_EHT")) { 
					calcBy = "F";
				} else if (taxId.contains("ER_HCSO") || taxId.startsWith("53-000-0000-")) {
					calcBy = "H";
				}
				
				GtnCalculatedTaxData taxData = new GtnCalculatedTaxData();
				
				taxData.setTaxId(taxId);
				taxData.setTaxGeoCode(taxCalculation.getLocationCode());
				taxData.setTaxGrossWages(taxCalculation.getGrossWages().toBigDecimal());
				taxData.setTaxGrossSubjectWages(taxCalculation.getGrossSubjectWages().toBigDecimal());
				taxData.setTaxSubjectWages(taxCalculation.getSubjectWages().toBigDecimal());
				taxData.setTaxAmount(taxCalculation.getTaxAmt().toBigDecimal());
				taxData.setTaxDescription(taxDescription);
				taxData.setTaxPayType(payType);
				taxData.setTaxPercentage(percent);
				taxData.setCalcBy(calcBy);
				taxData.setTimecardHeaderId(gtnData.getTimecardHeaderId());

				logger.info("taxId : " + taxId + " gross Wages : " + taxData.getTaxGrossWages() + " subject Wages: " + taxData.getTaxSubjectWages() + " tax Amount : " + taxData.getTaxAmount());
				calculatedTaxes.add(taxData);
			}
		}
		
		return calculatedTaxes;
	}
	
	// Load federal taxes 
	private void loadFederalWagesAndParms(STEPayrollCalculator ste, GtnGrossData gtnData) throws STEException {
		ste.setWages(TAX_CODE_FEDERAL, 
				WageType.REGULAR, 
				getHours(gtnData.getFedHours()),  // hours 
				getMoney(gtnData.getFedWages()),  // wages
				Money.zero(), 					  // MTD
				Money.zero(), 					  // QTD
				getMoney(gtnData.getYtdFitWages())); // YTD
		
		if (gtnData.getFedSupplementalWages().compareTo(BigDecimal.ZERO) == 0) {
			ste.setCalculationMethod(TAX_CODE_FEDERAL, CalcMethod.ANNUALIZED, CalcMethod.NONE);
		} else {
			ste.setWages(TAX_CODE_FEDERAL, 
					WageType.SUPPLEMENTAL, 
					new Hours(0.00),  // hours 
					getMoney(gtnData.getFedSupplementalWages()),  // wages
					Money.zero(), 					  // MTD
					Money.zero(), 					  // QTD
					getMoney(gtnData.getYtdFitWages())); // YTD
			
			ste.setCalculationMethod(TAX_CODE_FEDERAL, CalcMethod.ANNUALIZED, CalcMethod.FLAT);
		}
		
		ste.setFederalParameters(gtnData.getIsExemptFwt() == 1 || gtnData.getIsCfwExempt() == 1, 
				gtnData.getFilingStatus() == null ? FederalFilingStatus.SINGLE: gtnData.getFilingStatus(), 
						gtnData.getNumberExemptions(), gtnData.getIsRoundFwt() == 1, getMoney(gtnData.getAdditionalWh()), getMoney(gtnData.getYtdFitTaxes()), Money.zero());
		
		
		ste.setFICAParameters(gtnData.getIsExemptFica() == 1, gtnData.getIsExemptFicaEmployer() == 1, getMoney(gtnData.getYtdFicaTaxes()), getMoney(gtnData.getYtdErFicaTaxes()), false);
		
		ste.setMedicareParameters(gtnData.getIsExemptMedi() == 1, getMoney(gtnData.getYtdMediTaxes()));
		
		if (gtnData.getIsExemptFuta() == 0) {
			ste.setWages(TAX_CODE_FEDERAL, WageType.FUTA_GROSS_WAGES, 
					new Hours(gtnData.getFedHours()), //0.00 #346 taxEngine
					getMoney(gtnData.getFedWages().add(gtnData.getFedSupplementalWages())),
					Money.zero(),																	//MTD
					Money.zero(),																	//QTD
	                getMoney(gtnData.getYtdErFutaCalculatedOn()));	
			
			ste.setUnemployment(TAX_CODE_FEDERAL, 
					new Rate(gtnData.getFutaRate()), // FUTA Rate 
					false);							 // Exempt										
		}
	}
	
	// Load state taxes and its miscellaneous parameter
	private void loadStateWagesAndParms(STEPayrollCalculator ste, GtnGrossData gtnData) throws STEException {
		
		if (gtnData.getStateGrossDetails() != null && !gtnData.getStateGrossDetails().isEmpty()) {
			for (GtnStateGrossDataDetails stateGrossDto : gtnData.getStateGrossDetails()) {
				// Sit Taxes for Regular pay
				boolean nonResCertificate = false;
				
				if (gtnData.getResStateCode().equals(stateGrossDto.getStateCode())  && hasStateNonResCertificate(gtnData, gtnData.getResStateCode())) {
					nonResCertificate = true;
				}
				
				ste.setStateParameters(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
						stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),   // is Resident
						gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()), // is Exempt
						StateRounding.DEFAULTROUNDING, // Rounding option
						getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),  // Additional State Withholding 
						getYtdStateTaxable(gtnData, stateGrossDto.getStateCode() + TAX_CODE_SIT),  // YTD
						Money.zero(),  // Most Recent Withholding
						nonResCertificate); //Has Non Res Certificate
				
				ste.setCalculationMethod(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.NONE);
				//ste.setWages(stateGrossDto.getStateCode() + TAX_CODE_SIT, WageType.REGULAR, new Hours(stateGrossDto.getStateHours()), new Money(stateGrossDto.getStateWages()), Money.zero(), Money.zero(), Money.zero());
				
				// Load state miscellaneous parameter
				loadStateMiscellaneousParams(ste, gtnData, stateGrossDto.getStateCode());
				
				// Load SUTA wages for regular pay
				loadSutaTaxesWages(ste, gtnData, stateGrossDto, false);
			}
			
			if (gtnData.getIsNoWorkInResidentState() == 1) {
				// Add resident state with ZERO gross
				ste.setStateParameters(gtnData.getResLocationCode().substring(0, 2) + DEFAULT_TAX_CODE, 
						true,  // is Resident
						gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, gtnData.getResLocationCode().substring(0, 2)),  // is Exempt
						StateRounding.DEFAULTROUNDING,  // Rounding option
						getStateAdditinalWh(gtnData, gtnData.getResLocationCode().substring(0, 2)), // Additional State Withholding 
						Money.zero(), // YTD
						Money.zero(), // Most Recent Withholding
						hasStateNonResCertificate(gtnData, gtnData.getResLocationCode().substring(0, 2))); //Has Non Res Certificate
				
				ste.setCalculationMethod(gtnData.getResLocationCode().substring(0, 2) + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.NONE);
				//ste.setWages(gtnData.getResLocationCode().substring(0, 2) + TAX_CODE_SIT, WageType.REGULAR, new Hours(0.00), new Money(0.00), Money.zero(), Money.zero(), Money.zero());
				
				loadStateMiscellaneousParams(ste, gtnData, gtnData.getResLocationCode().substring(0, 2));
			}
		}
		
		if (gtnData.getStateSuppGrossDetails() != null && !gtnData.getStateSuppGrossDetails().isEmpty()) {
			
			for (GtnStateGrossDataDetails stateGrossDto : gtnData.getStateSuppGrossDetails()) {
				// Sit Taxes for Supplemental pay
				
				boolean nonResCertificate = false;
				
				if (gtnData.getResStateCode().equals(stateGrossDto.getStateCode())  && hasStateNonResCertificate(gtnData, gtnData.getResStateCode())) {
					nonResCertificate = true;
				}
				
				ste.setStateParameters(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
						stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),   // is Resident
						gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()), // is Exempt
						StateRounding.DEFAULTROUNDING, // Rounding option
						getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),  // Additional State Withholding 
						getYtdStateTaxable(gtnData, stateGrossDto.getStateCode() + TAX_CODE_SIT),  // YTD
						Money.zero(),  // Most Recent Withholding
						nonResCertificate); //Has Non Res Certificate
				
				ste.setCalculationMethod(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.FLAT);
				
				//ste.setWages(stateGrossDto.getStateCode() + TAX_CODE_SIT, WageType.SUPPLEMENTAL, new Hours(stateGrossDto.getStateHours()), new Money(stateGrossDto.getStateWages()), Money.zero(), Money.zero(), Money.zero());
				
				// Load state miscellaneous parameter
				loadStateMiscellaneousParams(ste, gtnData, stateGrossDto.getStateCode());
				
				if ("06".equals(stateGrossDto.getStateCode())) {
					ste.setStateMiscellaneousParameters("06-000-0000", "SUPPLEMENTAL", "BONUS");
				}
				
				// Load SUTA wages for supplemental pay
				loadSutaTaxesWages(ste, gtnData, stateGrossDto, true);
			}
			
			if (gtnData.getIsNoWorkInResidentState() == 1) {
				ste.setStateParameters(gtnData.getResLocationCode().substring(0, 2) + TAX_CODE_SIT, 
						true,  // is Resident
						gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, gtnData.getResLocationCode().substring(0, 2)),  // is Exempt
						StateRounding.DEFAULTROUNDING,  // Rounding option
						getStateAdditinalWh(gtnData, gtnData.getResLocationCode().substring(0, 2)), // Additional State Withholding 
						Money.zero(), // YTD
						Money.zero(), // Most Recent Withholding
						hasStateNonResCertificate(gtnData, gtnData.getResLocationCode().substring(0, 2))); //Has Non Res Certificate
				
				ste.setCalculationMethod(gtnData.getResLocationCode().substring(0, 2) + TAX_CODE_SIT, CalcMethod.ANNUALIZED, CalcMethod.FLAT);
				//ste.setWages(gtnData.getResLocationCode().substring(0, 2) + TAX_CODE_SIT, WageType.SUPPLEMENTAL, new Hours(0.00), new Money(0.00), Money.zero(), Money.zero(), Money.zero());
				
				loadStateMiscellaneousParams(ste, gtnData, gtnData.getResLocationCode().substring(0, 2));
			}
		}
	}
	
	// Load miscellaneous parameters for the state
	private void loadStateMiscellaneousParams(STEPayrollCalculator ste, GtnGrossData gtnData, final String stateCode) throws STEException {

		List<GtnStateW4Dto> stateParmsList = gtnData.getStateW4InfoList().get(stateCode);
		
		if (stateParmsList != null && !stateParmsList.isEmpty()) {
			for (GtnStateW4Dto stateParam : stateParmsList) {
				logger.info("Loaded miscellaneous parameters " + stateParam.getInternalParmName() + " with value " + stateParam.getParmValue()) ;
				try {
					ste.setStateMiscellaneousParameters(stateCode + DEFAULT_TAX_CODE, stateParam.getInternalParmName(), stateParam.getParmValue());
				} catch (Exception e) {
					// No need to report. as it is vary rare case 
				}
			}
		}
		
	}
	
	// Load SUTA Taxes
	private void loadSutaTaxesWages(STEPayrollCalculator ste, GtnGrossData gtnData, GtnStateGrossDataDetails stateGrossDto, final boolean isSupplementalPay) throws STEException {
		
		if (isSupplementalPay) {
			ste.setCalculationMethod(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.FLAT);
		} else {
			ste.setCalculationMethod(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.NONE);	
		}
		
		GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(stateGrossDto.getStateCode() + "-000-0000-ER_SUTA-000");
		
		BigDecimal ytdStateGross = BigDecimal.ZERO;
		if (ytdStateGrossDto != null) {
			ytdStateGross = ytdStateGrossDto.getCalculatedOn();
		}
		ste.setWages(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, WageType.SUTA_GROSS_WAGES, getHours(stateGrossDto.getStateHours()), getMoney(stateGrossDto.getStateWages()), Money.zero(), Money.zero(), getMoney(ytdStateGross));

		String sutaState = stateGrossDto.getStateCode();
		if (gtnData.getIsForceSuiOnRes() == 1 && gtnData.getIsSuiResState() == 1 && gtnData.getIsSpecifySuiState() == 1) {
			sutaState = gtnData.getResStateCode();
		}
		ste.setUnemployment(sutaState  + DEFAULT_TAX_CODE, new Rate(GtnServiceHelper.getSutaRate(gtnData, sutaState)), gtnData.getIsExemptSuta() == 1);
	}
	
	// Load SUTA SurCharge.
	private void loadSutaSurChargeTaxes(STEPayrollCalculator ste, GtnGrossData gtnData, final String stateCode, final String localTaxCode) throws STEException {

		switch (stateCode) {
			case "01":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.ALABAMA_EMPLOYMENT_SECURITY_ASSESSMENT, new Rate(0), false);	
				break;
	
			case "04":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.ARIZONA_JOB_TRAINING_TAX, new Rate(0), false);	//Ticket #2583
				break;
			case "06":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.CALIFORNIA_EMPLOYMENT_TRAINING_TAX, new Rate(0), false);	
				break;
			case "10":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.DELAWARE_TRAINING_TAX, new Rate(0), false);	
				break;
			case "11":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.DC_ADMINISTRATIVE_FUNDING_TAX, new Rate(0), false);	
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.DC_SOLVENCY_TAX, new Rate(0), false);	
				break;
			case "13":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.GEORGIA_ADMINISTRATIVE_ASSESSMENT_TAX, new Rate(0), false);	
				break;
			case "15":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.HAWAII_EMPLOYMENT_AND_TRAINING_TAX, new Rate(0), false);	
				break;
			case "16":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.IDAHO_ADMINISTRATIVE_RESERVE, new Rate(0), false);	//Rate is EOR specific
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.IDAHO_WORKFORCE_DEVELOPMENT, new Rate(0), false);	//Rate is EOR specific
				break;
			case "18":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.INDIANA_SKILLS_TRAINING_ASSESSMENT, new Rate(0), false);	
				break;
			case "19":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.IOWA_ADMINISTRATIVE_SURCHARGE, new Rate(0), false);	
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.IOWA_RESERVE_FUND, new Rate(0), false);	
				break;
			case "23":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MAINE_CSSF, new Rate(0), false);	
				break;
			case "25":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MASSACHUSETTS_WORKFORCE_TRAINING_FUND, new Rate(0), false);	
				
				GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + localTaxCode);
				BigDecimal ytdStateGross = BigDecimal.ZERO;
				if (ytdStateGrossDto != null) {
					ytdStateGross = ytdStateGrossDto.getCalculatedOn();
				}
				ste.setMassachusettsEMAC(getMoney(ytdStateGross), new Rate(0.0036), null, false);
				break;
			case "27":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MINNESOTA_ADDITIONAL_ASSESSMENT, new Rate(0), false);	
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MINNESOTA_FEDERAL_LOAN_INTEREST_ASSESSMENT, new Rate(0), false);	
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MINNESOTA_WORKFORCE_ENHANCEMENT_FEE, new Rate(0), false);	
				break;
			case "28":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MISSISSIPPI_WORKFORCE_TRAINING_ENHANCEMENT, new Rate(0), false);	
				break;
			case "29":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MISSOURI_AUTOMATION_SURCHARGE, new Rate(0), false);	
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MISSOURI_SURCHARGE, new Rate(0), false);	
				break;
			case "30":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MONTANA_ADMINISTRATIVE_FUND_TAX, new Rate(0), false);	//Some Rates are EOR specific
				break;
			case "32":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NEVADA_CAREER_ENHANCEMENT_PROGRAM, new Rate(0), false);	
				break;
			case "33":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NEW_HAMPSHIRE_ADMINISTRATIVE_CONTRIBUTION, new Rate(0), false);	
				break;
			case "34":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NJ_HEALTH_CARE_SUBSIDY_FUND, new Rate(0), false);	
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NJ_WORKFORCE_SWF, new Rate(0), false);	
				break;
			case "36":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NEW_YORK_REEMPLOYMENT_FUND, new Rate(0), false);	
				break;
			case "44":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.RHODE_ISLAND_JOB_DEVELOPMENT_FUND, new Rate(0), false);	
				break;
			case "45":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.SOUTH_CAROLINA_SUI_ADMIN_CONTINGENCY_ASSESSMENT_TAX, new Rate(0), false);		
				break;
			case "46":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.SOUTH_DAKOTA_EMPLOYER_INVESTMENT_FEE_TAX, new Rate(0), false);	//Rate is EOR specific
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.SOUTH_DAKOTA_TRUST_FUND_FEE, new Rate(0), false);	//Rate is EOR specific
				break;
			case "53":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.WASHINGTON_RATE_CLASS_1_THRU_19_EMPLOYMENT_ADMIN_FUND, new Rate(0), false);	
				break;
			case "72":
				ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.PUERTO_RICO_SPECIAL_ASSESSMENT_TAX, new Rate(0), false);		
				break;
			default:
				break;
		}
	}
	
	@SuppressWarnings({"unchecked" })
	private void loadLocalTaxes(STEPayrollCalculator ste, GtnGrossData gtnData) throws STEException {
		ArrayList<TaxItem> taxList = ste.getTaxList();
		String miPredominantCity = "";
		String localTaxCode = "";
		String localCode = "";
		String countyCode = "";
		String featureCode = "";
		String fullLocation = "";
		String stateCode = "";
		int pos = 0;
		
		boolean isResident = false;
		
		for (TaxItem tax : taxList) {
			
			System.out.println(tax.getUniqueTaxID());
			stateCode = tax.getUniqueTaxID().substring(0, 2);
			localTaxCode = tax.getUniqueTaxID().substring(2, tax.getUniqueTaxID().length());

			pos = localTaxCode.indexOf("-Res");
			
			if (pos <= 0) {
				pos = localTaxCode.indexOf("-Non");
				
				if (pos <= 0) {
					pos = localTaxCode.indexOf("-N/A");
				}
			}
			
			
			if (pos > 0) {
				localTaxCode = localTaxCode.substring(0, pos);
			}
			
			// Check for EHT & POP Taxes
			if (tax.getUniqueTaxID().contains("ER_EHT")) {
			 	gtnData.setHasHeadTaxes(1);
			} else if (tax.getUniqueTaxID().contains("ER_POP-")) {
				gtnData.setHasPopTaxes(1);
			} 
			
						
			localCode = localTaxCode.substring(0, findEndOfLocationCode(localTaxCode));
			countyCode = localCode.substring(1, 4);
			featureCode = localCode.substring(5);
			fullLocation = findFullLocationByTaxLocation(gtnData, stateCode, countyCode, featureCode);
			
			isResident = stateCode.equals(gtnData.getResStateCode());
			
			if (!tax.getUniqueTaxID().startsWith(TAX_CODE_FEDERAL) && !localTaxCode.startsWith(TAX_CODE_SIT)) {
				
				if (localTaxCode.startsWith("-000-0000-SDI")) {
					// Employee Disability Insurance (SDI) - will follow SUTA State
					GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + localTaxCode);
					BigDecimal ytdStateTaxAmount = BigDecimal.ZERO;
					if (ytdStateGrossDto != null) {
						ytdStateTaxAmount = ytdStateGrossDto.getTaxes();
					}
					
					ste.setSDI(stateCode + DEFAULT_TAX_CODE, 
							getMoney(ytdStateTaxAmount), 
							new Money(0.00),
							null, 
							null, 
							gtnData.getIsExemptSdi() == 1);	
					
				} else if (localTaxCode.startsWith("-000-0000-ER_SDI")) {
					// Employer Disability Insurance (SDI) - will follow SUTA State
					GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + localTaxCode);
					BigDecimal ytdStateTaxAmount = BigDecimal.ZERO;
					if (ytdStateGrossDto != null) {
						ytdStateTaxAmount = ytdStateGrossDto.getTaxes();
					}
					
					if (stateCode.equals("34")) {
						ste.setSDIEmployerExt(stateCode + DEFAULT_TAX_CODE, 
								SDITaxType.NEW_JERSEY_SDI,
								new Rate(0.005),	
								Money.zero(), getMoney(ytdStateTaxAmount),
								gtnData.getIsExemptSdi() == 1);	
					} else if (stateCode.equals("72")) {
						ste.setSDIEmployerExt(stateCode + DEFAULT_TAX_CODE, 
								SDITaxType.PUERTO_RICO_SDI,
								new Rate(0.00),	
								Money.zero(), getMoney(ytdStateTaxAmount),
								gtnData.getIsExemptSdi() == 1);	
					}
					
				} else if (localTaxCode.startsWith("-000-0000-FLI")) {
					// Employee Family Leave Insurance (FLI) - will follow SUTA State
					
					GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + localTaxCode);
					BigDecimal ytdStateTaxAmount = BigDecimal.ZERO;
					if (ytdStateGrossDto != null) {
						ytdStateTaxAmount = ytdStateGrossDto.getTaxes();
					}
					
					ste.setFLI(stateCode + DEFAULT_TAX_CODE, 
							getMoney(ytdStateTaxAmount), 
							null, 
							null, 
							gtnData.getIsExemptSdi() == 1);	
					
				} else if (localTaxCode.startsWith("-000-0000-WC")) {
					// Employee Workers Compensation (WC)
					
					ste.setWorkersComp(stateCode + DEFAULT_TAX_CODE, 
							Money.zero(), 
							Money.zero(), 
							Money.zero(), 
							Money.zero(), 
							false);	
					
				} else if (localTaxCode.startsWith("-000-0000-ER_EHT")) {		
					// Employer Head Tax (EHT)
					ste.setWorkersComp(stateCode + DEFAULT_TAX_CODE, 
							Money.zero(), 
							Money.zero(), 
							Money.zero(), 
							Money.zero(), 
							false);		
				} else if (localTaxCode.startsWith("-000-0000-SUI")) { 	
					// Employee SUI
					GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + localTaxCode);
					BigDecimal ytdStateTaxAmount = BigDecimal.ZERO;
					if (ytdStateGrossDto != null) {
						ytdStateTaxAmount = ytdStateGrossDto.getTaxes();
					}
					ste.setSUI(stateCode + DEFAULT_TAX_CODE, getMoney(ytdStateTaxAmount), null, null, false);
					
				} else if (localTaxCode.startsWith("-000-0000-ER_SUTA_SC")) {
					//Employer SUI Surcharge - will follow SUTA State
					loadSutaSurChargeTaxes(ste, gtnData, stateCode, localTaxCode);
				} else if (gtnData.getIsExemptSuta() == 0
						&& (!localCode.startsWith(DEFAULT_TAX_CODE) || localTaxCode.contains("ER_TRANS")
								|| localTaxCode.contains("ER_EHT-") || localTaxCode.contains("ER_POP-"))) {
					// TODO: Load Local Parameters
					
					if (localTaxCode.contains("ER_EHT-")) {
						// Employer head count
						ste.setHeadTax(fullLocation, 1, false);
					} else if (localTaxCode.contains("-000-0000-ER_TRANS")) {
						// Transit Tax
						String transitCode = GtnServiceHelper.getTransitCode(gtnData, stateCode, countyCode, featureCode);
						
						if (StringUtils.isNotBlank(transitCode))  {
							ste.setTransitTax(stateCode + DEFAULT_TAX_CODE, TransitTaxType.matchEnumVal(Integer.parseInt(transitCode)), false);		
						}
					} else if (localTaxCode.contains("ER_POP-")) {
						
						// get state taxable wages;
						
						BigDecimal popWages = GtnServiceHelper.getStateGrossWages(gtnData, stateCode);
						
						// Pop taxes will be calculated on total employer payroll. So hard coding big amount and later we will be recalculating based on state taxable wages.
						/*if (stateCode.equals("32")) {
							popWages = popWages.add(new BigDecimal(62500));
						} else {
							popWages = popWages.add(new BigDecimal(1000000));
						}*/
						
						if (fullLocation.substring(0, 2).equals("36")) { 
							// NY
							if (tax.getUniqueTaxID().equals("36-000-0000-ER_POP-008")) {
								ste.setPercentTotalPayrollTax(stateCode + "-000-000000", PercentOfPayrollTax.NEW_YORK_MCTMT, new Money(popWages), false);	
							}
						} else if (stateCode.equals("34")) {
							// NJ
							if (tax.getUniqueTaxID().equals("34-000-878762-ER_POP-007")) {
								ste.setPercentTotalPayrollTax(fullLocation, PercentOfPayrollTax.NEWARK_PAYROLL_TAX, new Money(popWages), false);	
							} else {
								ste.setPercentTotalPayrollTax(fullLocation, PercentOfPayrollTax.NJ_NY_WATERFRONT_TAX, new Money(popWages), false);	
							}
						} else if (stateCode.equals("06")) {
							// CA
							ste.setPercentTotalPayrollTax(fullLocation, PercentOfPayrollTax.SAN_FRANCISCO_PAYROLL_EXPENSE_TAX, new Money(popWages), false);	
						} else if (stateCode.equals("29")) {
							// St Louis
							ste.setPercentTotalPayrollTax(fullLocation, PercentOfPayrollTax.ST_LOUIS_PAYROLL_EXPENSE_TAX, new Money(popWages), false);	
						} else if (stateCode.equals("32")) {
							// Nevada
							if (tax.getUniqueTaxID().equals("32-000-0000-ER_POP-002")) {
								ste.setPercentTotalPayrollTax(fullLocation, PercentOfPayrollTax.NEVADA_MBT_FINANCIAL_INSTITUTION_TAX, new Money(popWages), false);	
							} else {
								ste.setPercentTotalPayrollTax(fullLocation, PercentOfPayrollTax.NEVADA_MBT_GENERAL_BUSINESS_TAX, new Money(popWages), false);	
							}
						} else if (stateCode.equals("42")) {
							ste.setPercentTotalPayrollTax(fullLocation, PercentOfPayrollTax.PITTSBURGH_PAYROLL_TAX, new Money(popWages), false);	
						} 
						
					} else if (localTaxCode.contains("CITY")) {
						// City Taxes
						boolean isResidentLocal = getLocationCodeForCityTax(gtnData, fullLocation).equals(gtnData.getResLocationCode());
						ste.setCityParameters(getLocationCodeForCityTax(gtnData, fullLocation), false, isResidentLocal, 0, new Money(0.0));
						if (fullLocation.substring(0, 2).equals("08")) {
							ste.setOption(OptionType.PRORATE, "false");
							getMtdTaxes(gtnData, stateCode + localTaxCode);
						} else {
							//amount = pcd.getCPTaxes(state + localTaxCode);
						}
						
					} else if (localTaxCode.contains("CNTY")) {
						// County Taxes
						ste.setCountyParameters(getCountynCodeForCountyTax(gtnData, fullLocation), 
								false, 			// Is Exempt
								stateCode.equals(gtnData.getResStateCode()));	// Is Resident
					} else {
						if (fullLocation.substring(0, 2).equals("21")) {
							
							Map<String, GtnGrossYtdData> currentPayGrossList = gtnData.getCurrentPayGrossList();
							
							BigDecimal currentTaxes = BigDecimal.ZERO;
							
							if (currentPayGrossList != null && currentPayGrossList.containsKey(stateCode + localTaxCode)) {
								currentTaxes  = currentPayGrossList.get(stateCode + localTaxCode).getTaxes();
							}
							ste.setCityParameters(fullLocation, false, isResident, 0, new Money(currentTaxes));
							
							Map<String, GtnGrossYtdData> ytdTaxesMap  = gtnData.getYtdStateTaxGross(); 
							
							BigDecimal ytdTaxAmount = BigDecimal.ZERO;
							
							if (ytdTaxesMap != null && ytdTaxesMap.containsKey(stateCode + localTaxCode)) {
								ytdTaxAmount = ytdTaxesMap.get(stateCode + localTaxCode).getTaxable();
							}
							
							ste.setKYCountyParameters(fullLocation, CountyTax.KY_MENTAL_HEALTH, 
									false, 			//Is Exempt
									isResident, 	//Is Resident
									new Money(ytdTaxAmount));	
							
							ste.setKYCountyParameters(fullLocation, CountyTax.KY_OLF, 
									false, 			//Is Exempt
									isResident, 	//Is Resident
									new Money(ytdTaxAmount));	
							
							ste.setKYCountyParameters(fullLocation, CountyTax.KY_OLTS, 
									false, 			//Is Exempt
									isResident, 	//Is Resident
									new Money(ytdTaxAmount));	
							
							ste.setKYCountyParameters(fullLocation, CountyTax.KY_SENIOR_CITIZEN, 
									false, 			//Is Exempt
									isResident, 	//Is Resident
									new Money(ytdTaxAmount));	
							
							ste.setKYCountyParameters(fullLocation, CountyTax.KY_TRANSIT, 
									false, 			//Is Exempt
									isResident, 	//Is Resident
									new Money(ytdTaxAmount));	
						}
					}
				}
				
			}
			
		}
	}
	
	private int getAnnualPeriods(String payFrequency) {
		
		if ("D".equals(payFrequency)) {
			return 365;
		} else if ("W".equals(payFrequency)) {
			return 52;
		}  else if ("BW".equals(payFrequency)) {
			return 26;
		} else if ("SM".equals(payFrequency)) {
			return 24;
		} else if ("M".equals(payFrequency)) {
			return 12;
		} else if ("Q".equals(payFrequency)) {
			return 4;
		} else if ("SA".equals(payFrequency)) {
			return 2;
		} else if ("A".equals(payFrequency)) {
			return 1;
		}
		
		return 1;
	}
	
	private Money getMoney(BigDecimal value) {
		Money moneyAmt = null;
		try {
			if (value != null) {
				moneyAmt = new Money(value);
			}
		} catch (Exception e) {
			moneyAmt = new Money(BigDecimal.ZERO);
		}
		return moneyAmt;
		
	}
	
	private boolean hasExemptW4Swt(GtnGrossData gtnData, final String stateCode) {
		return gtnData.getExemptW4Swt().containsKey(stateCode) && gtnData.getExemptW4Swt().get(stateCode);
	}
	
	private boolean hasExemptW4Local(GtnGrossData gtnData, final String stateCode) {
		return gtnData.getExemptW4Local().containsKey(stateCode) && gtnData.getExemptW4Local().get(stateCode);
	}
	
	private boolean hasExemptW4LocalEr(GtnGrossData gtnData, final String stateCode) {
		return gtnData.getExemptW4LocalEr().containsKey(stateCode) && gtnData.getExemptW4LocalEr().get(stateCode);
	}
	
	private boolean hasStateNonResCertificate(GtnGrossData gtnData, final String stateCode) {
		return gtnData.getStateNonResCertificate().containsKey(stateCode) && gtnData.getStateNonResCertificate().get(stateCode);
	}
	
	private Money getStateAdditinalWh(GtnGrossData gtnData, final String stateCode) {
		if (gtnData.getAdditionalSwtWh().containsKey(stateCode)) {
			return new Money(gtnData.getAdditionalSwtWh().get(stateCode));
		}
		return Money.zero();
	}
	
	private Money getYtdStateTaxable(GtnGrossData gtnData, final String locationCode) {
		GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(locationCode);
		if (ytdStateGrossDto != null) {
			BigDecimal ytdStateGross = ytdStateGrossDto.getTaxable();
			return new Money(ytdStateGross);
		}
		
		return Money.zero();
	}
	
	private Hours getHours(BigDecimal value) {
		Hours hours = null;
		try {
			if (value != null) {
				hours = new Hours(value);
			}
		} catch (Exception e) {
			hours = new Hours(BigDecimal.ZERO);
		}
		return hours;
		
	}
	
	int findEndOfLocationCode(String location) {
		int i = 1;
		for (int j = 0; j < location.length(); j++) {
			if ((location.substring(j, j + 1).compareTo("A") >= 0)
					&& (location.substring(j, j + 1).compareTo("Z") <= 0)) {
				return j - 1;
			}
		}
		return i;
	}
	
	public boolean isSwtState(String stateCode) {
		if (stateCode.equals("02") 		//Alaska
				  || stateCode.equals("12") 		//Florida
				  || stateCode.equals("32") 		//Nevada
				  || stateCode.equals("33") 		//New Hampshire
				  || stateCode.equals("46") 		//South Dakota
				  || stateCode.equals("47") 		//Tennessee
				  || stateCode.equals("48") 		//Texas
				  || stateCode.equals("53") 		//Washington
				  || stateCode.equals("56")) {	//Wyoming
					return false;
				}
		return true;
	}
	
	public String findFullLocationByTaxLocation(GtnGrossData gtnData, String state, final String county, final String feature) {
		
		List<GtnGrossDataDetail> locationList  = gtnData.getLocationGrossDetails();
		
		if (locationList != null && !locationList.isEmpty()) {
			for (GtnGrossDataDetail locationDto : locationList) {
				if (locationDto.getLocationCode().substring(0, 2).equals(state)
						&& locationDto.getLocationCode().substring(3, 6).equals(county)
						&& locationDto.getLocationCode().substring(7).equals(feature)) {
					// Tax found
					return locationDto.getLocationCode();
				}
			}
			
			for (GtnGrossDataDetail locationDto : locationList) {
				if (locationDto.getLocationCode().substring(0, 2).equals(state)
						&& locationDto.getLocationCode().substring(7).equals(feature)) {
					// Tax found
					return locationDto.getLocationCode();
				}
			}
			
			for (GtnGrossDataDetail locationDto : locationList) {
				if (locationDto.getLocationCode().substring(0, 2).equals(state)
						&& locationDto.getLocationCode().substring(3, 6).equals(county)) {
					// Tax found
					return locationDto.getLocationCode();
				}
			}
		}
		return state + county + feature;
	}
	
	public BigDecimal getRateFcr(GtnGrossData gtnData, String state) {

		List<GtnFcrData> fcrList = gtnData.getFcrList();
		for (GtnFcrData gtnFcrData : fcrList) {
			if (state.equals(gtnFcrData.getState())) {
				return gtnFcrData.getRateFCR();
			}
		}
		
		return BigDecimal.ZERO;
		
	}
	
	private String getLocationCodeForCityTax(GtnGrossData gtnData, String locationCode) {
		
		if (gtnData.getResStateCode().equals(locationCode.substring(0, 2)) 
				&& gtnData.getResLocationCode().replaceAll("-", "").substring(5).equals(locationCode.substring(5))) {
			return gtnData.getResLocationCode();
		}
		
		List<GtnGrossDataDetail> locationGrossDetails =  gtnData.getLocationGrossDetails();
		for (GtnGrossDataDetail	locationGrossDetail : locationGrossDetails) {
			if (locationCode.substring(0, 2).equals(locationGrossDetail.getLocationCode().substring(0,  2)) 
					&& locationCode.substring(5).equals(locationGrossDetail.getLocationCode().replaceAll("-", "").substring(5))) {
				return locationGrossDetail.getLocationCode();
			}
		}
		
		return locationCode;
	}
	
	private String getCountynCodeForCountyTax(GtnGrossData gtnData, String locationCode) {
		
		if (gtnData.getResStateCode().equals(locationCode.substring(0, 2)) 
				&& gtnData.getResLocationCode().replaceAll("-", "").substring(2, 5).equals(locationCode.substring(2, 5))) {
			return gtnData.getResLocationCode();
		}
		
		List<GtnGrossDataDetail> locationGrossDetails =  gtnData.getLocationGrossDetails();
		for (GtnGrossDataDetail	locationGrossDetail : locationGrossDetails) {
			if (locationCode.substring(0, 2).equals(locationGrossDetail.getLocationCode().substring(0,  2)) 
					&& locationCode.substring(2, 5).equals(locationGrossDetail.getLocationCode().replaceAll("-", "").substring(2, 5))) {
				return locationGrossDetail.getLocationCode();
			}
		}
		
		return locationCode;
	}
	
	private BigDecimal getMtdTaxes(GtnGrossData gtnData, String locTaxCode) {
		
		Map<String, GtnGrossYtdData> mtdStateTaxes = gtnData.getMtdStateTaxGross();
		if (mtdStateTaxes.containsKey(locTaxCode)) {
			return mtdStateTaxes.get(locTaxCode).getTaxes();
		}		
		return BigDecimal.ZERO;
	}
	
	private MtdLocalTaxLimitData getMtdLocalTaxLimits(GtnGrossData gtnData, String localTaxCode) {
		Map<String, MtdLocalTaxLimitData> mtdLocalTaxes = gtnData.getMtdLocalTaxLimitMap();
		if (mtdLocalTaxes != null) {
			return mtdLocalTaxes.get(localTaxCode);
		} else {
			return null;
		}
	}
}
