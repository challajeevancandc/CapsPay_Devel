package com.capspay.service.eor.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.service.eor.InvoiceService;


@Transactional
@Service(value = "invoiceService")
public class InvoiceServiceImpl implements InvoiceService {
private static final Logger logger = LoggerFactory.getLogger(InvoiceServiceImpl.class);
	
	@Autowired
	InvoiceDao invoiceDao; 
	
	@Override
	public List<PreInvoiceAuditDto> getInvoiceList(Integer eorId,Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit) throws Exception {
		logger.info("InvoiceServiceImpl -> getInvoiceList");
		try {
			List<PreInvoiceAuditDto> invoiceList = invoiceDao.getInvoiceList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, batchType, status, showActive, loginUserId, searchStartDate, searchEndDate, pageOffset, pageLimit);
			return invoiceList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	//UnFinalize button 
	public Integer unFinalizeInvoice(Integer invoiceGroupId, Integer userId, Integer procedureReturnCode, Integer isExecutivePay) throws Exception {
		logger.info("InvoiceServiceImpl -> unFinalizeInvoice");
		Integer result = 0;
		try {
			result = invoiceDao.unFinalizeInvoice(invoiceGroupId, userId, procedureReturnCode, isExecutivePay);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return result;
	}
	
	public Integer updateInvoiceGroupOnHold(String invoiceGroups, Integer isOnHold) throws Exception {
		logger.info("InvoiceServiceImpl -> updateInvoiceGroupOnHold");
		Integer result = 0;
		try {
			result = invoiceDao.updateInvoiceGroupOnHold(invoiceGroups, isOnHold);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return result;
	}
	
	public Integer getInvoiceListCount(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit){
		logger.info("InvoiceServiceImpl -> getInvoiceListCount");
			return invoiceDao.getInvoiceListCount(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, batchType, status, showActive, loginUserId, searchStartDate, searchEndDate, pageOffset, pageLimit);

	}
	
	
}
