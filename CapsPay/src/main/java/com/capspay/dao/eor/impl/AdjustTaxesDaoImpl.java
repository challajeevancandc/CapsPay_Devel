package com.capspay.dao.eor.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.AdjustTaxesDao;
import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.EorNetRecoupDto;
import com.capspay.dto.eor.EorTaxDto;
import com.capspay.dto.eor.PaySheetDto;
import com.capspay.dto.eor.PaymentDto;
import com.capspay.model.eor.EorTax;
import com.capspay.model.gtn.Payment;

@Repository
public class AdjustTaxesDaoImpl implements AdjustTaxesDao {

    private static final Logger logger = LoggerFactory.getLogger(AdjustTaxesDaoImpl.class);

    @PersistenceContext
    private EntityManager entityManager;

    @Autowired
    private SqlSessionTemplate sessionTemplate;

    @Override
	public List<AdjustBillingEmployeeComboDto> getAdjustEorEmployeeList(Long invoiceGroupId) {
		logger.info("AdjustTaxesDaoImpl -> getAdjustEorEmployeeList");
		return sessionTemplate.selectList("adjustTaxesSqlMap.getAdjustEorEmployeeList", invoiceGroupId);
	}
    
    @Override
	public List<EorTaxDto> getAdjustEorTaxList(Long invoiceGroupId, Long eorEmployeeId) {
		logger.info("AdjustTaxesDaoImpl -> getAdjustEorTaxList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("eorEmployeeId", eorEmployeeId);
		return sessionTemplate.selectList("adjustTaxesSqlMap.getAdjustEorTaxList", params);
	}

    @Override
	public Integer updateEorTaxes(EorTax eorTax) {
		logger.info("AdjustTaxesDaoImpl -> updateEorTaxes");
		Integer updated = 1;
		entityManager.merge(eorTax);
		return updated;
	}

    @Override
	public PaySheetDto getPaysheetDetailsById(Long paySheetId) {
		logger.info("AdjustTaxesDaoImpl -> getPaysheetDetailsById");
		return sessionTemplate.selectOne("adjustTaxesSqlMap.getPaysheetDetailsById", paySheetId);
	}

    @Override
	public EorNetRecoupDto getEorNetRecoupDetails(Long invoiceGroupId, Long paySheetId) {
		logger.info("AdjustTaxesDaoImpl -> getEorNetRecoupDetails");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("paySheetId", paySheetId);
		return sessionTemplate.selectOne("adjustTaxesSqlMap.getEorNetRecoupDetails", params);
	}
    
    @Override
	public Integer updatePaySheetNet(PaySheetDto paySheetDto) {
		logger.info("AdjustTaxesDaoImpl -> updatePaySheetNet");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("netAmount", paySheetDto.getNetAmount());
		params.put("updateUser", paySheetDto.getUpdateUser());
		params.put("paySheetId", paySheetDto.getPaySheetId());
		return sessionTemplate.update("adjustTaxesSqlMap.updatePaySheetNet", params);
	}
    
    @Override
	public Integer updateEorEmployeeDeduction(EorNetRecoupDto eorNetRecoupDto) {
		logger.info("AdjustTaxesDaoImpl -> updateEorEmployeeDeduction");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("amount", eorNetRecoupDto.getAmount());
		// params.put("updateUser", eorNetRecoupDto.getu());
		params.put("eorEmployeeDeductionId", eorNetRecoupDto.getEorEmployeeDeductionId());
		return sessionTemplate.update("adjustTaxesSqlMap.getAdjustEorTaxList", params);
	}
    
    @Override
	public Integer updateRecoupOffsettingDeduction(EorNetRecoupDto eorNetRecoupDto) {
		logger.info("AdjustTaxesDaoImpl -> updateRecoupOffsettingDeduction");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("amount", eorNetRecoupDto.getAmount());
		// params.put("updateUser", eorNetRecoupDto.getu());
		params.put("timeDeductionId", eorNetRecoupDto.getTimecardDeductionId());
		return sessionTemplate.update("adjustTaxesSqlMap.getAdjustEorTaxList", params);
	}
    
    @Override
	public boolean insertRecoupAndOffsettingDeductions(Long invoiceGroupId, Integer updateUser, Long eorEmployeeId, String sscn, String payee, Long timecardHeaderId, Long paySheetId, String recoupAmount) {
		logger.info("AdjustTaxesDaoImpl -> insertRecoupAndOffsettingDeductions");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("updateUser", updateUser);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("ssn", sscn);
		params.put("payee", payee);
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("paySheetId", paySheetId);
		params.put("recoupAmount", recoupAmount);
		Boolean result = false;
		Integer inserted = sessionTemplate.insert("batchDeductionSqlMap.insertTimecardFlatRateDeduction", params);
		if (inserted == 1) {
			result = true;
		}
		return result;
	}
    
	public Integer updatePayment(Payment payment) {
		logger.info("AdjustTaxesDaoImpl -> updatePayment");
		Integer updated = 1;
		entityManager.merge(payment);
		return updated;
	}
    
    @Override
    public List<PaymentDto> getPaymentForPaySheet(Long paySheetId) {
    	logger.info("AdjustTaxesDaoImpl -> getPaymentForPaySheet");
    	return sessionTemplate.selectList("adjustTaxesSqlMap.getPaymentForPaySheet", paySheetId);
    }

	@Override
	public void updateInvoiceTotals(Long invoiceGroupId, Integer updateUser) {
		logger.info("AdjustTaxesDaoImpl -> updateInvoiceTotals");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("updateUser", updateUser);
		params.put("isCheckPrinting", 0);
		params.put("isAdjustTaxBilling", 1);
		sessionTemplate.selectList("adjustTaxesSqlMap.updateInvoiceTotals", params);
		
	}

}
