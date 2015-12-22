package com.capspay.service.eor.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.service.eor.PreInvoiceAuditService;


@Transactional
@Service(value = "preInvoiceAuditService")
public class PreInvoiceAuditServiceImpl implements PreInvoiceAuditService {
	
	private static final Logger logger = LoggerFactory.getLogger(PreInvoiceAuditServiceImpl.class);
	
	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao; 
	
	@Override
	public List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId,Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> getPreInvoiceAuditList");
		try {
			List<PreInvoiceAuditDto> preInvoiceList = preInvoiceAuditDao.getPreInvoiceAuditList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, loginUserId, searchStartDate, searchEndDate, pageOffset, pageLimit);
			return preInvoiceList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

}
