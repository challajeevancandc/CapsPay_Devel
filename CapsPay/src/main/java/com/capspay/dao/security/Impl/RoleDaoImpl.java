package com.capspay.dao.security.Impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.security.RoleDao;
import com.capspay.dto.security.RoleDto;
import com.capspay.dto.security.SecurableDto;
import com.capspay.model.security.Role;
import com.capspay.model.security.RoleSecurablesMapping;

/**
 * DB layer for sys_security_role(Roles) table
 * 
 * @author apuppala
 * 
 */
@Repository
public class RoleDaoImpl implements RoleDao {
	
	private static final Logger logger = LoggerFactory.getLogger(RoleDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	
	/**
	 * To get Role List
	 */
	@Override
	public List<RoleDto> getRolesList() {
		logger.info("RoleDaoImpl -> getRolesList");
		return sessionTemplate.selectList("roleSqlMap.getRoleList");
	}
	
	
	/**
	 * To get Securable List
	 * @param securityRoleId
	 */
	@Override
	public List<SecurableDto> getSecurableList(Integer securityRoleId) {
		logger.info("RoleDaoImpl -> getSecurableList");
		return sessionTemplate.selectList("roleSqlMap.getSecurableList", securityRoleId);
	}

	/**
	 * To save Or Update Roles
	 * @param Role
	 */
	@Override
	public Role saveOrUpdateRole(Role role) {
		logger.info("RoleDaoImpl -> saveOrUpdateRole");
		return entityManager.merge(role);
	}

	/**
	 * To save Or Update RoleSecurables
	 */
	@Override
	public RoleSecurablesMapping saveOrUpdateRoleSecurables(RoleSecurablesMapping roleSecurablesMapping) {
		logger.info("RoleDaoImpl -> saveOrUpdateRoleSecurables");
		return entityManager.merge(roleSecurablesMapping);
	}
	
	@Override
	public void deleteSecurables(Integer securityRoleId) {
		logger.info("RoleDaoImpl -> deleteSecurables");
		sessionTemplate.update("roleSqlMap.deleteSecurables", securityRoleId);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
