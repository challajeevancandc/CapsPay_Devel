package com.capspay.service.eor.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.VoidAdjustmentDao;
import com.capspay.dto.eor.VoidAdjustmentDto;
import com.capspay.service.eor.VoidAdjustmentService;

@Transactional
@Service(value = "voidAdjustmentService")
public class VoidAdjustmentServiceImpl implements VoidAdjustmentService {
	
	private static final Logger logger = LoggerFactory.getLogger(VoidAdjustmentServiceImpl.class);
	
	@Autowired
	VoidAdjustmentDao voidAdjustmentDao;

	@Override
	public List<VoidAdjustmentDto> getVoidAdjustmentList(String ssn ,Integer eorEmployeeId ,Integer clientId ,Integer projectId ,Integer officeId ,Integer bankId ,Long invoiceGroupIdFrom ,Long invoiceGroupIdTo ,Long batchIdFrom ,Long batchIdTo ,Integer checkNumberFrom ,Integer checkNumberTo ,String payDateFrom ,String payDateTo ,Integer isReIssuechecks) throws Exception {
		logger.info("VoidAdjustmentServiceImpl -> getVoidAdjustmentList");
		try {
			return this.voidAdjustmentDao.getVoidAdjustmentList(ssn, eorEmployeeId, clientId, projectId, officeId, bankId, invoiceGroupIdFrom, invoiceGroupIdTo, batchIdFrom, batchIdTo, checkNumberFrom, checkNumberTo, payDateFrom, payDateTo, isReIssuechecks);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

}
