package com.capspay.service.projects.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.projects.ProjectAccruedDao;
import com.capspay.dto.projects.ProjectAccruedDto;
import com.capspay.service.projects.ProjectAccruedService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;

@Service("projectAccruedService")
@Transactional
public class ProjectAccruedServiceImpl implements ProjectAccruedService {

	private static final Logger logger = LoggerFactory.getLogger(ProjectAccruedServiceImpl.class);

	@Autowired
	ProjectAccruedDao projectAccruedDao;

	@Override
	public List<ProjectAccruedDto> getProjectProjectAccruedList(Integer projectId, String startOfWeekFrom, String startOfWeekTo, Integer fringeTypeId, String showPendingBatches, String filter, String sortParam, String sortDirection, Integer pageOffset, Integer pageLimit) throws Exception {
		logger.info("ProjectAccruedServiceImpl -> getProjectProjectAccruedList");
		List<ProjectAccruedDto> projectAccruedDtoList = new ArrayList<ProjectAccruedDto>();
		try {
			if (filter != null) {
				StringBuilder filterParams = getFilterParams(filter);
				filter = filterParams.toString();
			} else {
				filter = ApplicationConstants.EMPTY_STRING;
			}
			projectAccruedDtoList = projectAccruedDao.getProjectProjectAccruedList(projectId, startOfWeekFrom, startOfWeekTo, fringeTypeId, showPendingBatches, filter, sortParam, sortDirection, pageOffset, pageLimit);
			return projectAccruedDtoList;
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
					if ("employeeName".equals(filter.getProperty())) {
						filterParams.append(" AND employeeName LIKE '%").append(filter.getValue()).append("%'");
					} else if ("ssn".equals(filter.getProperty())) {
						filterParams.append(" AND ssn LIKE '%").append(filter.getValue()).append("%'");
					}
				}
			} else {
				filterParams.append(" AND 1 = 1 ");
			}

			return filterParams;
		}
		
		public Integer payOutBatch(Integer batchId, Integer userId, Integer projectId, String fromDate, String toDate, Integer fringeTypeId) throws Exception {
			return projectAccruedDao.payOutBatch(batchId, userId, projectId, fromDate, toDate, fringeTypeId);
			
		}
		public void setProjectAccruedDao(ProjectAccruedDao projectAccruedDao) {
			this.projectAccruedDao = projectAccruedDao;
		}
	
}
