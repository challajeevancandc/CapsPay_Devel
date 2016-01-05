package com.capspay.service.projects.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.projects.ProjectEmployeeDao;
import com.capspay.dto.projects.ProjectEmployeeDto;
import com.capspay.dto.projects.ProjectEmployeeExpenseDto;
import com.capspay.dto.projects.ProjectEmployeeOccupationDto;
import com.capspay.model.projects.ProjectEmployeeExpense;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.projects.ProjectEmployeeService;

@Service(value = "projectEmployeeService")
@Transactional
public class ProjectEmployeeServiceImpl extends ConcurrencyControllServiceUtility implements ProjectEmployeeService {

	private static final Logger logger = LoggerFactory.getLogger(ProjectEmployeeServiceImpl.class);

	@Autowired
	ProjectEmployeeDao projectEmployeeDao;

	@Override
	public List<ProjectEmployeeDto> getProjectEmployeeList(Integer projectId, Integer projectEmployeeId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> getProjectEmployeeList");
		try {
			if (projectEmployeeId == null) {
				projectEmployeeId = 0;
			}
			List<ProjectEmployeeDto> projectEmployeeList = projectEmployeeDao.getProjectEmployeeList(projectId, projectEmployeeId, page, startIndex, pageSize, sortColumn, sortDirection, filter);
			return projectEmployeeList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public Integer getTotalProjectEmployee(Integer projectId) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> getTotalProjectEmployee");
		try {
			return projectEmployeeDao.getTotalProjectEmployee(projectId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ProjectEmployeeExpenseDto> getProjectEmployeeExpenseList(Integer projectEmployeeId) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> getProjectEmployeeList");
		try {
			List<ProjectEmployeeExpenseDto> projectEmployeeExpenseList = projectEmployeeDao.getProjectEmployeeExpenseList(projectEmployeeId);
			return projectEmployeeExpenseList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public ProjectEmployeeExpenseDto saveOrUpdateProjectEmployeeExpense(ProjectEmployeeExpenseDto projectEmployeeExpenseDto) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> saveOrUpdateProjectEmployeeExpense");
		try {
			ProjectEmployeeExpense projectEmployeeExpense = new ProjectEmployeeExpense();
			// Concurrency Control
			if (projectEmployeeExpenseDto.getProjectEmployeeExpenseId() != null && projectEmployeeExpenseDto.getProjectEmployeeExpenseId() > 0) {
				projectEmployeeExpense = getEntityById(ProjectEmployeeExpense.class, projectEmployeeExpenseDto.getProjectEmployeeExpenseId());
				checkConcurrencyControl(projectEmployeeExpense.getUpdateCount(), projectEmployeeExpenseDto.getUpdateCount());
			}
			// Save/Update/Delete
			BeanUtils.copyProperties(projectEmployeeExpenseDto, projectEmployeeExpense);
			if (projectEmployeeExpenseDto.getProjectEmployeeExpenseId() == null || projectEmployeeExpenseDto.getProjectEmployeeExpenseId() < 1) {
				projectEmployeeExpense.setProjectEmployeeExpenseId(null);
				projectEmployeeExpense.setUpdateCount(0);
			} else {
				projectEmployeeExpense.setUpdateCount(projectEmployeeExpenseDto.getUpdateCount() + 1);
			}
			projectEmployeeExpense.setUpdateDatetime(new Date());
			projectEmployeeExpense = this.projectEmployeeDao.saveOrUpdateProjectEmployeeExpense(projectEmployeeExpense);
			BeanUtils.copyProperties(projectEmployeeExpense, projectEmployeeExpenseDto);
			return projectEmployeeExpenseDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ProjectEmployeeOccupationDto> getProjectEmployeeOccupationList(Integer projectEmployeeId) throws Exception {
		logger.info("ProjectEmployeeServiceImpl -> getProjectEmployeeOccupationList");
		try {
			List<ProjectEmployeeOccupationDto> projectEmployeeOccupationList = projectEmployeeDao.getProjectEmployeeOccupationList(projectEmployeeId);
			return projectEmployeeOccupationList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setProjectEmployeeDao(ProjectEmployeeDao projectEmployeeDao) {
		this.projectEmployeeDao = projectEmployeeDao;
	}

}
