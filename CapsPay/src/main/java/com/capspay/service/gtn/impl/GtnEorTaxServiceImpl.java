package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.model.gtn.InvoiceMessage;
import com.capspay.service.symmetry.PayCalcService;
import org.apache.commons.lang.StringUtils;
import org.apache.commons.lang.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dto.gtn.CanadaTaxsDto;
import com.capspay.dto.gtn.GtnCalculatedTaxData;
import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.gtn.GtnFcrData;
import com.capspay.dto.gtn.GtnFederalWhCertificateDto;
import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.dto.gtn.GtnNonSymmetryTaxDataDto;
import com.capspay.dto.gtn.GtnOhioJeddDto;
import com.capspay.dto.gtn.GtnStateW4Dto;
import com.capspay.dto.gtn.GtnYtdTaxGrossDto;
import com.capspay.dto.gtn.MtdLocalTaxLimitData;
import com.capspay.dto.gtn.TaxOverrideAmountDto;
import com.capspay.dto.gtn.TaxableGrossDto;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnEorTaxService;
import com.capspay.service.symmetry.SymmetryTaxCalculationService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.GtnConstants;
import com.symmetry.ste.CalcMethod;
import com.symmetry.ste.FederalFilingStatus;
import com.symmetry.ste.Hours;
import com.symmetry.ste.Money;
import com.symmetry.ste.OptionType;
import com.symmetry.ste.Rate;
import com.symmetry.ste.STEObjectPool;
import com.symmetry.ste.STEPayrollCalculator;
import com.symmetry.ste.StateRounding;
import com.symmetry.ste.SurchargeTaxType;
import com.symmetry.ste.WageType;

import static com.capspay.utils.ApplicationConstants.ERROR;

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
	
	@Autowired
	STEObjectPool steObjectPool;
	
	@Autowired
	Environment environment;
	
	@Autowired
	CommonDao commonDao;

	@Autowired
	InvoiceMessageDao invoiceMessageDao;

	@Autowired
	private PayCalcService payCalcService;
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)

	public boolean processEmployees(Integer eorId, Long invoiceGroupId, String payDate, Map<Integer, 
			List<GtnDeductionDto>> deductionList, Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData, Integer updateUser) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName(),updatedUser = updateUser+"",step = "EORTax",lastName="",firstName="",last4ssn="";
		Integer eorEmpId =0;
		logger.info("processEmployees - Started");
		STEPayrollCalculator ste = null;
		
		try {
			commonDao.saveAPILog(methodName, step, "EOR-processEmployees Started :"+invoiceGroupId, updateUser + "");
			ste = steObjectPool.checkOut();
			commonDao.saveAPILog(methodName, step, "STE checkedOut for Invoice Group Id : -" +invoiceGroupId,updatedUser);
			
			String arch = System.getProperty("os.name", "");
			if (arch.toLowerCase().contains("win")) {
	   			ste.setOption(OptionType.LOGGING_LEVEL, "DEBUG");
	   			ste.setOption(OptionType.LOGFILE_DIRECTORY, "C:\\SymmetryLogs");    
			} else {
				ste.setOption(OptionType.LOGGING_LEVEL, "DEBUG");
	   			ste.setOption(OptionType.LOGFILE_DIRECTORY, environment.getProperty("SYMMETRY_LOGS"));
			}
			
			String type = "EOR";
			
			int prevWorkPeriod = 0;
			int prevWorkLocation = 0;
			int firstWorkPeriod = 0;
			
			// Load FCR
			List<GtnFcrData> eorFcrList = gtnCalculationService.getEorFcrList(payDate);
			commonDao.saveAPILog(methodName, step, eorFcrList.size()+" EOR FCR loaded  for Invoice Group Id : -" +invoiceGroupId,updatedUser);
			// Load Taxable gross list
			List<TaxableGrossDto> grossList = gtnCalculationService.getTaxableGrossList(invoiceGroupId, type);
			commonDao.saveAPILog(methodName, step, grossList.size()+" Taxable gross loaded  for Invoice Group Id : -" +invoiceGroupId,updatedUser);
			
			// Tax Override List
			List<TaxOverrideAmountDto> taxOverrideAmountDetails = gtnCalculationService.getTaxOverrideAmountList(invoiceGroupId);
			
			if (grossList != null && !grossList.isEmpty()) {

				payCalcService.calculateCanadaTaxes(invoiceGroupId);

				Iterator<TaxableGrossDto> listIteror = grossList.iterator();
				
				TaxableGrossDto grossRow = listIteror.next();
				
				GtnGrossData gtnData = null;
				
				// Load EOR Tax list
				Map<String, String> eorTaxList = gtnCalculationService.getEorTaxes();
				commonDao.saveAPILog(methodName, step, eorTaxList.size()+" EOR Tax loaded  for Invoice Group Id : -" +invoiceGroupId,updatedUser);
				//Set State Unemployment info
				Map<String, BigDecimal> eorSutaRates = gtnCalculationService.getEorStateUnemploymentRates(eorId, invoiceGroupId, payDate);
				commonDao.saveAPILog(methodName, step, eorSutaRates.size()+" State Unemployment rates loaded  for Invoice Group Id : -" +invoiceGroupId,updatedUser);
				// Load EOR non symmetry taxes
				List<GtnNonSymmetryTaxDataDto> eorNonSymmetryTaxList = gtnCalculationService.getNonSymmetryTaxList(invoiceGroupId, payDate, GtnConstants.EOR);
				commonDao.saveAPILog(methodName, step, eorNonSymmetryTaxList.size()+" EOR non symmetry taxes loaded  for Invoice Group Id : -" +invoiceGroupId,updatedUser);
				
				// Load YTD for employee
				GtnGrossData gtnDataDto = new GtnGrossData();
				gtnDataDto.setInvoiceGroupId(invoiceGroupId);
				gtnDataDto.setEorId(eorId);
				gtnDataDto.setPayDate(payDate);
				gtnDataDto.setEorEmployeeId(null);
				gtnDataDto.setOrigAddressPayDate(payDate);
				List<GtnYtdTaxGrossDto> employeesYtdGrossList = gtnCalculationService.loadEmployeesYtdGross(gtnDataDto, false);// isAdjustment false
				List<GtnYtdTaxGrossDto> empYtdGrossList = null;
				
				List<GtnYtdTaxGrossDto> employeesQtdGrossList = gtnCalculationService.loadEmployeesQtdGross(gtnDataDto);
				List<GtnYtdTaxGrossDto> empQtdGrossList = null;
				
				List<GtnYtdTaxGrossDto> employeesmtdGrossList = gtnCalculationService.loadEmployeesMtdGross(gtnDataDto);
				List<GtnYtdTaxGrossDto> empMtdGrossList = null;
				
				String effectiveAddressDate = StringUtils.isNotBlank(gtnDataDto.getOrigAddressPayDate()) ? gtnDataDto.getOrigAddressPayDate() : gtnDataDto.getPayDate();
				List<GtnFederalWhCertificateDto> certificatesList = gtnCalculationDao.getFedW4Info(gtnDataDto.getInvoiceGroupId(), gtnDataDto.getPayDate(), effectiveAddressDate);
				List<GtnFederalWhCertificateDto> empcertificateList = null;
				
				String originalW4Paydate = "";
				if(grossRow.getIsAdjustOrigFedStateW4()==1 || grossRow.getIsAdjustOrigGeocode()==1) {
					originalW4Paydate = gtnCalculationDao.getOriginalPayDate(gtnDataDto.getInvoiceGroupId());
					gtnDataDto.setOrigW4PayDate(originalW4Paydate);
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
					//logger.info("EOR Taxes - Employee #: " + grossRow.getSsn());
					gtnData = new GtnGrossData();
					
					//gtnData.setNonTaxableFicaAndMediGrossValue(grossRow.getNonTaxableFicaAndMediGrossValue());
					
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
					gtnData.setIsCfwtExempt(grossRow.getIsCfwtExempt());					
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
					if(!StringUtils.isEmpty(originalW4Paydate)) {
						gtnData.setOrigW4PayDate(originalW4Paydate);
					}
					int incrementPeriod = 0;
			    	boolean usePayPeriod = false;
			    	firstWorkPeriod = grossRow.getWorkPeriod();
					
			    	// Load deductions			    	  
			    	gtnData.setDeductionList(deductionList.get(gtnData.getEorEmployeeId()));					
			    	List<GtnDeductionDto> canadaTaxesList = deductionList.get(gtnData.getEorEmployeeId());			    	  
					List<CanadaTaxsDto> deductioList = new ArrayList<CanadaTaxsDto>();
					BigDecimal canadafitded = BigDecimal.ZERO;
					BigDecimal canadasitded = BigDecimal.ZERO;
					BigDecimal canadafitded1 = BigDecimal.ZERO;
					int prevsWorkPeriod = 0;
					CanadaTaxsDto gdt = null;
					Map<Integer, GtnDeductionDto> map = new HashMap<>();

					/*if (canadaTaxesList != null && !canadaTaxesList.isEmpty()) {
						for (GtnDeductionDto dt : canadaTaxesList) {
							gdt = new CanadaTaxsDto();

							if ("CANADA TAXES".equalsIgnoreCase(dt.getDeductionClass()) && prevsWorkPeriod == 0
									&& "CANADA".equals(dt.getStrdeductionType())) {
								map.put(dt.getWorkPeriod(), dt);
							}
							if ("CANADA TAXES".equalsIgnoreCase(dt.getDeductionClass())
									&& dt.getWorkPeriod() == prevsWorkPeriod) {
								if ("CANADA".equals(dt.getStrdeductionType())) {
									if (map.containsKey(dt.getWorkPeriod())) {
										GtnDeductionDto prevDto = map.get(dt.getWorkPeriod());
										canadafitded1 = prevDto.getCalculatedDeduction();
										map.remove(dt.getWorkPeriod());
									}
									gdt.setTimecardHeaderId(dt.getTimecardHeaderId());
									if (canadafitded1.compareTo(BigDecimal.ZERO) == 1) {
										canadafitded = canadafitded.add(canadafitded1);
										canadafitded1 = BigDecimal.ZERO;
									}
									canadafitded = canadafitded.add(dt.getCalculatedDeduction());
									gdt.setCalculatedDeduction(canadafitded);

								} else if (dt.getStrdeductionType().startsWith("CAN-")) {
									canadasitded = canadasitded.add(dt.getCalculatedDeduction());
									gdt.setCalculatedDeduction(canadasitded);
									gdt.setTimecardHeaderId(dt.getTimecardHeaderId());
								}
							} else {
								gdt.setTimecardHeaderId(dt.getTimecardHeaderId());
								gdt.setCalculatedDeduction(dt.getCalculatedDeduction());
								canadafitded = BigDecimal.ZERO;
								canadasitded = BigDecimal.ZERO;
							}
							gdt.setIsPreTax(dt.getIsPreTax());
							gdt.setStrdeductionType(dt.getStrdeductionType());
							gdt.setDeductionClass(dt.getDeductionClass());
							gdt.setIsLastCanadaDeduction(dt.getIsLastCanadaDeduction());
							prevsWorkPeriod = dt.getWorkPeriod();
							deductioList.add(gdt);
						}
						gtnData.setCanadaDeductionslist(deductioList);
					}
*/
			    	//gtnData.setDeductionList(deductioList);
					// Load MTD local tax rates - override from Symmetry tax
			    	gtnData.setMtdLocalTaxes(mtdLocalTaxLimitData);
			    	
					// Load Employee Address
					gtnCalculationService.loadEmployeeAddress(gtnData, gtnData.getEorEmployeeId(), payDate); // can be moved out of the loop
					
					int eorEmployeeId = gtnData.getEorEmployeeId();

					empcertificateList = certificatesList.stream()
														.filter(e -> e.getEorEmployeeId()==eorEmployeeId)
														.collect(Collectors.toList());
					empStateW4List = employeesStateW4List.stream()
														.filter(e -> e.getEorEmployeeId()==eorEmployeeId)
														.collect(Collectors.toList());
					if (!gtnCalculationService.loadEmployeeInfo(gtnData, empcertificateList, false, empStateW4List)) {
						return false;
					}
					
					if ("CORP".equalsIgnoreCase(gtnData.getEmployeeType())) {
						
						gtnData.setTimecardHeaderId(grossRow.getTimecardHeaderId());
						
						while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId()) {
							prevWorkPeriod = grossRow.getWorkPeriod();
							gtnData.setCalculatedTaxList(new ArrayList<GtnCalculatedTaxData>());
							
							while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId() && prevWorkPeriod == grossRow.getWorkPeriod()) {
								
								gtnData.setTimecardHeaderId(grossRow.getTimecardHeaderId());
								gtnData.setWcCode(grossRow.getWcCode());
								if(grossRow.getIsSupplementalPay() == 0) {
									gtnData.setNonTaxableFicaAndMediGrossValue(gtnData.getNonTaxableFicaAndMediGrossValue().add(grossRow.getNonTaxableFicaAndMediGrossValue()));
									gtnData.setNonTaxableSDIGrossValue(gtnData.getNonTaxableSDIGrossValue().add(grossRow.getNonTaxableSDIGrossValue()));
								} else {
									gtnData.setNonTaxableFicaAndMediGrossSupplementalValue(gtnData.getNonTaxableFicaAndMediGrossSupplementalValue().add(grossRow.getNonTaxableFicaAndMediGrossValue()));
									gtnData.setNonTaxableSDIGrossSupplementalValue(gtnData.getNonTaxableSDIGrossSupplementalValue().add(grossRow.getNonTaxableSDIGrossValue()));
								}
								if (grossRow.getRegisteredCorp() == 0) {
									gtnData.getStateUnregisteredCorps().add(grossRow.getWorkGeoCode().substring(0, 2));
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
							gtnCalculationService.saveEorTax(gtnData);
							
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
						//List<GtnYtdTaxGrossDto> employeesytdGrossList = gtnCalculationService.loadEorEmployeeYtdGross(gtnData, false);// Need to check
						empYtdGrossList = employeesYtdGrossList.stream()
																.filter(e -> e.getEorEmployeeId()==eorEmployeeId)
																.collect(Collectors.toList());
						gtnCalculationService.loadEorEmployeeYtdGross(gtnData, empYtdGrossList);
								
						
						// Load QTD for employee
						//gtnCalculationService.loadEorEmployeeQtdGross(gtnData);
						empQtdGrossList = employeesQtdGrossList.stream()
																.filter(e -> e.getEorEmployeeId()==eorEmployeeId)
																.collect(Collectors.toList());
						gtnCalculationService.loadEorEmployeeQtdGross(gtnData, empQtdGrossList);
						
						
						// load MTD for employee
						//gtnCalculationService.loadEorEmployeeMtdGross(gtnData); 
						empMtdGrossList = employeesmtdGrossList.stream()
															.filter(e -> e.getEorEmployeeId()==eorEmployeeId)
															.collect(Collectors.toList());		
						gtnCalculationService.loadEorEmployeeMtdGross(gtnData, empMtdGrossList);
						
						gtnData.setAdditionalFuta(BigDecimal.ZERO);
						gtnData.setFutaSubjectWages(BigDecimal.ZERO);
						gtnData.setAdditionalSutaWages(BigDecimal.ZERO);
						
						gtnData.setSutaRates(eorSutaRates);
						gtnData.setIsForceSuiOnRes(grossRow.getIsForceSuiOnRes());
						
						if (grossRow.getIsForceSuiOnRes() == 1 &&  StringUtils.isNotBlank(gtnData.getResStateCode()) && GtnConstants.STR_ZERO_ZERO.equalsIgnoreCase(gtnData.getResStateCode())
								&& GtnConstants.STR_NINTY_NINE.equalsIgnoreCase(gtnData.getResStateCode())) {
							gtnData.setSutaStateCode(gtnData.getResStateCode());
						}
						
						while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId()) {
							
							prevWorkPeriod = grossRow.getWorkPeriod();
							prevWorkLocation = grossRow.getLocationId();
							
							resetData(gtnData);							
							while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId() && prevWorkPeriod == grossRow.getWorkPeriod()) {
								List<TaxOverrideAmountDto> taxOverrideAmountDetails1 = new ArrayList<TaxOverrideAmountDto>();
								for(TaxOverrideAmountDto taxOvrr : taxOverrideAmountDetails) {
									if(taxOvrr.getEorEmployeeId().equals(grossRow.getEorEmployeeId()) && taxOvrr.getWorkPeriod().equals(grossRow.getWorkPeriod())) {
										taxOverrideAmountDetails1.add(taxOvrr);
									}
								}
								gtnData.setTaxOverrideAmountList(taxOverrideAmountDetails1);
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
								gtnCalculationService.loadEorEmployeeCurrentPeriodList(gtnData); 		//sp
							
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
									gtnCalculationService.saveInvoiceMessage(gtnData.getInvoiceGroupId(), "GTN-EORTAX", ApplicationConstants.ERROR,  gtnData.getUpdateUser(), "Employee - " + gtnData.getSsn() + " - " + gtnData.getLastName() + ApplicationConstants.STR_COMMA_SPACE + gtnData.getFirstName() + " - Invalid Work Location for Employee ");
									return false;
								}
								
								if (listIteror.hasNext()) {
									grossRow = listIteror.next();
								} else {
									grossRow = null;
								}
								
							} 
							
							// Clear employee level fields
							//STE.clearPayrollCalculations();
							
							// update state and federal wages
							updateFederalandStateWages(gtnData);
							// START STE Process
							
							gtnData.setCalculatedTaxList(symmetryTaxCalculationService.calculateTaxes(ste, gtnData));
							
							if (gtnData.getIsFLIwages() == 1) {
								gtnData.setCalculatedTaxList(symmetryTaxCalculationService.calculateFLITaxes(ste, gtnData));
							}

							// Calculate Non Symmetry Taxes
							calculateNonSymmetryTaxes(gtnData);
							
							// locate symmetry calculated FWT and give credit for calculated non Symmetry tax
							
							// Calculate Canada TAXES    
							
							BigDecimal canadaFitWages = BigDecimal.ZERO;
							BigDecimal canadaStateWages = BigDecimal.ZERO;
							
							int fitPosition = -1;
							int sitPosition = -1 ;
							
							//List<GtnCalculatedTaxData> calculatedTaxes = gtnData.getCalculatedTaxList();
							if(gtnData.getCalculatedTaxList() != null) {
								for (int i = 0; i < gtnData.getCalculatedTaxList().size(); i ++) {

									GtnCalculatedTaxData calculatedTaxData = gtnData.getCalculatedTaxList().get(i);
									// FEDERAL TAXES
									if (calculatedTaxData.getTaxId().equals("00-000-0000-FIT-000") && !calculatedTaxData.getTaxPayType().equals("SUPPLEMENTAL")) {
										fitPosition = i;
                                        boolean includeGtlIncomeInFIT = certificatesList.get(0).getIncludeGTLIncomeInFIT() == 1;
									    //ste.setOption(OptionType.INCLUDE_GTL_INCOME_IN_FIT, includeGtlIncomeInFIT);
									}
									// STATE TAXES
									if (calculatedTaxData.getTaxId() != null
											&& gtnData.getResLocationCode() != null && calculatedTaxData.getTaxId().subSequence(0, 2).equals(gtnData.getResStateCode())
											&&	calculatedTaxData.getTaxId().contains("-SIT-") && !calculatedTaxData.getTaxPayType().equals("SUPPLEMENTAL")) {
										sitPosition = i;
									}
								}
							}
							
							/*if (gtnData.getCanadaDeductionslist() != null && !gtnData.getCanadaDeductionslist().isEmpty() && gtnData.getCanadaFedWages().compareTo(BigDecimal.ZERO) > 0) {
								
								for (CanadaTaxsDto deductionDto : gtnData.getCanadaDeductionslist()) {
									if (deductionDto.getIsPreTax() == 0) {
										if ("CANADA TAXES".equalsIgnoreCase(deductionDto.getDeductionClass()) && deductionDto.getTimecardHeaderId().equals(gtnData.getTimecardHeaderId())) {
											if ("CANADA".equals(deductionDto.getStrdeductionType())) {
												canadaFitWages = canadaFitWages.add(deductionDto.getCalculatedDeduction());
											} else if (deductionDto.getStrdeductionType().startsWith("CAN-") && deductionDto.getIsLastCanadaDeduction() == 1) {
												canadaStateWages = canadaStateWages.add(deductionDto.getCalculatedDeduction());
											}
										}
									}
								}
												
								if (fitPosition != -1 && fitPosition < gtnData.getCalculatedTaxList().size()) {
									if (canadaFitWages.compareTo(gtnData.getCalculatedTaxList().get(fitPosition).getTaxAmount()) >= 0 ) {
										gtnData.getCalculatedTaxList().get(fitPosition).setTaxAmount(BigDecimal.ZERO);
									} else {
										gtnData.getCalculatedTaxList().get(fitPosition).setTaxAmount(gtnData.getCalculatedTaxList().get(fitPosition).getTaxAmount().subtract(canadaFitWages));
									}
								}
								
								if (sitPosition != -1 && sitPosition < gtnData.getCalculatedTaxList().size()) {
									if (canadaStateWages.compareTo(gtnData.getCalculatedTaxList().get(sitPosition).getTaxAmount()) >= 0 ) {
										gtnData.getCalculatedTaxList().get(sitPosition).setTaxAmount(BigDecimal.ZERO);
									} else {
										gtnData.getCalculatedTaxList().get(sitPosition).setTaxAmount(gtnData.getCalculatedTaxList().get(sitPosition).getTaxAmount().subtract(canadaStateWages));
									}
								}
							}*/
							
							// Tax Override Amount Changes
							gtnCalculationService.taxOverrideChanges(gtnData, invoiceGroupId);
							
							// Insert into PS_EOR_TAX
							gtnCalculationService.saveEorTax(gtnData);
							
							// Change in Period or Employee or EOD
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
			commonDao.saveAPILog(methodName, step, "EOR-processEmployees Completed :"+invoiceGroupId, updateUser + "");
			logger.info("processEmployees - Completed");
		} catch (Exception e) {
			saveInvoiceMessage(invoiceGroupId, updateUser, "GTN-EorTax","Symmetry Tax Calculation Error for Employee : "+lastName+", "+firstName+", "+last4ssn);
			commonDao.saveAPILog(methodName, step, "Exception occurred in EOR-processEmployees for Emp : "+eorEmpId+" and invoiceGroup :"+invoiceGroupId+"-"+ ExceptionUtils.getStackTrace(e), updateUser + "");
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return false;
		} finally {
			if (ste != null) {
				steObjectPool.checkIn(ste);
			}
		}
		
		return true;
	}
	
	
	private int getJeddInfo(String workGeoCode) {
		int jeddId = 0;
		List<GtnOhioJeddDto> jeddInfoList = gtnCalculationService.getJeddInfo();
		if (jeddInfoList != null && !jeddInfoList.isEmpty()) {
			for (GtnOhioJeddDto ohioJeddDto : jeddInfoList) {
				if (workGeoCode.equals(ohioJeddDto.getGeoCodeOhioJedd())) {
					return getInt(ohioJeddDto.getOhioJeddId());
				}
			}
		}
		return jeddId;
	}
	
	/*private boolean isWithholdOnOutOfStateWages(String stateCode) {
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
	}*/
	
	private int getInt(String s) {
		int tempInt = 0;
		try {
			tempInt = Integer.parseInt(s);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
		return tempInt;
	}

	public void setSymmetryTaxCalculationService(SymmetryTaxCalculationService symmetryTaxCalculationService) {
		this.symmetryTaxCalculationService = symmetryTaxCalculationService;
	}
	
	public boolean symmetryMockTest() throws Exception {
		// Do not call this method 
		// this is for symmetry testing purpose
		STEPayrollCalculator ste1 = null;

		ste1 = steObjectPool.checkOut();
		String arch = System.getProperty("os.name", "");
		if (arch.toLowerCase().contains("win")) {
			ste1.setOption(OptionType.LOGGING_LEVEL, "DEBUG");
			ste1.setOption(OptionType.LOGFILE_DIRECTORY, "C:\\SymmetryLogs");
		} else {
			ste1.setOption(OptionType.LOGGING_LEVEL, "DEBUG");
			ste1.setOption(OptionType.LOGFILE_DIRECTORY, environment.getProperty("SYMMETRY_LOGS"));
		}
		
		ste1.setPayrollRunParameters(new Date(), 52, 6);
		ste1.setWages("00-000-0000", WageType.REGULAR, getHours(new BigDecimal(25)), getMoney(new BigDecimal(1498.35)), Money.zero(), Money.zero(), getMoney(new BigDecimal(7208)));
		ste1.setNexus("00-000-0000", true);
		ste1.setCalculationMethod("00-000-0000", CalcMethod.ANNUALIZED, CalcMethod.NONE);
		ste1.setFederalParameters(false, FederalFilingStatus.SINGLE, 0, false, getMoney(new BigDecimal(0)),
				getMoney(new BigDecimal(1204.52)), getMoney(new BigDecimal(0)));
		ste1.setFICAParameters(false, false, getMoney(new BigDecimal(446.89)), getMoney(new BigDecimal(446.89)), false);
		ste1.setMedicareParameters(false, getMoney(new BigDecimal(104.52)), getMoney(new BigDecimal(0)));
		ste1.setUnemployment("00-000-0000", new Rate(0.6), false);
		ste1.setStateMiscellaneousParameters("00-000-0000", "2020_W4", "TRUE");
		ste1.setStateMiscellaneousParameters("00-000-0000", "OTHER_INCOME", "0.00");
		ste1.setTaxList("32-003-845094", false, "", "");
		ste1.setTaxList("06-037-1662328", true, "", "");
		ste1.setNexus("06-037-1662328", true);
		ste1.setWages("32-003-845094", WageType.REGULAR, getHours(new BigDecimal(25)), getMoney(new BigDecimal(1498.35)), Money.zero(), Money.zero(), getMoney(new BigDecimal(7208)));
		ste1.setStateParameters("32-000-0000", false, false, StateRounding.DEFAULTROUNDING, Money.zero(), Money.zero(), Money.zero(), false);
		ste1.setCalculationMethod("32-000-0000", CalcMethod.ANNUALIZED, CalcMethod.NONE);
		ste1.setStateParameters("06-000-0000", true, false, StateRounding.DEFAULTROUNDING, Money.zero(), Money.zero(), Money.zero(), false);
		ste1.setCalculationMethod("06-000-0000", CalcMethod.ANNUALIZED, CalcMethod.NONE);
		ste1.setStateMiscellaneousParameters("06-000-0000", "ADDITIONALWITHHOLDING", "0.00");
		ste1.setStateMiscellaneousParameters("06-000-0000", "FILINGSTATUS", "S");
		ste1.getTaxList();
		ste1.setUnemploymentSurcharge("32-000-0000", SurchargeTaxType.MAINE_CSSF, new Rate(0.0), false);
		//ste1.setCountyParameters("24-037-594822", false, false);
		
		//ste1.setCustomBenefitType(BenefitType._Custom, "%FIT%");
		//ste1.setBenefits("00-000-0000", "NQDC", BenefitType._125, WageType.REGULAR, getMoney(new BigDecimal(500)), Money.zero(), Money.zero(), Money.zero(), false, Money.zero(), Money.zero(), Money.zero(), Money.zero());
		ste1.calculateTaxes();
		ste1.getTaxCalcList();
		
//		ste1.setCityParameters("06-000-0000", false, true, 0, new Money(0.0));
//
//		ste1.setPayrollRunParameters(new Date(), 12, 10);
//		ste1.calculateEmployerTaxes();
//		
//		
//		ste1.setCalculationMethod("06" + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.NONE);
//		ste1.setCustomWageType(new WageType ("ExcludeSDI",101), "%-000-0000-SDI-000");
//		ste1.setJurisdictionData("41-000-1120527-CSPT-000", "06" + DEFAULT_TAX_CODE, false, false, Money.zero(), Money.zero(),	Money.zero(), Money.zero(), null, JurisdictionRounding.DEFAULT, false,
//				false, new Rate(0), Money.zero(), null, Money.zero());
//		ste1.setSUI("06" + DEFAULT_TAX_CODE, getMoney(BigDecimal.TEN), null, null, false);
//		
//		ste1.setJurisdictionMiscellaneousParms(EMPTY_STRING, EMPTY_STRING, false);
//		
//
//		 ste1.getEmployerFICACalc(); 
//		 ste1.getMedicareCalc();
//		  
//		 ste1.setWashingtonPFML(98, new Rate(0), Money.zero(), Money.zero(), Money.zero(), false, false);
//		 ste1.getWashingtonPFML(); 
//		 ste1.clearPayrollCalculations(); 
//		 ste1.setSUI("06" + DEFAULT_TAX_CODE, getMoney(BigDecimal.TEN), null, null, false);
//		 ste1.setSDIEmployerExt("06" + DEFAULT_TAX_CODE, SDITaxType.NEW_JERSEY_SDI, new Rate(0.005), Money.zero(), getMoney(BigDecimal.TEN), true);
//		 ste1.setCalculationMethod("06" + DEFAULT_TAX_CODE, CalcMethod.ANNUALIZED, CalcMethod.NONE);
//		 ste1.setUnemployment("06" + DEFAULT_TAX_CODE, new Rate(0.005), true);
//		 ste1.setFLI("06" + DEFAULT_TAX_CODE, getMoney(BigDecimal.TEN), null, null, true);
//		 ste1.setWorkersComp("06" + DEFAULT_TAX_CODE, Money.zero(), Money.zero(), Money.zero(), Money.zero(), false);
//		 ste1.setFLI("06" + DEFAULT_TAX_CODE, getMoney(BigDecimal.TEN), null, null, true);
//		 ste1.setTransitTax(GtnServiceHelper.getTransitCodeLocationCode(gtnData, stateCode, transitCode), TransitTaxType.matchEnumVal(Integer.parseInt(transitCode)), false);
//		 ste1.setKYCountyParameters(fullLocation, CountyTax.KY_MENTAL_HEALTH, false, new Money(ytdTaxAmount));
		 
		 
		return false;
	}

	private Money getMoney(BigDecimal ten) {
		// TODO Auto-generated method stub
		Money money = new Money(ten);
		return money;
	}

	private Hours getHours(BigDecimal ten) {
		// TODO Auto-generated method stub
		Hours hours = new Hours(ten);
		return hours;
	}

	/*
	 * @Override public boolean symmetryMockTest(Integer eorId, Long invoiceGroupId,
	 * String payDate, Map<Integer, List<GtnDeductionDto>> deductionList,
	 * Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData, Integer updateUser,
	 * int isCalcOnHF) throws ParseException, Exception { // TODO Auto-generated
	 * method stub return false; }
	 */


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
		logger.debug(invoiceMessage.getMessage());
	}
}
