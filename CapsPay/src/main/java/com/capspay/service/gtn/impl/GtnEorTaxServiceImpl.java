package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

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
import com.capspay.dto.gtn.GtnNonSymmetryTaxDataDto;
import com.capspay.dto.gtn.GtnOhioJeddDto;
import com.capspay.dto.gtn.TaxableGrossDto;
import com.capspay.model.eor.EorTax;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnEorTaxService;
import com.capspay.service.symmetry.SymmetryTaxCalculationService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.DateUtil;
import com.capspay.utils.GtnConstants;

@Transactional
@Service
public class GtnEorTaxServiceImpl extends GtnServiceHelper implements GtnEorTaxService {

	private static final Logger logger = LoggerFactory.getLogger(GtnEorTaxServiceImpl.class);
	
	@Autowired
	GtnCalculationService gtnCalculationService;
	
	@Autowired
	SymmetryTaxCalculationService symmetryTaxCalculationService;
	
	@Autowired
	GtnCalculationDao gtnCalculationDao;
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	
	public void processEmployees(Integer eorId, Long invoiceGroupId, String payDate, Integer updateUser) throws Exception {
		
		String type = "EOR";
		
		int prevWorkPeriod = 0;
		int firstWorkPeriod = 0;
		
		// Load FCR
		List<GtnFcrData> eorFcrList = gtnCalculationService.getEorFcrList(payDate);
		
		// Calculate & Load MTF
		
		// Load Taxable gross list
		List<TaxableGrossDto> grossList = gtnCalculationService.getTaxableGrossList(invoiceGroupId, type);
		
		
		if (grossList != null && !grossList.isEmpty()) {
			
			Iterator<TaxableGrossDto> listIteror = grossList.iterator();
			
			TaxableGrossDto grossRow = listIteror.next();
			
			GtnGrossData gtnData = null;
			
			// Load EOR Tax list
			Map<String, String> eorTaxList = gtnCalculationService.getEorTaxes();
			
			//Set State Unemployment info
			Map<String, BigDecimal> eorSutaRates = gtnCalculationService.getEorStateUnemploymentRates(eorId, invoiceGroupId, payDate);
			
			// Load EOR non symmetry taxes
			List<GtnNonSymmetryTaxDataDto> eorNonSymmetryTaxList = gtnCalculationService.getNonSymmetryTaxList(invoiceGroupId, payDate, GtnConstants.EOR);
			
			while (grossRow != null) {
				
				logger.info("EOR Taxes - Employee #: " + grossRow.getSsn());
				gtnData = new GtnGrossData();
			
				gtnData.setApplicableTaxList(eorTaxList);
				gtnData.setNonSymmetryTaxes(eorNonSymmetryTaxList);
				
				grossRow.setEorId(eorId);
				gtnData.setFcrList(eorFcrList);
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
						prevWorkPeriod = grossRow.getWorkPeriod();
						while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId() && prevWorkPeriod == grossRow.getWorkPeriod()) {
							
							gtnData.setTimecardHeaderId(grossRow.getTimecardHeaderId());
							gtnData.setWcCode(grossRow.getWcCode());
							
							if (grossRow.getRegisteredCorp() == 0) {
								//TODO: Set Unregistered corp
							}
							
							//Load Gross for Employee
							addWages(gtnData, grossRow, 0);
							
							if (listIteror.hasNext()) {
								grossRow = listIteror.next();
							} else {
								grossRow = null;
							}
						}	
						updateFederalandStateWages(gtnData);
						
						calculateNonSymmetryTaxes(gtnData);
						
						// Insert into PS_EOR_TAX
						saveEorTax(gtnData);
						
						if (grossRow != null && grossRow.getEorEmployeeId() == previousEorEmployeeId) {
							
							//next card is for same employee
							if (gtnData.getWorkMonth() != grossRow.getWorkMonth()) {
								clearMtdTaxes(gtnData);
							} else {
								updateMtdTaxes(gtnData);
							} 
							
							if (gtnData.getWorkQuarter() != grossRow.getWorkQuarter()) {
								clearQtdTaxes(gtnData);
							} else {
								updateQtdTaxes(gtnData);
							} 
							updateYtdTaxes(gtnData);
						}
						// TODO: Calculate Garnishments
						
						resetData(gtnData);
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
					
					gtnData.setSutaRates(eorSutaRates);
					
					boolean isAlreadyTaken = false;
				
					while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId()) {
						
						prevWorkPeriod = grossRow.getWorkPeriod();
						
						resetData(gtnData);
						
						while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId() && prevWorkPeriod == grossRow.getWorkPeriod()) {
							
							System.out.println(grossRow.getEorEmployeeId());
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
							
							if (!grossRow.getWorkGeoCode().equals(GtnConstants.DEFAULT_LOC_CODE) && !grossRow.getWorkState().equals(GtnConstants.DEFAULT_STATE_CODE)
									&& !gtnData.getResLocationCode().equals(GtnConstants.DEFAULT_LOC_CODE) && !gtnData.getResState().equals(GtnConstants.DEFAULT_STATE_CODE)) {
								// Has proper address.
								int jeddId = 0;

		            			if (grossRow.getWorkGeoCode().substring(0, 2).equals("39")) {
		            				
		            				//Store Additional JEDD info for this Ohio Geo code
		            				jeddId = getJeddInfo(grossRow.getWorkGeoCode());
		            			}
		            			
		            			//Load Gross for Employee
		            			addWages(gtnData, grossRow, jeddId);
		            			
		            			
							} else if (grossRow.getWorkGeoCode().equals(GtnConstants.DEFAULT_LOC_CODE) || grossRow.getWorkState().equals(GtnConstants.DEFAULT_STATE_CODE)) {
								gtnCalculationService.saveInvoiceMessage(gtnData.getInvoiceGroupId(), "GTN-EORTAX", gtnData.getUpdateUser(), "Employee - " + gtnData.getSsn() + " - " + gtnData.getLastName() + ApplicationConstants.STR_COMMA_SPACE + gtnData.getFirstName() + " - Invalid Work Location for Employee ");
							}
							
							if (listIteror.hasNext()) {
								grossRow = listIteror.next();
							} else {
								grossRow = null;
							}
							
						} 
						// Change in Period or Employee or EOD
						
						// TODO:
						// update MTD, QTD & YTD  
						
						// Clear employee level fields
						//STE.clearPayrollCalculations();
						
						// update state and federal wages
						updateFederalandStateWages(gtnData);
						// START STE Process
						
						gtnData.setCalculatedTaxList(symmetryTaxCalculationService.calculateTaxes(gtnData, isAlreadyTaken));
						
						// Calculate Medicare 2 taxes.
						
						// Calculate Non Symmetry Taxes
						
						
						// locate symmetry calculated FWT and give credit for calculated non Symmetry tax
						
						// Calculate Canada TAXES    	
						
						// Insert into PS_EOR_TAX
						saveEorTax(gtnData);
					}
				}
			}
		}
		
	}
	
	
	private int getJeddInfo(String workGeoCode) {
		
		int jeddId = 0;
		List<GtnOhioJeddDto> jeddInfoList = gtnCalculationService.getJeddInfo();
		if (jeddInfoList != null && !jeddInfoList.isEmpty()) {
			for (GtnOhioJeddDto ohioJeddDto : jeddInfoList) {
				if (ohioJeddDto.getGeoCodeOhioJedd().equals(workGeoCode)) {
					return getInt(ohioJeddDto.getOhioJeddId());
				}
			}
		}
		return jeddId;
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
					
					tax.setIsEmployeeTax(eorTax.getTaxId().contains("-ER_") ? 0 : 1);
					tax.setIsSupplementalPay(((eorTax.getTaxId().contains("-FIT-") || eorTax.getTaxId().contains("-SIT-")) && "SUPPLEMENTAL".equals(eorTax.getTaxPayType())) ? 1 : 0);
					
					if (!eorTax.getTaxId().startsWith("99-000-0000-")) {
						tax.setCountry("US");
					} else {
						//Picks up Country Code from Tax Id
						tax.setCountry(eorTax.getTaxId().substring(12, 14));
					}
					
					
					if (eorTax.getTaxPercentage().compareTo(BigDecimal.ZERO) > 0) {
						tax.setTaxRate(eorTax.getTaxPercentage());
					} else {
						tax.setTaxRate(getTaxRateIfAny(gtnData, eorTax.getTaxId(), eorTax.getTaxPayType()));
					}
					tax.setUpdateCount(0);
					tax.setDeleted(0);
					tax.setUpdateUser(gtnData.getUpdateUser());
					tax.setUpdateDatetime(DateUtil.getFullDate());
					tax.setCreateDatetime(DateUtil.getFullDate());
					tax.setIsPending(0);
					
					if (eorTax.getTaxPercentage().compareTo(BigDecimal.ZERO) > 0) {
						tax.setTaxRate(eorTax.getTaxPercentage());
					} else {
						// TODO:
						tax.setTaxRate(eorTax.getTaxPercentage());
					}
					
					tax.setState(getStateByCode(eorTax.getTaxGeoCode().substring(0, 2)));
					
					gtnCalculationDao.saveOrUpdateEorTaxes(tax);
				}
			}
		}
	}
	

	private BigDecimal getTaxRateIfAny(GtnGrossData gtnData, String taxId, String payType) {
		
		BigDecimal taxRate = null;
		
		if (taxId.endsWith("-000-0000-ER_FUTA-000")) {
			taxRate = gtnData.getFutaRate().multiply(new BigDecimal("100"));
		} else if (taxId.endsWith("-000-0000-ER_FUTA-SUP")) {
			taxRate = getFcrRate(gtnData, taxId.substring(0, 2)).multiply(new BigDecimal("100"));
		} else if (taxId.endsWith("-000-0000-ER_SUTA-000")) {
			taxRate = getSutaRate(gtnData, taxId.substring(0, 2));
		} else if ((taxId.endsWith("-000-0000-FIT-000") || taxId.endsWith("-000-0000-SIT-000")) &&  payType.equals("SUPPLEMENTAL")) {

			// TODO: Get SUPPLEMENTAL rate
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
			rc = stateHasSwt(stateCode);
		}
		return rc;
	}
	
	private int getInt(String s) {
		int tempInt = 0;
		try {
			tempInt = Integer.parseInt(s);
		} catch (Exception e) {}
		return tempInt;
	}

	public void setSymmetryTaxCalculationService(SymmetryTaxCalculationService symmetryTaxCalculationService) {
		this.symmetryTaxCalculationService = symmetryTaxCalculationService;
	}
}
