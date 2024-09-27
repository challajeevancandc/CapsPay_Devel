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
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;

@Service(value = "duplicatePaymentService")
@Transactional (timeout = 7200)
public class DuplicatePaymentServiceImpl implements DuplicatePaymentService {
	
	private static final Logger logger = LoggerFactory.getLogger(DuplicatePaymentServiceImpl.class);
	
	@Autowired
	private DuplicatePaymentDao duplicatePaymentDao;

	@Override
	public List<DuplicatePaymentDto> getDuplicatePaymentList(Integer clientId, Integer projectId, Long batchId, Integer isCheckPaymentType, Integer isShowAllBatches, Integer isCheckPerformanceType, Integer isCheckCostCode, Integer isCheckCpjn, Integer isShowAllProjects, String workStartDateFrom, String workStartDateTo, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filter) throws Exception {
		logger.info("DuplicatePaymentServiceImpl -> getDuplicatePaymentList");
		try {
			if (sortColumn == null || sortOrder.isEmpty()) {
				sortColumn = "lastName";
			}
			if (sortOrder == null || sortOrder.isEmpty()) {
				sortOrder = "ASC";
			}
			if (filter != null) {
				StringBuilder filterParams = getFilterParams(filter);
				filter = filterParams.toString();
			} else {
				filter = ApplicationConstants.EMPTY_STRING;
			}
			return this.duplicatePaymentDao.getDuplicatePaymentList(clientId, projectId, batchId, isCheckPaymentType, isShowAllBatches, isCheckPerformanceType, isCheckCostCode, isCheckCpjn, isShowAllProjects, workStartDateFrom, workStartDateTo, startIndex, pageSize, sortColumn, sortOrder, filter);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	private StringBuilder getFilterParams(String filterParam) {
		StringBuilder filterParams = new StringBuilder();
		if (filterParam != null && !filterParam.isEmpty()) {
			List<Filter> filterList = JsonUtil.getJsonFilterObject(filterParam);
			for (Filter filter : filterList) {
				if ("lastName".equalsIgnoreCase(filter.getProperty())) {
					filterParams.append(" AND lastName LIKE '%").append(filter.getValue()).append("%'");
				} else if ("firstName".equalsIgnoreCase(filter.getProperty())) {
					filterParams.append(" AND firstName LIKE '%").append(filter.getValue()).append("%'");
				}
			}
		} else {
			filterParams.append(" AND 1 = 1 ");
		}

		return filterParams;
	}

	public void setDuplicatePaymentDao(DuplicatePaymentDao duplicatePaymentDao) {
		this.duplicatePaymentDao = duplicatePaymentDao;
	}
}
