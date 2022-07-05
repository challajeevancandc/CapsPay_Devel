package com.capspay.service.security.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.security.DepartmentDao;
import com.capspay.dto.combo.SupervisorComboDto;
import com.capspay.dto.combo.TitleComboDto;
import com.capspay.dto.combo.UserNameComboDto;
import com.capspay.dto.security.DepartmentDto;
import com.capspay.model.security.Department;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.security.DepartmentService;

/**
 * @author svangara
 *
 */
@Service(value = "departmentService")
@Transactional
public class DepartmentServiceImpl extends ConcurrencyControllServiceUtility implements DepartmentService {
	
	private static final Logger logger = LoggerFactory.getLogger(DepartmentServiceImpl.class);
	
	@Autowired
	DepartmentDao departmentDao;
	
	@Override
	public List<DepartmentDto> getDepartmentList() throws Exception {
		logger.info("DepartmentServiceImpl -> getDepartmentList");
		try {
			return departmentDao.getDepartmentList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public DepartmentDto saveOrUpdateDepartment(DepartmentDto departmentDto) throws Exception {
		logger.info("DepartmentServiceImpl -> saveOrUpdateDepartment");
		try {
			Department department = new Department();
			//Concurrency control
			if (departmentDto.getSecurityDepartmentId() != null && departmentDto.getSecurityDepartmentId() > 0) {
				department = getEntityById(Department.class, departmentDto.getSecurityDepartmentId());
				checkConcurrencyControl(department.getUpdateCount(), departmentDto.getUpdateCount());
			}
			if (departmentDto.getSupervisorUserId() == null || departmentDto.getSupervisorUserId() < 1) {
				departmentDto.setSupervisorUserId(null);
			}
			if (departmentDto.getSecurityDepartmentId() == null || departmentDto.getSecurityDepartmentId() < 1) {
				departmentDto.setSecurityDepartmentId(null);
				departmentDto.setUpdateCount(0);
			} else {
				departmentDto.setUpdateCount(departmentDto.getUpdateCount() + 1);
				if (departmentDto.getDeleted() == 1) {
					int inUse = departmentDao.checkSecurityUserInUse(department.getSecurityUserId());
					if (inUse > 0) {
						departmentDto.setUpdateCount(-1);
						departmentDto.setMessage("User Name '" + departmentDto.getSecurityUserName() + "' can't delete as it is already assigned as Supervisor.");
						return departmentDto;
					}
				}
			}
			departmentDto.setUpdateDatetime(new Date());
			BeanUtils.copyProperties(departmentDto, department);
			department = departmentDao.saveOrUpdateDepartment(department);
			BeanUtils.copyProperties(department, departmentDto);
			return departmentDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<UserNameComboDto> getUserNameList() throws Exception {
		logger.info("DepartmentServiceImpl -> getUserNameList");
		try {
			return departmentDao.getUserNameList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<SupervisorComboDto> getSupervisorList(Integer securityUserId) throws Exception {
		logger.info("DepartmentServiceImpl -> getSupervisorList");
		try {
			return departmentDao.getSupervisorList(securityUserId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<TitleComboDto> getTitleList() throws Exception {
		logger.info("DepartmentServiceImpl -> getTitleList");
		try {
			return departmentDao.getTitleList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public void setDepartmentDao(DepartmentDao departmentDao) {
		this.departmentDao = departmentDao;
	}
}