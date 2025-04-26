package com.capspay.service.gtn.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.math.BigDecimal;
import java.util.*;
import java.util.stream.Collectors;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.dto.gtn.*;
import com.capspay.model.gtn.InvoiceMessage;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.service.gtn.GtnBillingTaxService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.symmetry.SymmetryTaxCalculationService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.GtnConstants;
import com.symmetry.ste.OptionType;
import com.symmetry.ste.STEObjectPool;
import com.symmetry.ste.STEPayrollCalculator;
import static com.capspay.utils.ApplicationConstants.ERROR;
@Transactional
@Service(value = "gtnBillingTaxService")
public class GtnBillingTaxServiceImpl extends GtnServiceHelper implements GtnBillingTaxService {
	
private static final Logger logger = LoggerFactory.getLogger(GtnBillingTaxServiceImpl.class);
	
	@Autowired
	GtnCalculationService gtnCalculationService;
	
	@Autowired
	SymmetryTaxCalculationService symmetryTaxCalculationService;
	
	@Autowired
	GtnCalculationDao gtnCalculationDao;
	
	@Autowired
	STEObjectPool steObjectPool;

	@Autowired
	CommonDao commonDao;

	@Autowired
	InvoiceMessageDao invoiceMessageDao;
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean processEmployees(Integer eorId, Long invoiceGroupId, String payDate,
			Map<Integer, List<GtnDeductionDto>> deductionList, Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData, Integer updateUser) throws Exception {
		logger.info("processEmployees Started");
		String methodName = new Throwable().getStackTrace()[0].getMethodName(),step = "BillingTax",lastName="",firstName="",last4ssn="";
		Integer eorEmpId =0;

		STEPayrollCalculator ste = null;
		
		try {
			commonDao.saveAPILog(methodName, step, "BillingTax-processEmployees Started :"+invoiceGroupId, updateUser + "");
			ste = steObjectPool.checkOut();
			
			String arch = System.getProperty("os.name", EMPTY_STRING);
			if (arch.toLowerCase().contains("win")) {
	   			ste.setOption(OptionType.LOGGING_LEVEL, "DEBUG");
	   			ste.setOption(OptionType.LOGFILE_DIRECTORY, "C:\\SymmetryLogs");    
			}
			
			String type = "BILL";
			int prevPayPeriod = 0;
			int prevWorkPeriod = 0;
			Long prevTimecardHeaderId = 0L;
			
			List<GtnFcrData> billingFcrList = gtnCalculationService.getBillingFcrList(invoiceGroupId, payDate);
			List<GtnFcrBCRData> billingFcrBCRList = gtnCalculationService.getBillingFcrBCRList(invoiceGroupId, payDate);
			// Load Taxable gross list
			List<TaxableGrossDto> grossList = gtnCalculationService.getTaxableGrossList(invoiceGroupId, type);
			//Retrieve check per timecard details
			Integer checkPerTimecard = null;
			if(grossList!=null && !grossList.isEmpty()) {
				checkPerTimecard = grossList.get(0).getIsPaySheetPerTimecard();
			}
			if (grossList != null && !grossList.isEmpty()) {
				
				Iterator<TaxableGrossDto> listIteror = grossList.iterator();
				
				TaxableGrossDto grossRow = listIteror.next();
				
				// Load EOR Tax list
				Map<String, String> billingTaxList = gtnCalculationService.getBillingTaxes();
				
				//Set State Unemployment info
				Map<String, BigDecimal> billingSutaRates = gtnCalculationService.getBillingStateUnemploymentRates(eorId, grossRow.getClientId(), invoiceGroupId, payDate);
				
				// Load EOR non symmetry taxes
				List<GtnNonSymmetryTaxDataDto> billingNonSymmetryTaxList = gtnCalculationService.getNonSymmetryTaxList(invoiceGroupId, payDate, GtnConstants.BILLING);
				
				GtnGrossData gtnData = null;
				
				GtnGrossData gtnDataDto = new GtnGrossData();
				gtnDataDto.setInvoiceGroupId(invoiceGroupId);
				gtnDataDto.setEorId(eorId);
				gtnDataDto.setPayDate(payDate);
				gtnDataDto.setEorEmployeeId(null);
				gtnDataDto.setOrigAddressPayDate(payDate);
				
				List<GtnYtdTaxGrossDto> employeesYtdGrossList = gtnCalculationService.loadEmployeesBillingYtdGross(gtnDataDto, false);
				List<GtnYtdTaxGrossDto> empYtdGrossList = null;
				
				List<GtnYtdTaxGrossDto> employeesQtdGrossList = gtnCalculationService.loadEmployeesBillingQtdGross(gtnDataDto);
				List<GtnYtdTaxGrossDto> empQtdGrossList = null;
				
				List<GtnYtdTaxGrossDto> employeesBillingMtdGrossList = gtnCalculationService.loadEmployeesBillingMtdGross(gtnDataDto);
				List<GtnYtdTaxGrossDto> empBillingMtdGrossList = null;
				
				List<GtnYtdTaxGrossDto> employeesEorMtdGrossList = gtnCalculationService.loadEmployeesMtdGross(gtnDataDto);
				List<GtnYtdTaxGrossDto> empEorMtdGrossList = null;
				
				String effectiveAddressDate = StringUtils.isNotBlank(gtnDataDto.getOrigAddressPayDate()) ? gtnDataDto.getOrigAddressPayDate() : gtnDataDto.getPayDate();
				List<GtnFederalWhCertificateDto> certificatesList = gtnCalculationDao.getFedW4Info(gtnDataDto.getInvoiceGroupId(), gtnDataDto.getPayDate(), effectiveAddressDate);
				List<GtnFederalWhCertificateDto> empcertificateList = null;
				
				String originalW4Paydate = "";
				if(grossRow.getIsAdjustOrigFedStateW4()==1 || grossRow.getIsAdjustOrigGeocode()==1) {
					originalW4Paydate = gtnCalculationDao.getOriginalPayDate(gtnDataDto.getInvoiceGroupId());
				}
				
				List<GtnStateW4Dto> employeesStateW4List = null;
				if (grossRow.getIsAdjustOrigFedStateW4() == 1 && StringUtils.isNotBlank(gtnDataDto.getOrigW4PayDate())) {
					employeesStateW4List = gtnCalculationDao.getStateW4Info(gtnDataDto.getInvoiceGroupId(), "", gtnDataDto.getOrigW4PayDate());
				} else {
					employeesStateW4List = gtnCalculationDao.getStateW4Info(gtnDataDto.getInvoiceGroupId(), "", gtnDataDto.getPayDate());
				}
				List<GtnStateW4Dto> empStateW4List = null;	
						
				while (grossRow != null) {
					lastName=grossRow.getLastName();
					firstName=grossRow.getFirstName();
					String ssn=grossRow.getSsn().trim();
					last4ssn=ssn.substring(ssn.length()-4);
					eorEmpId=grossRow.getEorEmployeeId();
					//logger.info("Billing Taxes - Employee #: " + grossRow.getSsn());
					gtnData = new GtnGrossData();
					//gtnData.setNonTaxableFicaAndMediGrossValue(grossRow.getNonTaxableFicaAndMediGrossValue());
					gtnData.setApplicableTaxList(billingTaxList);
					gtnData.setSutaRates(billingSutaRates);
					gtnData.setNonSymmetryTaxes(billingNonSymmetryTaxList);
					
					gtnData.setFcrList(billingFcrList);
					gtnData.setFcrBCRList(billingFcrBCRList);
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
					gtnData.setIsCfwtExempt(grossRow.getIsCfwtExempt());
					gtnData.setIsExemptFwt(grossRow.getIsExemptFwt());
					gtnData.setIsExemptFica(grossRow.getIsExemptFica());
					gtnData.setIsExemptFicaEmployer(grossRow.getIsExemptFica());
					gtnData.setIsExemptMedi(grossRow.getIsExemptMedi());
					gtnData.setIsExemptFuta(grossRow.getIsExemptFuta());
					gtnData.setIsExemptSwt(grossRow.getIsExemptSwt());
					gtnData.setIsExemptSuta(grossRow.getIsExemptSuta());
					gtnData.setNumberOfInvoicesInInvoiceGroup(grossRow.getNumberOfInvoicesInInvoiceGroup());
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
					
					int eorEmployeeId = gtnData.getEorEmployeeId();
					// Load deductions
					gtnData.setDeductionList(deductionList.get(gtnData.getEorEmployeeId()));
					
					// Load MTD local tax rates - override from Symmetry tax
					gtnData.setMtdLocalTaxes(mtdLocalTaxLimitData);
					
					// Load Employee Address - P & M
					gtnCalculationService.loadEmployeeAddress(gtnData, gtnData.getEorEmployeeId(), payDate); 
					
					if (GtnConstants.CORP_EMPLOYEE.equalsIgnoreCase(gtnData.getEmployeeType())) {
						// CORP
						gtnData.setTimecardHeaderId(grossRow.getTimecardHeaderId());
						gtnData.setCalculatedTaxList(new ArrayList<GtnCalculatedTaxData>());
						while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId()) {
							prevPayPeriod = grossRow.getPayPeriod();
							prevWorkPeriod = grossRow.getWorkPeriod();
							prevTimecardHeaderId = grossRow.getTimecardHeaderId();
							
							resetData(gtnData);
							while ((checkPerTimecard != null && checkPerTimecard.compareTo(1) == 0)
									? (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId() && prevWorkPeriod == grossRow.getWorkPeriod()
									&& (prevTimecardHeaderId.compareTo(grossRow.getTimecardHeaderId()) == 0) && prevPayPeriod == grossRow.getPayPeriod())
									: (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId() && prevWorkPeriod == grossRow.getWorkPeriod()
									&& ((prevTimecardHeaderId.compareTo(grossRow.getTimecardHeaderId()) == 0) || gtnData.getNumberOfInvoicesInInvoiceGroup() <= 1)
									&& prevPayPeriod == grossRow.getPayPeriod())) {
								
								gtnData.setWcCode(grossRow.getWcCode());
								if(grossRow.getIsSupplementalPay() == 0) {
									gtnData.setNonTaxableFicaAndMediGrossValue(gtnData.getNonTaxableFicaAndMediGrossValue().add(grossRow.getNonTaxableFicaAndMediGrossValue()));
									gtnData.setNonTaxableSDIGrossValue(gtnData.getNonTaxableSDIGrossValue().add(grossRow.getNonTaxableSDIGrossValue()));
								} else {
									gtnData.setNonTaxableFicaAndMediGrossSupplementalValue(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue().add(grossRow.getNonTaxableFicaAndMediGrossValue()));
									gtnData.setNonTaxableSDIGrossSupplementalValue(gtnData.getNonTaxableSDIGrossSupplementalValue().add(grossRow.getNonTaxableSDIGrossValue()));
								}
								
								if (!grossRow.getWorkCountry().equalsIgnoreCase(GtnConstants.CNTRY_USA) && !grossRow.getWorkCountry().equalsIgnoreCase(GtnConstants.CNTRY_US)) {
									//For work outside the US, substitute US Resident address
									grossRow.setWorkGeoCode(gtnData.getResLocationCode());
									grossRow.setWorkState(gtnData.getResState());
									grossRow.setWorkSchoolDistrictCode(gtnData.getResSchoolDistrictCode());
									grossRow.setWorkTransitDistrictCode(gtnData.getResTransitDistrictCode());
									grossRow.setWorkMunicipalityCode(gtnData.getResMunicipalityCode());
								}
								if (!grossRow.getWorkGeoCode().equals(GtnConstants.DEFAULT_LOC_CODE) && !grossRow.getWorkState().equals(GtnConstants.DEFAULT_STATE_CODE)
										&& !gtnData.getResLocationCode().equals(GtnConstants.DEFAULT_LOC_CODE) && !gtnData.getResState().equals(GtnConstants.DEFAULT_STATE_CODE)) {
									int jeddId = 0;
									//Load Gross for Employee
									addWages(gtnData, grossRow, jeddId);
								} else if (grossRow.getWorkGeoCode().equals(GtnConstants.DEFAULT_LOC_CODE) || grossRow.getWorkState().equals(GtnConstants.DEFAULT_STATE_CODE)) {
									gtnCalculationService.saveInvoiceMessage(gtnData.getInvoiceGroupId(), "GTN-BILLTX", ApplicationConstants.ERROR, updateUser, "Employee - " + gtnData.getSsn() + " - " + gtnData.getLastName() + ApplicationConstants.STR_COMMA_SPACE + gtnData.getFirstName() + " - Invalid Work Location for Invoice Group " + gtnData.getInvoiceGroupId());
									return false;
								}
								
								if (listIteror.hasNext()) {
									grossRow = listIteror.next();
								} else {
									grossRow = null;
								}
							}
							
							// CalculateNonsymmetry Taxes
							calculateNonSymmetryTaxes(gtnData);
							// gtnData.setCalculatedTaxList(symmetryTaxCalculationService.calculateTaxes(gtnData, false));
							
							// Insert into Tc_Timecard_Billing_Tax
							gtnCalculationService.saveBillingTax(gtnData);
						
							//Change of Work/Pay Period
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
							
							resetData(gtnData);
							
						}
					} else {
						
						/*gtnCalculationService.loadEmployeeInfo(gtnData, true);*/
					
						empcertificateList = certificatesList.stream()
															.filter(e -> e.getEorEmployeeId()==eorEmployeeId)
															.collect(Collectors.toList());
						empStateW4List = employeesStateW4List.stream()
															.filter(e -> e.getEorEmployeeId()==eorEmployeeId)
															.collect(Collectors.toList());
						if (!gtnCalculationService.loadEmployeeInfo(gtnData, empcertificateList, false, empStateW4List)) {
							return false;
						}
						
						// Load SUI, Federal, State, and Local (if any) Withholding info
						String savedWorkState = ApplicationConstants.EMPTY_STRING;
						
						gtnData.setTimecardHeaderId(grossRow.getTimecardHeaderId());
						gtnData.setStartOfWeek(grossRow.getStartOfWeek());
						gtnData.setWorkStartDate(grossRow.getWorkStartDate());
						gtnData.setWorkEndDate(grossRow.getWorkEndDate());
						
						// Load YTD for employee
						//gtnCalculationService.loadEorEmployeeBillingYtdGross(gtnData, false);
						empYtdGrossList =  employeesYtdGrossList.stream()
																.filter(e -> e.getEorEmployeeId()==eorEmployeeId)
																.collect(Collectors.toList());
						gtnCalculationService.loadEorEmployeeBillingYtdGross(gtnData, empYtdGrossList);
						
						// Load QTD for employee
					// gtnCalculationService.loadEorEmployeeBillingQtdGross(gtnData); 
						empQtdGrossList = employeesQtdGrossList.stream()
								.filter(e -> e.getEorEmployeeId() == eorEmployeeId)
								.collect(Collectors.toList());
						gtnCalculationService.loadEorEmployeeBillingQtdGross(gtnData, empQtdGrossList);
						
						// load MTD for employee
						//gtnCalculationService.loadEorEmployeeBillingMtdGross(gtnData);
						empBillingMtdGrossList = employeesBillingMtdGrossList.stream()
								.filter(e -> e.getEorEmployeeId() == eorEmployeeId)
								.collect(Collectors.toList());
						gtnCalculationService.loadEorEmployeeBillingMtdGross(gtnData, empBillingMtdGrossList);
						
						//Load EOR Employee MTDs - need for Denver taxes
						//gtnCalculationService.loadEorEmployeeMtdGross(gtnData);
						empEorMtdGrossList = employeesEorMtdGrossList.stream()
								.filter(e -> e.getEorEmployeeId() == eorEmployeeId)
								.collect(Collectors.toList());		
						gtnCalculationService.loadEorEmployeeMtdGross(gtnData, empEorMtdGrossList);
						
						
						
						
						gtnData.setIsForceSuiOnRes(grossRow.getIsForceSuiOnRes());
						
						if (grossRow.getIsForceSuiOnRes() == 1 &&  StringUtils.isNotBlank(gtnData.getResStateCode()) && GtnConstants.STR_ZERO_ZERO.equalsIgnoreCase(gtnData.getResStateCode())
								&& GtnConstants.STR_NINTY_NINE.equalsIgnoreCase(gtnData.getResStateCode())) {
							gtnData.setSutaStateCode(gtnData.getResStateCode());
						}
						
						gtnData.setAdditionalFuta(BigDecimal.ZERO);
						gtnData.setFutaSubjectWages(BigDecimal.ZERO);
						gtnData.setAdditionalSutaWages(BigDecimal.ZERO);
						gtnData.setAdditionalBCRSutaWages(BigDecimal.ZERO);
						boolean isAlreadyTaken = false;
						
						while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId()) {
							prevPayPeriod = grossRow.getPayPeriod();
							prevWorkPeriod = grossRow.getWorkPeriod();
							prevTimecardHeaderId = grossRow.getTimecardHeaderId();
							
							resetData(gtnData);

							while ((checkPerTimecard != null && checkPerTimecard.compareTo(1) == 0)
									? (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId() && prevWorkPeriod == grossRow.getWorkPeriod()
									&& (prevTimecardHeaderId.compareTo(grossRow.getTimecardHeaderId()) == 0) && prevPayPeriod == grossRow.getPayPeriod())
									: (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId() && prevWorkPeriod == grossRow.getWorkPeriod() //Perform Calculations on a "Period" basis, e.g. Weekly, Monthly, etc.
									&& ((prevTimecardHeaderId.compareTo(grossRow.getTimecardHeaderId()) == 0) || gtnData.getNumberOfInvoicesInInvoiceGroup() <= 1) //Break on TCH if 1 Invoice per Batch
									&& prevPayPeriod == grossRow.getPayPeriod())) {

								gtnData.setPayPeriod(grossRow.getPayPeriod());
								gtnData.setPayMonth(grossRow.getPayMonth());
								gtnData.setPayQuarter(grossRow.getPayQuarter());
								
								gtnData.setWorkPeriod(grossRow.getWorkPeriod());
								gtnData.setWorkMonth(grossRow.getWorkMonth());
								gtnData.setWorkQuarter(grossRow.getWorkQuarter());
								if(grossRow.getIsSupplementalPay() == 0) {
									gtnData.setNonTaxableFicaAndMediGrossValue(gtnData.getNonTaxableFicaAndMediGrossValue().add(grossRow.getNonTaxableFicaAndMediGrossValue()));
									gtnData.setNonTaxableSDIGrossValue(gtnData.getNonTaxableSDIGrossValue().add(grossRow.getNonTaxableSDIGrossValue()));
									
								} else {
									gtnData.setNonTaxableFicaAndMediGrossSupplementalValue(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue().add(grossRow.getNonTaxableFicaAndMediGrossValue()));
									gtnData.setNonTaxableSDIGrossSupplementalValue(gtnData.getNonTaxableSDIGrossSupplementalValue().add(grossRow.getNonTaxableSDIGrossValue()));
								}
								
								if (!savedWorkState.equals(grossRow.getWorkState()) && !gtnData.getResState().equals(grossRow.getWorkState())) {
									//Load State W-4 Info, if required
									empStateW4List = employeesStateW4List.stream()
											.filter(e -> e.getEorEmployeeId()==eorEmployeeId)
											.collect(Collectors.toList());
									gtnCalculationService.loadStateW4Info(gtnData, grossRow.getWorkGeoCode().substring(0, 2), grossRow.getWorkState(), empStateW4List);
									savedWorkState = grossRow.getWorkState();
								}
								
								gtnData.setTimecardHeaderId(grossRow.getTimecardHeaderId());
								gtnData.setWcCode(grossRow.getWcCode());
								
								// Load current period for employee
								gtnCalculationService.loadBillingEmployeeCurrentPeriodList(gtnData);
							
								if (!grossRow.getWorkCountry().equalsIgnoreCase(GtnConstants.CNTRY_USA) && !grossRow.getWorkCountry().equalsIgnoreCase(GtnConstants.CNTRY_US)) {
									//For work outside the US, substitute US Resident address
									grossRow.setWorkGeoCode(gtnData.getResLocationCode());
									grossRow.setWorkState(gtnData.getResState());
									grossRow.setWorkMunicipalityCode(gtnData.getResMunicipalityCode());
									grossRow.setWorkSchoolDistrictCode(gtnData.getResSchoolDistrictCode());
									grossRow.setWorkTransitDistrictCode(gtnData.getResTransitDistrictCode());
								}
								
								if (!grossRow.getWorkGeoCode().equals(GtnConstants.DEFAULT_LOC_CODE)
										&& !grossRow.getWorkState().equals(GtnConstants.DEFAULT_STATE_CODE)
										&& !gtnData.getResLocationCode().equals(GtnConstants.DEFAULT_LOC_CODE)
										&& !gtnData.getResState().equals(GtnConstants.DEFAULT_STATE_CODE)) {
									int jeddId = 0;
									
									addWages(gtnData, grossRow, jeddId);
			            			
								} else if (grossRow.getWorkGeoCode().equals(GtnConstants.DEFAULT_LOC_CODE) || grossRow.getWorkState().equals(GtnConstants.DEFAULT_STATE_CODE)) {
									gtnCalculationService.saveInvoiceMessage(gtnData.getInvoiceGroupId(), "GTN-BILLTX", ApplicationConstants.ERROR, updateUser, "Employee - " + gtnData.getSsn() + " - " + gtnData.getLastName() + ApplicationConstants.STR_COMMA_SPACE + gtnData.getFirstName() + " - Invalid Work Location for Invoice Group " + gtnData.getInvoiceGroupId());
									return false;
								}
								if (listIteror.hasNext()) {
									grossRow = listIteror.next();
								} else {
									grossRow = null;
								}
							} 
							// Change in Period or Employee or EOD
							// Clear employee level fields
							// TODO : Period
							String workEndDate = gtnData.getWorkEndDate();
							
							if (gtnData.getOrigW4PayDate() != null && !gtnData.getOrigW4PayDate().isEmpty() ) {
								workEndDate = gtnData.getOrigW4PayDate();
							} else if (gtnData.getOrigAddressPayDate() != null && !gtnData.getOrigAddressPayDate().isEmpty()) {
								workEndDate = gtnData.getOrigAddressPayDate();
							} else {
								workEndDate = gtnData.getPayDate();
							}
							
							// update state and federal wages
							updateFederalandStateWages(gtnData);
							
							isAlreadyTaken = true;
							// START STE Process
							
							gtnData.setIsBilling(1);
							
							gtnData.setCalculatedTaxList(symmetryTaxCalculationService.calculateTaxes(ste, gtnData));
							
							// Calculate non symmetry taxes
							calculateNonSymmetryTaxes(gtnData);
							
							// Insert into Tc_Timecard_Billing_Tax
							gtnCalculationService.saveBillingTax(gtnData);
//							
							//Change of Work/Pay Period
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
							
						}
					}
				}
			}
		} catch (Exception e) {
			saveInvoiceMessage(invoiceGroupId, updateUser, "GTN-BillingTax","Symmetry Tax Calculation Error for Employee : "+lastName+", "+firstName+", "+last4ssn);
			commonDao.saveAPILog(methodName, step, "Exception occurred in BillingTax-processEmployees for Emp : "+eorEmpId+" and invoiceGroup :"+invoiceGroupId+"-"+ ExceptionUtils.getStackTrace(e), updateUser + "");
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return false;
		} finally {
			if (ste != null) {
				steObjectPool.checkIn(ste);
			}
		}
		commonDao.saveAPILog(methodName, step, "BillingTax-processEmployees Completed :"+invoiceGroupId, updateUser + "");
		logger.info("processEmployees Completed");
		return true;
	}

	private void saveInvoiceMessage(Long invoiceGroupId, Integer updateUser, String messageType, String message) {
		InvoiceMessage invoiceMessage = new InvoiceMessage();
		invoiceMessage.setSeverity(ERROR);
		invoiceMessage.setMessageType(messageType);
		invoiceMessage.setDeleted(0);
		invoiceMessage.setMessage(message);
		invoiceMessage.setCreatedUser(updateUser);
		invoiceMessage.setInvoiceGroupId(invoiceGroupId);
		if (invoiceMessage.getInvoiceGroupId() == null || invoiceMessage.getInvoiceGroupId() == 0) {
			invoiceMessage.setInvoiceGroupId(null);
		}
		if (invoiceMessage.getInvoiceSheetId() == null || invoiceMessage.getInvoiceSheetId() == 0) {
			invoiceMessage.setInvoiceSheetId(null);
		}
		invoiceMessage.setCreatedDatetime(new Date());
		this.invoiceMessageDao.saveInvoiceMessage(invoiceMessage);
		logger.info(invoiceMessage.getMessage());
	}
}
