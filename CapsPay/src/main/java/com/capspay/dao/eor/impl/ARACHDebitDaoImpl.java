package com.capspay.dao.eor.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.ARACHDebitDao;
import com.capspay.dto.eor.ARACHDebitsDto;
import com.capspay.utils.ApplicationConstants;

@Repository
public class ARACHDebitDaoImpl implements ARACHDebitDao {

	private static final Logger logger = LoggerFactory.getLogger(ARACHDebitDaoImpl.class);

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<ARACHDebitsDto> getARACHDebitInvoiceList(Integer clientId, Integer projectId, String invoiceGroupFrom,
			String invoiceGroupTo, String invoiceNumberFrom, String invoiceNumberTo, String invoiceDateFrom,
			String invoiceDateTo, String paymentDueDateFrom, String paymentDueDateTo, String creditTerms,
			Integer isPaymentOnHold, Integer isACHDebitSpecialRequirements, Integer eorId, Long userId) {
		logger.info("AdjustTaxesDaoImpl -> getAdjustEorTaxList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("invoiceGroupFrom", invoiceGroupFrom);
		params.put("invoiceGroupTo", invoiceGroupTo);
		params.put("invoiceNumberFrom", invoiceNumberFrom);
		params.put("invoiceNumberTo", invoiceNumberTo);
		
		if (invoiceDateFrom == null || invoiceDateFrom.length() <= 0 || invoiceDateFrom.equals(ApplicationConstants.EMPTY_STRING)) {
			params.put("invoiceDateFrom", null);
		} else {
			params.put("invoiceDateFrom", invoiceDateFrom);
		}
		
		if (invoiceDateTo == null || invoiceDateTo.length() <= 0 || invoiceDateTo.equals(ApplicationConstants.EMPTY_STRING)) {
			params.put("invoiceDateTo", null);
		} else {
			params.put("invoiceDateTo", invoiceDateTo);
		}
		
		if (paymentDueDateFrom == null || paymentDueDateFrom.length() <= 0 || paymentDueDateFrom.equals(ApplicationConstants.EMPTY_STRING)) {
			params.put("paymentDueDateFrom", null);
		} else {
			params.put("paymentDueDateFrom", paymentDueDateFrom);
		}
		
		if (paymentDueDateTo == null || paymentDueDateTo.length() <= 0 || paymentDueDateTo.equals(ApplicationConstants.EMPTY_STRING)) {
			params.put("paymentDueDateTo", null);
		} else {
			params.put("paymentDueDateTo", paymentDueDateTo);
		}
		
		params.put("creditTerms", creditTerms);
		params.put("isPaymentOnHold", isPaymentOnHold);
		params.put("isACHDebitSpecialRequirements", isACHDebitSpecialRequirements);
		params.put("eorId", eorId);
		params.put("userId", userId);
		return sessionTemplate.selectList("arachDebitSqlMap.getARACHDebitInvoiceList", params);
	}

}
