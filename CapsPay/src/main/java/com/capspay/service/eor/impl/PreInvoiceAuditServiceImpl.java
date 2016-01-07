package com.capspay.service.eor.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.service.eor.PreInvoiceAuditService;

@Transactional
@Service(value = "preInvoiceAuditService")
public class PreInvoiceAuditServiceImpl implements PreInvoiceAuditService {

	private static final Logger logger = LoggerFactory.getLogger(PreInvoiceAuditServiceImpl.class);

	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;

	@Override
	public List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchStatus, String invoiceGroupStatus) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> getPreInvoiceAuditList");
		try {
			List<PreInvoiceAuditDto> preInvoiceList = preInvoiceAuditDao.getPreInvoiceAuditList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, loginUserId, searchStartDate, searchEndDate, pageOffset, pageLimit, batchStatus, invoiceGroupStatus);
			return preInvoiceList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public Integer updateDueDateOfInvoiceGroup(String payDate, Integer updateUser, Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> getPreInvoiceAuditList");
		try {
			return this.preInvoiceAuditDao.updateDueDateOfInvoiceGroup(payDate, updateUser, invoiceGroupId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public PreInvoiceAuditDto updateInvoiceGroup(Long invoiceGroupId, Integer updateUser,Integer procedureReturnCode, String process) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> updateInvoiceGroup");
		PreInvoiceAuditDto preInvoiceAuditDto = new PreInvoiceAuditDto();
		Integer returnCode = 0;
		try {
			if (process.equals("finalize")) {
				returnCode =  this.preInvoiceAuditDao.finalizeInvoiceGroup(invoiceGroupId, updateUser, procedureReturnCode);
				if (returnCode == 1) {
					preInvoiceAuditDto.setErrorMessage("Invoice group Finalization is failed for InvoiceGroup "+invoiceGroupId);
				} 
			} else if (process.equals("unConsolidate")){
				returnCode = this.preInvoiceAuditDao.unconsolidateInvoiceGroup(invoiceGroupId, updateUser, procedureReturnCode);
				if (returnCode == 1) {
					preInvoiceAuditDto.setErrorMessage("");
				} 
			}
			return preInvoiceAuditDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> getMessagesOrWarnings");
		try {
			return this.preInvoiceAuditDao.getMessagesOrWarnings(invoiceGroupId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<NoteDto> getInvoiceNotes(Long invoiceGroupId) throws Exception {
		logger.info("PreInvoiceAuditServiceImpl -> getInvoiceNotes");
		try {
			return this.preInvoiceAuditDao.getInvoiceNotes(invoiceGroupId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public Integer getPreInvoiceAuditListCount(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchStatus, String invoiceGroupStatus) {
		logger.info("PreInvoiceAuditServiceImpl -> getPreInvoiceAuditListCount");
		return this.preInvoiceAuditDao.getPreInvoiceAuditListCount(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, loginUserId, searchStartDate, searchEndDate, pageOffset, pageLimit, batchStatus, invoiceGroupStatus);
	}
	
	public void setPreInvoiceAuditDao(PreInvoiceAuditDao preInvoiceAuditDao) {
		this.preInvoiceAuditDao = preInvoiceAuditDao;
	}

	
}
