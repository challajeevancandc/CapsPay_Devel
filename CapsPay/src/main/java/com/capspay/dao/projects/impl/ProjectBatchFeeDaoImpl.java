package com.capspay.dao.projects.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.projects.ProjectBatchFeeDao;
import com.capspay.dto.projects.ProjectBatchFeeDto;
import com.capspay.model.projects.ProjectBatchFee;

@Repository
public class ProjectBatchFeeDaoImpl implements ProjectBatchFeeDao {

	private static final Logger logger = LoggerFactory.getLogger(ProjectBatchFeeDaoImpl.class);

	@PersistenceContext
	EntityManager entityManager;

	@Autowired
	SqlSessionTemplate sessionTemplate;

	@Override
	public List<ProjectBatchFeeDto> getProjectBatchFeeList(final Integer projectId) throws Exception {
		logger.info("ProjectBatchFeeDaoImpl -> getProjectBatchFeeList");
		return sessionTemplate.selectList("projectBatchFeeSqlMap.getProjectBatchFeeList", projectId);
	}

	@Override
	public ProjectBatchFee saveOrUpdateProjectBatchFee(ProjectBatchFee projectBatchFee) throws Exception {
		logger.info("ProjectBatchFeeDaoImpl -> saveOrUpdateProjectBatchFee");
		return entityManager.merge(projectBatchFee);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
