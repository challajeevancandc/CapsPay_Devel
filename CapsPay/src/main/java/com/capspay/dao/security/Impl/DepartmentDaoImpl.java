package com.capspay.dao.security.Impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.security.DepartmentDao;
import com.capspay.dto.combo.SupervisorComboDto;
import com.capspay.dto.combo.TitleComboDto;
import com.capspay.dto.combo.UserNameComboDto;
import com.capspay.dto.security.DepartmentDto;
import com.capspay.model.security.Department;

/**
 * 
 * @author svangara
 * 
 */
@Repository
public class DepartmentDaoImpl implements DepartmentDao {
	
	private static final Logger logger = LoggerFactory.getLogger(DepartmentDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<DepartmentDto> getDepartmentList() {
		logger.info("DepartmentDaoImpl -> getDepartmentList");
		return sessionTemplate.selectList("departmentSqlMap.getDepartmentList");
	}
	
	@Override
	public Department saveOrUpdateDepartment(Department department) {
		logger.info("DepartmentDaoImpl -> saveOrUpdateDepartment");
		department = entityManager.merge(department);
		return department;
	}
	
	@Override
	public List<UserNameComboDto> getUserNameList() {
		logger.info("DepartmentDaoImpl -> getUserNameList");
		return sessionTemplate.selectList("departmentSqlMap.getUserNameList");
	}
	
	@Override
	public List<SupervisorComboDto> getSupervisorList(Integer securityUserId) {
		logger.info("DepartmentDaoImpl -> getSupervisorList");
		if (securityUserId == null) {
			return sessionTemplate.selectList("departmentSqlMap.getSupervisorList");
		} else {
			return sessionTemplate.selectList("departmentSqlMap.getSupervisorFilterList", securityUserId);
		}
	}
	
	@Override
	public List<TitleComboDto> getTitleList() {
		logger.info("DepartmentDaoImpl -> getTitleList");
		return sessionTemplate.selectList("departmentSqlMap.getTitleList");
	}
	
	@Override
	public Integer checkSecurityUserInUse(Integer securityUserId) {
		logger.info("DepartmentDaoImpl -> checkSecurityUserInUse");
		int count = sessionTemplate.selectOne("departmentSqlMap.checkSecurityUserInUse", securityUserId);
		return count;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
