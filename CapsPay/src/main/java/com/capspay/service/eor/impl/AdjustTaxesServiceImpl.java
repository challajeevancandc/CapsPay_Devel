package com.capspay.service.eor.impl;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.AdjustTaxesDao;
import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.EorNetRecoupDto;
import com.capspay.dto.eor.EorTaxDto;
import com.capspay.dto.eor.PaySheetDto;
import com.capspay.model.eor.EorTax;
import com.capspay.service.eor.AdjustTaxesService;

@Service(value = "adjustTaxesService")
@Transactional
public class AdjustTaxesServiceImpl implements AdjustTaxesService {

    private static final Logger logger = LoggerFactory.getLogger(AdjustBillingServiceImpl.class);

    @Autowired
    AdjustTaxesDao adjustTaxesDao;

    @Override
    public List<AdjustBillingEmployeeComboDto> getAdjustEorEmployeeList(Long invoiceGroupId) throws Exception {
	logger.info("AdjustBillingServiceImpl -> getAdjustEorEmployeeList");
	List<AdjustBillingEmployeeComboDto> eorTaxEmployeeList = new ArrayList<AdjustBillingEmployeeComboDto>();
	try {
	    eorTaxEmployeeList = this.adjustTaxesDao.getAdjustEorEmployeeList(invoiceGroupId);
	    return eorTaxEmployeeList;
	} catch (Exception e) {
	    e.printStackTrace();
	    throw e;
	}
    }

    @Override
    public List<EorTaxDto> getAdjustEorTaxList(Long invoiceGroupId, Long eorEmployeeId) throws Exception {
	logger.info("AdjustBillingServiceImpl -> getAdjustBillingList");
	List<EorTaxDto> eorTaxResultList = new ArrayList<EorTaxDto>();
	try {
	    eorTaxResultList = this.adjustTaxesDao.getAdjustEorTaxList(invoiceGroupId, eorEmployeeId);
	    return eorTaxResultList;
	} catch (Exception e) {
	    e.printStackTrace();
	    throw e;
	}
    }

    @Override
    public List<EorTaxDto> updateEorTaxes(List<EorTaxDto> eorTaxList) throws Exception {
	logger.info("AdjustBillingServiceImpl -> updateEorTaxes");
    Integer updateUser = 6736;
	BigDecimal deltaAmount = BigDecimal.ZERO;
	BigDecimal netAmount = BigDecimal.ZERO;
	BigDecimal deltaRecoup = BigDecimal.ZERO;
	BigDecimal recoupAmount = BigDecimal.ZERO;
	BigDecimal startingRecoupAmount = BigDecimal.ZERO;
	Map<Long,List<EorTaxDto>> paySheetList = new HashMap<Long,List<EorTaxDto>>();
	List<EorTaxDto> eorTaxResultList = new ArrayList<EorTaxDto>();
	EorTax eorTax = new EorTax();
	for(EorTaxDto taxRow : eorTaxList){
		if(paySheetList.containsKey(taxRow.getPaySheetId())){
			paySheetList.get(taxRow.getPaySheetId()).add(taxRow);
		}
		else{
			List<EorTaxDto> taxRows = new ArrayList<EorTaxDto>();
			taxRows.add(taxRow);
			paySheetList.put(taxRow.getPaySheetId(),taxRows);
		}
	}
	for(Long paySheetId : paySheetList.keySet()){
	try {
		  
		PaySheetDto	paySheet = this.adjustTaxesDao.getPaysheetDetailsById(paySheetId);
		if(paySheet == null)
			throw new Exception("Unable to locate PsPaySheet "+paySheetId);
		//Fetch the paysheet net and recoup amount
		Long invoiceGroupId = paySheet.getInvoiceGroupId();
		Map<String,Long> params = new HashMap<String,Long>();
		params.put("invoiceGroupId",invoiceGroupId);
		params.put("paySheetId",paySheetId);

		EorNetRecoupDto paySheetNetRecoup = this.adjustTaxesDao.getEorNetRecoupDetails(invoiceGroupId, paySheetId);
		if ((paySheetNetRecoup == null) || (paySheetNetRecoup.getNetAmount().compareTo(paySheet.getNetAmount()) != 0))
			throw new Exception("Unable to locate net for PsPaySheet "+paySheetId);
		
		netAmount = paySheet.getNetAmount().add(BigDecimal.ZERO); //make a copy
		recoupAmount = paySheetNetRecoup.getRecoupAmount().add(BigDecimal.ZERO);
		startingRecoupAmount = paySheetNetRecoup.getRecoupAmount().add(BigDecimal.ZERO);
		
		//Determine the delta amount and update the ps_eor_tax rows
		for(EorTaxDto taxRow : paySheetList.get(paySheetId)){
			deltaAmount = deltaAmount.add(taxRow.getChangedAmount().subtract(taxRow.getAmount()));
			taxRow.setAmount(taxRow.getChangedAmount());
			//taxRow.setUpdateUser(updateUser);
			BeanUtils.copyProperties(taxRow, eorTax);
			int updated = adjustTaxesDao.updateEorTaxes(eorTax);
			//int updated = sqlClient.update("PsEorTaxSqlMap.updatePsEorTax", taxRow);
			if(updated != 1){
				throw new Exception("Unable to update PsEorTax row "+taxRow.getEorTaxId()+" for PsPaySheet "+paySheetId);
			}
		}
		if (deltaAmount.compareTo(BigDecimal.ZERO) > 0) { 
			// tax diff is pos, so decrease net && maybe add to recoup

			if (netAmount.subtract(deltaAmount).compareTo(BigDecimal.ZERO) >= 0) {
				netAmount = netAmount.subtract(deltaAmount); //deltaAmt is ok to reduce net
			} else {
				deltaRecoup = deltaAmount.subtract(netAmount); //amt to add to recoup 
				recoupAmount = recoupAmount.add(deltaRecoup); //increase recoup
				deltaAmount = deltaAmount.add(BigDecimal.ZERO); //set deltaAmt to prev net 
				netAmount = BigDecimal.ZERO;
			}
			
		} else {
			// tax diff is neg, so decrease recoup && maybe add to net

			if (recoupAmount.add(deltaAmount).compareTo(BigDecimal.ZERO) >= 0) {
				deltaRecoup = deltaAmount.add(BigDecimal.ZERO); 
				recoupAmount = recoupAmount.add(deltaRecoup); //delta is negative
				deltaAmount = BigDecimal.ZERO;
				//leave net alone - just adjusting recoup
			} else {
				deltaAmount = deltaAmount.add(recoupAmount);
				netAmount = netAmount.subtract(deltaAmount);
				deltaRecoup = (BigDecimal.ZERO).subtract(recoupAmount); //reduce recoup to zero 
				recoupAmount = BigDecimal.ZERO;
			}
			
		}
		
		if (deltaAmount.compareTo(BigDecimal.ZERO) != 0) { 
			//Update the paysheet net amount
			paySheet.setNetAmount(paySheet.getNetAmount().subtract(deltaAmount));
			//paySheet.setUpdateUser(updateUser);
			int updated = adjustTaxesDao.updatePaySheetNet(paySheet);
			if(updated != 1){
				throw new Exception("Unable to update PsPaySheet "+paySheetId);
			}
		}
		
		if (deltaRecoup.compareTo(BigDecimal.ZERO) != 0) { 
			if (startingRecoupAmount.compareTo(BigDecimal.ZERO) != 0) {
				//if there already was a recoup, update the eor-employee deduction and the offsetting timecard-deduction
				paySheetNetRecoup.setAmount(recoupAmount);
				//paySheetNetRecoup.setUpdateUser(updateUser);
				int updated = adjustTaxesDao.updateEorEmployeeDeduction(paySheetNetRecoup);
				if(updated != 1){
					throw new Exception("Unable to update Eor-Employee recoup deduction: "+paySheetNetRecoup.getTimecardDeductionId());
				}
				int updatedO = adjustTaxesDao.updateRecoupOffsettingDeduction(paySheetNetRecoup);
				if(updatedO != 1){
					throw new Exception("Unable to update timecard deduction for recoup offset: "+paySheetNetRecoup.getTimecardDeductionId());
				}
			} else {
				if (paySheetNetRecoup.getIsAdjustmentBatch() == 1) {
					if (paySheetNetRecoup.getTimecardHeaderId() == 0) {
						throw new Exception("Unable to insert recoup rows - no positive timecard_header for offset on paysheet "+paySheetId);
					}
					
					Boolean result = adjustTaxesDao.insertRecoupAndOffsettingDeductions(invoiceGroupId, updateUser, paySheet.getEorEmployeeId(), paySheet.getSsn(), paySheet.getPayee(), paySheetNetRecoup.getTimecardHeaderId(), paySheetId, recoupAmount.abs().toString());
					if(!result){
						throw new Exception("Unable to insert recoup rows for paysheet "+paySheetId);
					}

					//cannot create a recoup on a non-adjustment batch
					//if there was no recoup, insert the eor-employee deduction and the offsetting timecard-deduction
					
					
					/*PaymentIOServiceImpl payIO = new PaymentIOServiceImpl();
        			boolean result = payIO.insertRecoupAndOffsettingDeductions(idInvoiceGroup, 
        					                                               updateUser, 
        					                                               paySheet.getIdeorEmployee(), 
        					                                               paySheet.getSSN(), 
        					                                               paySheet.getPayee(), 
        					                                               paySheetNetRecoup.getIdtimecardHeader(), 
        					                                               idPaySheet, 
        					                                               recoupAmt.abs().toString(),
        					                                               0, //deleted flag
        					                                               sqlClient);
					if(!result){
						throw new Exception("Unable to insert recoup rows for paysheet "+paySheetId);
					}
				}*/
			}
		}
		
		//Get a list of payments to apply the deltaAmt to.
/*		@SuppressWarnings("unchecked")
		List<PsPaymentRow> paymentRows = sqlClient.queryForList("PsPaymentSqlMap.selectPsPaymentForPaySheet",idPaySheet);
		if(paymentRows.isEmpty())
			throw new Exception("Unable to locate PsPaymentRows for PsPaySheet "+idPaySheet);
		for(PsPaymentRow paymentRow : paymentRows){
			paymentRow.setAmount(paymentRow.getAmount().subtract(deltaAmt));
			if(paymentRow.getAmount().compareTo(BigDecimal.ZERO)<0){
				deltaAmt = paymentRow.getAmount().add(BigDecimal.ZERO); //easy way to make a copy
				paymentRow.setAmount(BigDecimal.ZERO);
			}
			else{
				deltaAmt = BigDecimal.ZERO;
			}
			paymentRow.setUpdateUser(updateUser);
			int updated = sqlClient.update("PsPaymentSqlMap.updatePsPayment",paymentRow);
			if(updated != 1){
				throw new Exception("Unable to update PsPayment for PsPaySheet "+idPaySheet);
			}
			
			//If deltaAmt is zero we're done
			if(deltaAmt.compareTo(BigDecimal.ZERO)==0)
				break;
		}*/
		
	   /* EorTax eorTax = new EorTax();
	    List<EorTaxDto> eorTaxResultList = new ArrayList<EorTaxDto>();
	    EorTaxDto eorTaxResultDto = new EorTaxDto();
	    PaySheetDto paySheetDto = new PaySheetDto();
	    EorNetRecoupDto eorNetRecoupDto = new EorNetRecoupDto();
	    if (eorTaxList != null && !eorTaxList.isEmpty()) {
				for (EorTaxDto eorTaxDto : eorTaxList) {
					// if (eorTaxDto.getPaySheetId() != null &&
					// eorTaxDto.getPaySheetId() > 0) {
					paySheetDto = this.adjustTaxesDao.getPaysheetDetailsById(eorTaxDto.getPaySheetId());

					if (paySheetDto == null)
						throw new Exception("Unable to locate PsPaySheet " + paySheetDto.getPaySheetId());

					eorNetRecoupDto = this.adjustTaxesDao.getEorNetRecoupDetails(paySheetDto.getInvoiceGroupId(), paySheetDto.getPaySheetId());
					// paySheetNetRecoup.getNetAmount().compareTo(paySheet.getNetAmount())
					// != 0
					if (eorNetRecoupDto == null && eorNetRecoupDto.getNetAmount().compareTo(paySheetDto.getNetAmount()) != 0)
						throw new Exception("Unable to locate net for PsPaySheet " + paySheetDto.getPaySheetId());
					// check these
					netAmount = paySheetDto.getNetAmount().add(BigDecimal.ZERO);
					recoupAmount = eorNetRecoupDto.getRecoupAmount().add(BigDecimal.ZERO);
					startingRecoupAmount = eorNetRecoupDto.getRecoupAmount().add(BigDecimal.ZERO);
					deltaAmount = deltaAmount.add(taxRow.getChangedAmount().subtract(taxRow.getAmount()));
					taxRow.setAmount(taxRow.getChangedAmount());
					taxRow.setUpdateUser(updateUser);
					BeanUtils.copyProperties(eorTaxDto, eorTax);
					int updated = adjustTaxesDao.updateEorTaxes(eorTax);
					if(updated != 1){
						throw new Exception("Unable to update PsEorTax row "+eorTax.getEorTaxId()+" for PsPaySheet "+paySheetDto.getPaySheetId());
					}
					BeanUtils.copyProperties(eorTax, eorTaxResultDto);
					eorTaxResultList.add(eorTaxResultDto);
				}
	    
	} 
	    return eorTaxResultList;*/
		}
	}catch (BeansException e) {
	    e.printStackTrace();
	    throw e;
	}
	}return eorTaxResultList;
			}

    public void setAdjustTaxesDao(AdjustTaxesDao adjustTaxesDao) {
        this.adjustTaxesDao = adjustTaxesDao;
    }

    
}
