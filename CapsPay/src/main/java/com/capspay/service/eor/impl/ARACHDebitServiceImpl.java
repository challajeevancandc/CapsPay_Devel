package com.capspay.service.eor.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.ARACHDebitDao;
import com.capspay.dto.eor.ARACHDebitsDto;
import com.capspay.service.eor.ARACHDebitService;

@Service(value = "arachDebitService")
@Transactional
public class ARACHDebitServiceImpl implements ARACHDebitService {

	private static final Logger logger = LoggerFactory.getLogger(ARACHDebitServiceImpl.class);

	@Autowired
	ARACHDebitDao arachDebitDao;

	@Override
	public List<ARACHDebitsDto> getARACHDebitInvoiceList(Integer clientId, Integer projectId, String invoiceGroupFrom,
			String invoiceGroupTo, String invoiceNumberFrom, String invoiceNumberTo, String invoiceDateFrom,
			String invoiceDateTo, String paymentDueDateFrom, String paymentDueDateTo, String crTerms,
			Integer isPaymentOnHold, Integer isACHDebitSpecialRequirements, Integer eorId, Long userId)
			throws Exception {
		logger.info("ARACHDebitServiceImpl -> getARACHDebitInvoiceList");
		List<ARACHDebitsDto> arachDebitInvoiceList = new ArrayList<ARACHDebitsDto>();
		try {
			arachDebitInvoiceList = this.arachDebitDao.getARACHDebitInvoiceList(clientId, projectId, invoiceGroupFrom,
					invoiceGroupTo, invoiceNumberFrom, invoiceNumberTo, invoiceDateFrom, invoiceDateTo,
					paymentDueDateFrom, paymentDueDateTo, crTerms, isPaymentOnHold, isACHDebitSpecialRequirements,
					eorId, userId);
			return arachDebitInvoiceList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setArachDebitDao(ARACHDebitDao arachDebitDao) {
		this.arachDebitDao = arachDebitDao;
	}

}
