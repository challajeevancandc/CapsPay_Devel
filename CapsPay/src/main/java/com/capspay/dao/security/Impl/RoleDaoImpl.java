package com.capspay.dao.security.Impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.security.RoleDao;
import com.capspay.model.security.Role;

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
	
	@SuppressWarnings("unchecked")
	@Override
	public List<Role> getRolesList() {
		logger.info("RoleDaoImpl -> getRolesList");
		List<Role> roleList = new ArrayList<Role>();
		try {
			Query query = entityManager.createNamedQuery(Role.GET_ROLE_LIST);
					//createNativeQuery("SELECT s FROM sys_security_role s WHERE deleted=0 ORDER BY s.role_name, s.description ");
			roleList = query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return  roleList;
	}

	@Override
	public Role saveOrUpdateRole(Role role) {
		logger.info("RoleDaoImpl -> saveOrUpdateRole");
		role = entityManager.merge(role);
		return role;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
