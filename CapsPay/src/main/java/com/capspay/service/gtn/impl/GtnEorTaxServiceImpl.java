package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.util.Date;
import java.util.Iterator;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;

import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dto.gtn.GtnFcrData;
import com.capspay.dto.gtn.GtnGrossData;
import com.capspay.dto.gtn.GtnGrossDataDetails;
import com.capspay.dto.gtn.GtnNonSymmetryTaxDataDto;
import com.capspay.dto.gtn.TaxableGrossDto;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnEorTaxService;
import com.capspay.service.timecard.impl.HtgDeductionServiceImpl;
import com.capspay.utils.DateUtil;

public class GtnEorTaxServiceImpl implements GtnEorTaxService {

	private static final Logger logger = LoggerFactory.getLogger(HtgDeductionServiceImpl.class);
	
	@Autowired
	GtnCalculationService gtnCalculationService;
	
	@Autowired
	GtnCalculationDao gtnCalculationDao;
	
	@Override
	public void processEmployees(Long invoiceGroupId, String payDate) throws Exception {
		
		String type = "EOR";
		
		// Load FCR
		List<GtnFcrData> fcrList = gtnCalculationDao.getEorFcrList(payDate);
		// TODO: 
		
		// Load Non Symmetry tax
		List<GtnNonSymmetryTaxDataDto> eorNonSymmetryTaxList = gtnCalculationDao.getNonSymmetryTaxList(invoiceGroupId, payDate, type);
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
				
				// Load Employee Address
				gtnCalculationService.getEmployeeAddress(gtnData, gtnData.getEorEmployeeId(), payDate);
				
				if ("CORP".equalsIgnoreCase(gtnData.getEmployeeType())) {
					
					
				} else {
					// Load Employee Info
					// Load SUI, Federal, State, and Local (if any) Withholding info
					
					String savedWorkState = "";
					
					gtnData.setTimecardHeaderId(grossRow.getTimecardHeaderId());
					gtnData.setStartOfWeek(grossRow.getStartOfWeek());
					gtnData.setWorkStartDate(grossRow.getWorkStartDate());
					gtnData.setWorkEndDate(grossRow.getWorkEndDate());
					
					Date convertedPayDate = DateUtil.parseDate(grossRow.getWorkEndDate());
					
					// Load YTD for employee
					// TODO: 
					// Load QTD for employee
					// TODO: 
					// load MTD for employee
					// TODO: 
					
					gtnData.setAdditionalFuta(BigDecimal.ZERO);
					gtnData.setFutaSubjectWages(BigDecimal.ZERO);
					gtnData.setAdditionalSutaWages(BigDecimal.ZERO);
					
					boolean isAlreadyTaken = false;
				
					while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId()) {
						int prevPayPeriod = grossRow.getPayPeriod();
						int prevWorkPeriod = grossRow.getWorkPeriod();
						
						convertedPayDate = 	DateUtil.parseDate(grossRow.getWorkEndDate());
						
						while (grossRow != null && previousEorEmployeeId == grossRow.getEorEmployeeId() 
								&& prevPayPeriod == grossRow.getPayPeriod() && prevWorkPeriod == grossRow.getWorkPeriod()) {
							
							gtnData.setPayPeriod(grossRow.getPayPeriod());
							gtnData.setPayMonth(grossRow.getPayMonth());
							gtnData.setPayQuarter(grossRow.getPayQuarter());
							
							gtnData.setWorkPeriod(gtnData.getWorkPeriod());
							gtnData.setWorkMonth(grossRow.getWorkMonth());
							gtnData.setWorkQuarter(grossRow.getWorkQuarter());
							
							if (!savedWorkState.equals(grossRow.getWorkState()) && !gtnData.getResState().equals(grossRow.getWorkState())) {
								//Load State W-4 Info, if required
								// TODO: 
	            				savedWorkState = grossRow.getWorkState();
							}
							
							gtnData.setTimecardHeaderId(grossRow.getTimecardHeaderId());
							gtnData.setWcCode(grossRow.getWcCode());
							
							// Load current period for employee
							// TODO
						
							if (!grossRow.getWorkCountry().equalsIgnoreCase("USA") && !grossRow.getWorkCountry().equalsIgnoreCase("US")) {
								//For work outside the US, substitute US Resident address
								grossRow.setWorkGeoCode(gtnData.getResLocationCode());
								grossRow.setWorkState(gtnData.getResState());
								grossRow.setWorkMunicipalitycode(gtnData.getResMunicipalityCode());
								grossRow.setWorkSchoolDistrictcode(gtnData.getResSchoolDistrictCode());
								grossRow.setWorkTransitDistrictcode(gtnData.getResTransitDistrictCode());
							}
							
							if (!grossRow.getWorkGeoCode().equals("99-999-999999")
									&& !grossRow.getWorkState().equals("XX")
									&& !gtnData.getResLocationCode().equals("99-999-999999")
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
						
						// START STE Process
					}
				}
			}
		}
		
	}
	
	private void addWages(GtnGrossData gtnData, TaxableGrossDto grossRow, int jeddId) {
		
		if (gtnData.getGrossDetails() != null && !gtnData.getGrossDetails().isEmpty()) {
			// Check for Same geocode
			for (GtnGrossDataDetails grossDetail : gtnData.getGrossDetails()) {
				
				if (grossDetail.getLocationCode().equals(grossRow.getWorkGeoCode())) {
					if (grossDetail.getCountry().equals(grossRow.getWorkCountry())) {
						grossDetail.setJeddId(jeddId);
						grossDetail.setMunicipalityCode(grossRow.getWorkMunicipalitycode());
						grossDetail.setSchoolDistrictCode(grossRow.getWorkSchoolDistrictcode());
						grossDetail.setTransitCode(grossRow.getWorkTransitDistrictcode());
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
			
			// New GeoCode
			GtnGrossDataDetails grossDetail = new GtnGrossDataDetails();
			
			if ("CA".equalsIgnoreCase(grossRow.getWorkCountry()) || "CAN".equalsIgnoreCase(grossRow.getWorkCountry())) {
				gtnData.setCanadaFedWages(gtnData.getCanadaFedWages().add(grossRow.getSumTaxableAmount()));
			}
			
			grossDetail.setJeddId(jeddId);
			grossDetail.setMunicipalityCode(grossRow.getWorkMunicipalitycode());
			grossDetail.setSchoolDistrictCode(grossRow.getWorkSchoolDistrictcode());
			grossDetail.setTransitCode(grossRow.getWorkTransitDistrictcode());
			
			grossDetail.setCountry(grossRow.getWorkCountry());
			grossDetail.setLocationId(grossRow.getLocationId());
			grossDetail.setLocationCode(grossRow.getWorkGeoCode());
			grossDetail.setWorkCity(grossRow.getWorkCity());
			grossDetail.setWorkState(grossRow.getWorkState());
			
			grossDetail.setWages(grossRow.getSumTaxableAmount());
			grossDetail.setHours(grossRow.getSumActualWorkHours());
			grossDetail.setIsSupplementalPay(grossRow.getIsSupplementalPay());
			
			 gtnData.getGrossDetails().add(grossDetail);
			
		}
	}
	
}
