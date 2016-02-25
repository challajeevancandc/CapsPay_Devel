package com.capspay.dao.inquiry.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.inquiry.DuplicatePaymentDao;
import com.capspay.dto.inquiry.DuplicatePaymentDto;
import com.capspay.utils.ApplicationConstants;

@Repository
public class DuplicatePaymentDaoImpl implements DuplicatePaymentDao {
	
	private static final Logger logger = LoggerFactory.getLogger(DuplicatePaymentDaoImpl.class);

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<DuplicatePaymentDto> getDuplicatePaymentList(Integer clientId, Integer projectId, Long batchId, Integer isCheckPaymentType, Integer isShowAllBatches, Integer isCheckPerformanceType, Integer isCheckCostCode, Integer isCheckCpjn, Integer isShowAllProjects, String workStartDateFrom, String workStartDateTo, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filter) {
		logger.info("DuplicatePaymentDaoImpl -> getDuplicatePaymentList");
		
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("clientId", clientId);
		parameter.put("projectId", projectId);
		parameter.put("batchId", batchId);
		parameter.put("isCheckPaymentType", isCheckPaymentType == null || isCheckPaymentType == 0 ? null : isCheckPaymentType);
		parameter.put("isShowAllBatches", isShowAllBatches == null || isShowAllBatches == 0 ? null : isShowAllBatches);
		parameter.put("isCheckPerformanceType", isCheckPerformanceType == null || isCheckPerformanceType == 0 ? null : isCheckPerformanceType);
		parameter.put("isCheckCostCode", isCheckCostCode == null || isCheckCostCode == 0 ? null : isCheckCostCode);
		parameter.put("isCheckCpjn", isCheckCpjn == null || isCheckCpjn == 0 ? null : isCheckCpjn);
		parameter.put("isShowAllProjects", isShowAllProjects == null || isShowAllProjects == 0 ? null : isShowAllProjects);
		parameter.put("workStartDateFrom", workStartDateFrom == null || workStartDateFrom == ApplicationConstants.EMPTY_STRING ? null : workStartDateFrom);
		parameter.put("workStartDateTo", workStartDateTo == null || workStartDateTo == ApplicationConstants.EMPTY_STRING ? null : workStartDateTo);
		parameter.put("startIndex", startIndex);
		parameter.put("pageSize", pageSize);
		parameter.put("orderColumn", sortColumn+ApplicationConstants.EMPTY_SPACE+sortOrder);
		parameter.put("filter", filter);
		List<DuplicatePaymentDto>  list = sessionTemplate.selectList("duplicatePaymentSqlMap.getDuplicatePaymentList", parameter);
		return list;
	}
}
