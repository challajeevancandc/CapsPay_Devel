package com.capspay.service.symmetry.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.GtnConstants.DEFAULT_TAX_CODE;
import static com.capspay.utils.GtnConstants.TAX_CODE_FEDERAL;
import static com.capspay.utils.GtnConstants.TAX_CODE_SIT;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.Iterator;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.dto.gtn.GtnGrossDataDetail;
import com.capspay.dto.gtn.GtnGrossYtdData;
import com.capspay.dto.gtn.GtnStateGrossDataDetails;
import com.capspay.dto.gtn.GtnStateW4Dto;
import com.capspay.service.symmetry.SymmetryTaxCalculationService;
import com.capspay.utils.DateUtil;
import com.symmetry.ste.CalcMethod;
import com.symmetry.ste.FederalFilingStatus;
import com.symmetry.ste.Hours;
import com.symmetry.ste.Money;
import com.symmetry.ste.Rate;
import com.symmetry.ste.SDITaxType;
import com.symmetry.ste.STEException;
import com.symmetry.ste.STEObjectPool;
import com.symmetry.ste.STEPayrollCalculator;
import com.symmetry.ste.StateRounding;
import com.symmetry.ste.SurchargeTaxType;
import com.symmetry.ste.TaxCalculation;
import com.symmetry.ste.TaxItem;
import com.symmetry.ste.WageType;

@Service (value = "symmetryTaxCalculationService")
public class SymmetryTaxCalculationServiceImpl implements SymmetryTaxCalculationService {

	private static final Logger logger = LoggerFactory.getLogger(SymmetryTaxCalculationServiceImpl.class);
	
	@Autowired
	STEObjectPool steObjectPool;
	
	@Override
	public String calculateTaxes(GtnGrossData gtnData, boolean isAlreadyTaken) throws STEException {
		
		STEPayrollCalculator ste = steObjectPool.checkOut();
		
		ste.clearPayrollCalculations();							//Clear employee level fields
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
			ste.setTaxList(locationGrossDetail.getLocationCode(), gtnData.getResLocationCode().equals(locationGrossDetail.getLocationCode()), null, null);
		}
		
		ArrayList<TaxItem> l = (ArrayList<TaxItem>) ste.getTaxList();
		System.out.println("Number in tax list: " + l.size());
		
		Iterator<TaxItem> iter = l.iterator();
		
		while(iter.hasNext())
		{
			TaxItem tx = (TaxItem) iter.next();
			System.out.println(tx.getUniqueTaxID());
		}
		
		// Finally add resident location to handle resident working in other states
		ste.setTaxList(gtnData.getResLocationCode(), true, null, null);
				

		for (GtnGrossDataDetail	locationGrossDetail : locationGrossDetails) {
			System.out.println(locationGrossDetail.getLocationCode());
			ste.setWages(locationGrossDetail.getLocationCode(), 
					WageType.REGULAR, 
					getHours(locationGrossDetail.getHours()),  // hours 
					getMoney(locationGrossDetail.getWages()),  // wages
					Money.zero(), 					  // MTD
					Money.zero(), 					  // QTD
					Money.zero()); // YTD
		}
		
		// Load state wages
		loadStateWagesAndParms(ste, gtnData);
				
		// local wages, set other set State Miscellaneous Parameters, POP taxes if any
		loadLocalTaxes(ste, gtnData);
		// Load pre tax deductions
		
		// calculate taxes
		ste.calculateTaxes(); //Calculate SUI Related Taxes based on Total (Federal) Gross when "Force SUI" in effect 	
		
		// retrieve taxes
		
		ArrayList<TaxCalculation> calculatedTaxList = ste.getTaxCalcList();
		for (TaxCalculation tax : calculatedTaxList) {
			System.out.println(tax.getUniqueTaxID() + " -- " +  tax.getDescription() + "  -- " + tax.getGrossWages() + "-- "  + tax.getTaxAmt());
		}
		
		
		return "success";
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
					new Hours(0.00), 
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
			boolean isWorkInResidentialState = false;
			for (GtnStateGrossDataDetails stateGrossDto : gtnData.getStateGrossDetails()) {
				// Sit Taxes for Regular pay
				
				if (!isWorkInResidentialState) {
					isWorkInResidentialState = stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2));
				}
				
				ste.setStateParameters(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
						stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),   // is Resident
						gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()), // is Exempt
						StateRounding.DEFAULTROUNDING, // Rounding option
						getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),  // Additional State Withholding 
						getYtdStateTaxable(gtnData, stateGrossDto.getStateCode() + TAX_CODE_SIT),  // YTD
						Money.zero(),  // Most Recent Withholding
						hasStateNonResCertificate(gtnData, gtnData.getResLocationCode().substring(0, 2))); //Has Non Res Certificate
				
				ste.setCalculationMethod(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.NONE);
				//ste.setWages(stateGrossDto.getStateCode() + TAX_CODE_SIT, WageType.REGULAR, new Hours(stateGrossDto.getStateHours()), new Money(stateGrossDto.getStateWages()), Money.zero(), Money.zero(), Money.zero());
				
				// Load state miscellaneous parameter
				loadStateMiscellaneousParams(ste, gtnData, stateGrossDto.getStateCode());
				
				// Load SUTA wages for regular pay
				loadSutaTaxesWages(ste, gtnData, stateGrossDto, false);
			}
			
			if (!isWorkInResidentialState) {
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
			
			boolean isWorkInResidentialState = false;
			
			for (GtnStateGrossDataDetails stateGrossDto : gtnData.getStateSuppGrossDetails()) {
				// Sit Taxes for Supplemental pay
				
				if (!isWorkInResidentialState) {
					isWorkInResidentialState = stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2));
				}
				
				ste.setStateParameters(stateGrossDto.getStateCode() + DEFAULT_TAX_CODE,
						stateGrossDto.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)),   // is Resident
						gtnData.getIsExemptSwt() == 1 || hasExemptW4Swt(gtnData, stateGrossDto.getStateCode()), // is Exempt
						StateRounding.DEFAULTROUNDING, // Rounding option
						getStateAdditinalWh(gtnData, stateGrossDto.getStateCode()),  // Additional State Withholding 
						getYtdStateTaxable(gtnData, stateGrossDto.getStateCode() + TAX_CODE_SIT),  // YTD
						Money.zero(),  // Most Recent Withholding
						hasStateNonResCertificate(gtnData, gtnData.getResLocationCode().substring(0, 2))); //Has Non Res Certificate
				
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
			
			if (!isWorkInResidentialState) {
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
		if (gtnData.getIsForceSuiOnRes() == 0 && gtnData.getIsSuiResState() == 0 && gtnData.getIsSpecifySuiState() == 0) {
			sutaState = gtnData.getResStateCode();
		}
		ste.setUnemployment(sutaState  + DEFAULT_TAX_CODE, new Rate(gtnData.getSutaRates().get(sutaState)), gtnData.getIsExemptSuta() == 1);
	}
	
	// Load SUTA SurCharge.
	private void loadSutaSurChargeTaxes(STEPayrollCalculator ste, GtnGrossData gtnData, final String stateCode, final String localTaxCode) throws STEException {

		if (stateCode.equals("01")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.ALABAMA_EMPLOYMENT_SECURITY_ASSESSMENT, new Rate(0), false);	
		}

		if (stateCode.equals("04")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.ARIZONA_JOB_TRAINING_TAX, new Rate(0), false);	//Ticket #2583
		}

		if (stateCode.equals("06")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.CALIFORNIA_EMPLOYMENT_TRAINING_TAX, new Rate(0), false);	
		}

		if (stateCode.equals("10")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.DELAWARE_TRAINING_TAX, new Rate(0), false);	
		}

		if (stateCode.equals("11")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.DC_ADMINISTRATIVE_FUNDING_TAX, new Rate(0), false);	
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.DC_SOLVENCY_TAX, new Rate(0), false);	
		}

		if (stateCode.equals("13")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.GEORGIA_ADMINISTRATIVE_ASSESSMENT_TAX, new Rate(0), false);	
		}

		if (stateCode.equals("15")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.HAWAII_EMPLOYMENT_AND_TRAINING_TAX, new Rate(0), false);	
		}

		if (stateCode.equals("16")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.IDAHO_ADMINISTRATIVE_RESERVE, new Rate(0), false);	//Rate is EOR specific
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.IDAHO_WORKFORCE_DEVELOPMENT, new Rate(0), false);	//Rate is EOR specific
		}

		if (stateCode.equals("18")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.INDIANA_SKILLS_TRAINING_ASSESSMENT, new Rate(0), false);	
		}

		if (stateCode.equals("19")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.IOWA_ADMINISTRATIVE_SURCHARGE, new Rate(0), false);	
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.IOWA_RESERVE_FUND, new Rate(0), false);	
		}

		if (stateCode.equals("23")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MAINE_CSSF, new Rate(0), false);	
		}

		if (stateCode.equals("25")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MASSACHUSETTS_WORKFORCE_TRAINING_FUND, new Rate(0), false);	
			
			GtnGrossYtdData ytdStateGrossDto = gtnData.getYtdStateTaxGross().get(stateCode + localTaxCode);
			BigDecimal ytdStateGross = BigDecimal.ZERO;
			if (ytdStateGrossDto != null) {
				ytdStateGross = ytdStateGrossDto.getCalculatedOn();
			}
			ste.setMassachusettsEMAC(getMoney(ytdStateGross), new Rate(0.0036), null, false);					
		}

		if (stateCode.equals("27")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MINNESOTA_ADDITIONAL_ASSESSMENT, new Rate(0), false);	
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MINNESOTA_FEDERAL_LOAN_INTEREST_ASSESSMENT, new Rate(0), false);	
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MINNESOTA_WORKFORCE_ENHANCEMENT_FEE, new Rate(0), false);	
		}

		if (stateCode.equals("28")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MISSISSIPPI_WORKFORCE_TRAINING_ENHANCEMENT, new Rate(0), false);	
		}

		if (stateCode.equals("29")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MISSOURI_AUTOMATION_SURCHARGE, new Rate(0), false);	
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MISSOURI_SURCHARGE, new Rate(0), false);	
		}

		if (stateCode.equals("30")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.MONTANA_ADMINISTRATIVE_FUND_TAX, new Rate(0), false);	//Some Rates are EOR specific
		}

		if (stateCode.equals("32")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NEVADA_CAREER_ENHANCEMENT_PROGRAM, new Rate(0), false);	
		}

		if (stateCode.equals("33")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NEW_HAMPSHIRE_ADMINISTRATIVE_CONTRIBUTION, new Rate(0), false);	
		}

		if (stateCode.equals("34")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NJ_HEALTH_CARE_SUBSIDY_FUND, new Rate(0), false);	
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NJ_WORKFORCE_SWF, new Rate(0), false);	
		}

		if (stateCode.equals("36")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.NEW_YORK_REEMPLOYMENT_FUND, new Rate(0), false);	
		}

		if (stateCode.equals("44")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.RHODE_ISLAND_JOB_DEVELOPMENT_FUND, new Rate(0), false);	
		}

		if (stateCode.equals("45")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.SOUTH_CAROLINA_SUI_ADMIN_CONTINGENCY_ASSESSMENT_TAX, new Rate(0), false);	
		}

		if (stateCode.equals("46")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.SOUTH_DAKOTA_EMPLOYER_INVESTMENT_FEE_TAX, new Rate(0), false);	//Rate is EOR specific
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.SOUTH_DAKOTA_TRUST_FUND_FEE, new Rate(0), false);	//Rate is EOR specific
		}

		if (stateCode.equals("53")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.WASHINGTON_RATE_CLASS_1_THRU_19_EMPLOYMENT_ADMIN_FUND, new Rate(0), false);	
		}

		if (stateCode.equals("72")) {
			ste.setUnemploymentSurcharge(stateCode + DEFAULT_TAX_CODE, SurchargeTaxType.PUERTO_RICO_SPECIAL_ASSESSMENT_TAX, new Rate(0), false);	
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
		
		for (TaxItem tax : taxList) {
			stateCode = tax.getUniqueTaxID().substring(0, 2);
			localTaxCode = tax.getUniqueTaxID().substring(2, tax.getUniqueTaxID().length());
			localCode = localTaxCode.substring(0, 9);
			countyCode = localCode.substring(1, 4);
			featureCode = localCode.substring(5);
			fullLocation = (stateCode + localCode).replace("-", "");
			
			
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
					// Load Local Parameters
					
					if (localTaxCode.contains("ER_EHT-")) {
						
					} else if (localTaxCode.contains("ER_POP-")) {
						
					} else if (localTaxCode.contains("CITY")) {
						// City Taxes
					} else if (localTaxCode.contains("CNTY")) {
						// County Taxes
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
			return 54;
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
	
	
}
