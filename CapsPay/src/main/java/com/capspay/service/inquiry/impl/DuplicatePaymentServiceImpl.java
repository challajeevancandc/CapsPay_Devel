package com.capspay.service.inquiry.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.inquiry.DuplicatePaymentDao;
import com.capspay.dto.inquiry.DuplicatePaymentDto;
import com.capspay.service.inquiry.DuplicatePaymentService;

@Service(value = "duplicatePaymentService")
@Transactional
public class DuplicatePaymentServiceImpl implements DuplicatePaymentService {
	
	private static final Logger logger = LoggerFactory.getLogger(DuplicatePaymentServiceImpl.class);
	
	@Autowired
	private DuplicatePaymentDao duplicatePaymentDao;

	@Override
	public List<DuplicatePaymentDto> getDuplicatePaymentList(Integer clientId, Integer projectId, Long batchId, Integer isCheckPaymentType, Integer isShowAllBatches, Integer isCheckPerformanceType, Integer isCheckCostCode, Integer isCheckCpjn, Integer isShowAllProjects, String workStartDateFrom, String workStartDateTo, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("DuplicatePaymentServiceImpl -> getDuplicatePaymentList");
		try {
			return this.duplicatePaymentDao.getDuplicatePaymentList(clientId, projectId, batchId, isCheckPaymentType, isShowAllBatches, isCheckPerformanceType, isCheckCostCode, isCheckCpjn, isShowAllProjects, workStartDateFrom, workStartDateTo, startIndex, pageSize);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setDuplicatePaymentDao(DuplicatePaymentDao duplicatePaymentDao) {
		this.duplicatePaymentDao = duplicatePaymentDao;
	}
}
