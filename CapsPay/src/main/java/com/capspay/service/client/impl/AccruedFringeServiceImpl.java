package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.AccruedFringeDao;
import com.capspay.dto.client.AccruedFringeDto;
import com.capspay.service.client.AccruedFringeService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;

@Service("accruedFringeService")
@Transactional
public class AccruedFringeServiceImpl implements AccruedFringeService {

	private static final Logger logger = LoggerFactory.getLogger(AccruedFringeServiceImpl.class);

	@Autowired
	AccruedFringeDao accruedFringeDao;

	@Override
	public List<AccruedFringeDto> getAccruedFringeList(Integer eorId, Integer clientId,  Integer showAllClients,  Integer fringeTypeId,  Integer showPendingBatches, String filter, String sortColumn, String sortDirection, Integer pageOffset, Integer pageLimit) throws Exception {
		logger.info("AccruedFringeServiceImpl -> getAccruedFringeList");
		List<AccruedFringeDto> accruedFringeDtoList = new ArrayList<AccruedFringeDto>();
		try {
			if (filter != null) {
				StringBuilder filterParams = getFilterParams(filter);
				filter = filterParams.toString();
			} else {
				filter = ApplicationConstants.EMPTY_STRING;
			}
			accruedFringeDtoList = accruedFringeDao.getAccruedFringeList(eorId, clientId, showAllClients, fringeTypeId, showPendingBatches, filter, sortColumn, sortDirection, pageOffset, pageLimit);
			return accruedFringeDtoList;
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
				if ("clientName".equals(filter.getProperty())) {
					filterParams.append(" AND clientName LIKE '%").append(filter.getValue()).append("%'");
				} else if ("projectName".equals(filter.getProperty())) {
					filterParams.append(" AND projectName LIKE '%").append(filter.getValue()).append("%'");
				}
			}
		} else {
			filterParams.append(" AND 1 = 1 ");
		}

		return filterParams;
	}

	public void setAccruedFringeDao(AccruedFringeDao accruedFringeDao) {
		this.accruedFringeDao = accruedFringeDao;
	}

}
