package com.capspay.service.gtn.impl;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dto.gtn.GtnGarnishmentDto;
import com.capspay.dto.gtn.GtnPsDeductionDto;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.gtn.GtnGarnishmentService;
import com.capspay.service.gtn.GtnService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.DateUtil;

@Service
@Transactional
public class GtnGarnishmentServiceImpl implements GtnGarnishmentService {

	private static final Logger logger = LoggerFactory.getLogger(GtnGarnishmentServiceImpl.class);

	@Autowired
	GtnCalculationService gtnCalculationService;
	
	
	@Autowired
	GtnService gtnService;
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW) 
	public boolean processEmployeeGarnishments(Long invoiceGroupId, String payDate, Integer updateUser) throws Exception {
		logger.info("processEmployeeGarnishments - Started");
		try {
			
			List<GtnGarnishmentDto> garnishmentList = gtnCalculationService.getGarnishmentList(invoiceGroupId, payDate);
			
			List <GtnPsDeductionDto> employeeGarnishments = new ArrayList<GtnPsDeductionDto>();
			
			if (garnishmentList != null && !garnishmentList.isEmpty()) {
				for (GtnGarnishmentDto garnishmentDto : garnishmentList) {
					if ("STATE".equalsIgnoreCase(garnishmentDto.getGarnishmentType()) || "OTHERS".equalsIgnoreCase(garnishmentDto.getGarnishmentType())) {
						// It is calculated based on check date
						BigDecimal garnishmentAmount = garnishmentDto.getDisposibleIncome()
								.multiply(garnishmentDto.getMaxPeriodPct()).divide(new BigDecimal(100), RoundingMode.HALF_UP)
								.setScale(2, RoundingMode.HALF_UP);
						
						
						BigDecimal amountDue = garnishmentDto.getAmountDue();
						
						// Check whether YTD crossed
						
						if (amountDue.compareTo(garnishmentDto.getYtdGarnishmentAmount()) <= 0 || garnishmentDto.getDisposibleIncome().compareTo(garnishmentDto.getFedMinWage()) < 0) {
							// Already met the limit, no need to process this garnishment
							// If disposible income is less than the federal minimum wage
							continue;
						}
						
						amountDue = amountDue.subtract(garnishmentDto.getYtdGarnishmentAmount());						
						// Check for DUE amount
						if (garnishmentAmount.compareTo(garnishmentDto.getAmountDue()) > 0) {
							garnishmentAmount = garnishmentDto.getAmountDue();
						}
						
						GtnPsDeductionDto employeeGarnishment = new GtnPsDeductionDto();
						employeeGarnishment.setPaySheetId(garnishmentDto.getPaySheetId());
						employeeGarnishment.setAmountCalculatedOn(garnishmentDto.getNetAmount());
						employeeGarnishment.setCalcBy("FLAT");
						employeeGarnishment.setDeductionAmount(garnishmentAmount);
						employeeGarnishment.setEorEmployeeMtfId(null);
						employeeGarnishment.setEorEmployeeGarnishmentId(garnishmentDto.getEorEmployeeGarnishmentId());
						employeeGarnishment.setIsNotTaken(0);
						employeeGarnishment.setDeductionDate(DateUtil.getCurrentDate());
						employeeGarnishment.setUpdatedBy(updateUser);
						employeeGarnishment.setCreatedOn(DateUtil.getFullDate());
						employeeGarnishment.setUpdatedOn(DateUtil.getFullDate());
						
						employeeGarnishments.add(employeeGarnishment);
					} else if ("IRS_LEVY".equalsIgnoreCase(garnishmentDto.getGarnishmentType())) {
						// It is calculated based on check date
						
						// get garnishment amount based on his net amount and period net amount
						BigDecimal garnishmentAmount = garnishmentDto.getNetAmount().add(garnishmentDto.getPeriodNetAmount()).subtract(garnishmentDto.getAmountDue());
						
						// Still has not met the exempt amount. dont deduction IRS LEVY
						if (garnishmentAmount.compareTo(BigDecimal.ZERO) < 0) {
							continue;
						}
						
						GtnPsDeductionDto employeeGarnishment = new GtnPsDeductionDto();
						employeeGarnishment.setPaySheetId(garnishmentDto.getPaySheetId());
						employeeGarnishment.setAmountCalculatedOn(garnishmentDto.getNetAmount());
						employeeGarnishment.setCalcBy("FLAT");
						employeeGarnishment.setDeductionAmount(garnishmentAmount);
						employeeGarnishment.setEorEmployeeMtfId(null);
						employeeGarnishment.setEorEmployeeGarnishmentId(garnishmentDto.getEorEmployeeGarnishmentId());
						employeeGarnishment.setIsNotTaken(0);
						employeeGarnishment.setDeductionDate(DateUtil.getCurrentDate());
						employeeGarnishment.setUpdatedBy(updateUser);
						employeeGarnishment.setCreatedOn(DateUtil.getFullDate());
						employeeGarnishment.setUpdatedOn(DateUtil.getFullDate());
						
						employeeGarnishments.add(employeeGarnishment);
						
					} else if ("SUPPORT".equalsIgnoreCase(garnishmentDto.getGarnishmentType())) {
						// It will be calculated based on work period 
					}
				}
			}
			
			
			if (!employeeGarnishments.isEmpty()) {
				// insert garnishments and update ps_paysheet and ps_payment
				gtnService.processGarnishments(invoiceGroupId, employeeGarnishments);
			}
			logger.info("processEmployeeGarnishments - completed");
			return true;
			
		} catch (Exception e) {
			logger.error(e.getLocalizedMessage());
			e.printStackTrace();
			gtnCalculationService.saveInvoiceMessage(invoiceGroupId, "GTN-TAX", ApplicationConstants.ERROR,  updateUser, "Error while processing garnishment for invoice group id " + invoiceGroupId);
		}
		
		logger.info("processEmployeeGarnishments - errored");
		return false;
	}
}
