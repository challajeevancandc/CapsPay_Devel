package com.capspay.service.projects.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.projects.ProjectEmployeeDao;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.projects.ProjectEmployeeService;

@Service(value = "projectEmployeeService")
@Transactional
public class ProjectEmployeeServiceImpl extends ConcurrencyControllServiceUtility implements ProjectEmployeeService {
	
	private static final Logger logger = LoggerFactory.getLogger(ProjectEmployeeServiceImpl.class);

	@Autowired
	ProjectEmployeeDao projectEmployeeDao;

	@Override
	public List<ProjectEmployeeDto> getProjectEmployeeList(Long projectId,
			Long projectEmployeeId, Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> getProjectEmployeeList");
		try {
			if (projectEmployeeId == null) {
				projectEmployeeId = 0L;
			}
			List<ProjectEmployeeDto> projectEmployeeList = projectEmployeeDao.getProjectEmployeeList(projectId, projectEmployeeId, page, startIndex, pageSize, sortColumn, sortDirection, filter);
			return projectEmployeeList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public Long getTotalProjectEmployee(Long projectId) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> getTotalProjectEmployee");
		try {
			return projectEmployeeDao.getTotalProjectEmployee(projectId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setProjectEmployeeDao(ProjectEmployeeDao projectEmployeeDao) {
		this.projectEmployeeDao = projectEmployeeDao;
	}
	
}
