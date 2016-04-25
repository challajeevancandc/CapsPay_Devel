package com.capspay.service.symmetry.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.GtnConstants.STE_ZERO_HOURS;
import static com.capspay.utils.GtnConstants.TAX_CODE_FEDERAL;
import static com.capspay.utils.GtnConstants.TAX_CODE_SIT;

import java.math.BigDecimal;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.dto.gtn.GtnGrossDataDetail;
import com.capspay.dto.gtn.GtnStateGrossDataDetails;
import com.capspay.dto.gtn.GtnStateW4Dto;
import com.capspay.service.symmetry.SymmetryTaxCalculationService;
import com.capspay.utils.DateUtil;
import com.symmetry.ste.CalcMethod;
import com.symmetry.ste.FederalFilingStatus;
import com.symmetry.ste.Hours;
import com.symmetry.ste.Money;
import com.symmetry.ste.Rate;
import com.symmetry.ste.STEException;
import com.symmetry.ste.STEObjectPool;
import com.symmetry.ste.STEPayrollCalculator;
import com.symmetry.ste.StateRounding;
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
		
		// Load state wages
		loadStateWagesAndParms(ste, gtnData);
		
		// Set all applicable tax types from each location		
		List<GtnGrossDataDetail> locationGrossDetails =  gtnData.getLocationGrossDetails();
		for (GtnGrossDataDetail	locationGrossDetail : locationGrossDetails) {
			ste.setTaxList(locationGrossDetail.getLocationCode(), gtnData.getResLocationCode().equals(locationGrossDetail.getLocationCode()), null, null);
		}
		
		// Finally add resident location to handle resident working in other states
		ste.setTaxList(gtnData.getResLocationCode(), true, null, null);
		
		// local wages, set other set State Miscellaneous Parameters, POP taxes if any
		
		// Load pre tax deductions
		
		// calculate taxes
		ste.calculateTaxes(); //Calculate SUI Related Taxes based on Total (Federal) Gross when "Force SUI" in effect 	
		
		// retrieve taxes
		
		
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
					STE_ZERO_HOURS,  // hours 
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
					STE_ZERO_HOURS, 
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
			for (GtnStateGrossDataDetails stateGross : gtnData.getStateGrossDetails()) {
				// Sit Taxes for Regular pay
				ste.setStateParameters(stateGross.getStateCode() + TAX_CODE_SIT, stateGross.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)), false, StateRounding.DEFAULTROUNDING, Money.zero(), Money.zero(), Money.zero(), false);
				ste.setCalculationMethod(stateGross.getStateCode() + TAX_CODE_SIT, CalcMethod.ANNUALIZED, CalcMethod.NONE);
				ste.setWages(stateGross.getStateCode() + TAX_CODE_SIT, WageType.REGULAR, new Hours(stateGross.getStateHours()), new Money(stateGross.getStateWages()), Money.zero(), Money.zero(), Money.zero());
				
				// Load state miscellaneous parameter
				loadStateMiscellaneousParams(ste, gtnData, stateGross.getStateCode());
				
				// Load SUTA Taxes
			}
		}
		
		if (gtnData.getStateSuppGrossDetails() != null && !gtnData.getStateSuppGrossDetails().isEmpty()) {
			for (GtnStateGrossDataDetails stateGross : gtnData.getStateSuppGrossDetails()) {
				// Sit Taxes for Supplemental pay
				ste.setStateParameters(stateGross.getStateCode() + TAX_CODE_SIT, stateGross.getStateCode().equals(gtnData.getResLocationCode().substring(0, 2)), false, StateRounding.DEFAULTROUNDING, Money.zero(), Money.zero(), Money.zero(), false);
				ste.setCalculationMethod(stateGross.getStateCode() + TAX_CODE_SIT, CalcMethod.ANNUALIZED, CalcMethod.FLAT);
				ste.setWages(stateGross.getStateCode() + TAX_CODE_SIT, WageType.REGULAR, new Hours(stateGross.getStateHours()), new Money(stateGross.getStateWages()), Money.zero(), Money.zero(), Money.zero());
				
				// Load state miscellaneous parameter
				loadStateMiscellaneousParams(ste, gtnData, stateGross.getStateCode());
				
				// Load SUTA Taxes
			}
		}
	}
	
	// Load miscellaneous parameters for the state
	private void loadStateMiscellaneousParams(STEPayrollCalculator ste, GtnGrossData gtnData, final String stateCode) throws STEException {

		List<GtnStateW4Dto> stateParmsList = gtnData.getStateW4InfoList().get(stateCode);
		
		if (stateParmsList != null && !stateParmsList.isEmpty()) {
			for (GtnStateW4Dto stateParam : stateParmsList) {
				logger.info("Loaded miscellaneous parameters " + stateParam.getInternalParmName() + " with value " + stateParam.getParmValue()) ;
				ste.setStateMiscellaneousParameters(stateCode + "-000-0000", stateParam.getInternalParmName(), stateParam.getParmValue());
			}
		}
		
	}
	
	private void loadSutaTaxes(STEPayrollCalculator ste, GtnGrossData gtnData, final String stateCode) {
		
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
