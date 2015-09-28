package com.capspay.dao.projects.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.projects.ProjectDao;

/**
 * DB layer for cl_project(Projects) table
 * 
 * @author kshahu
 * 
 */

@Repository
public class ProjectDaoImpl implements ProjectDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ProjectDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	

	@Override
	public List<Object[]> getAllProjectList(Long clientId, Long projectId) {
		logger.info("ProjectDaoImpl -> getAllProjectList");
		return null;
	}

	@Override
	public List<Object[]> getRecentProjectListByClientId(Long clientId) {
		logger.info("ProjectDaoImpl -> getRecentProjectListByClientId");
		return null;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
