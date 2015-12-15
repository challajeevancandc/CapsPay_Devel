package com.capspay.dao.rules.impl;

import java.util.ArrayList;
import java.util.List;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import com.capspay.dao.rules.ChangeOfDayAssignmentDao;
import com.capspay.dto.rules.ChangeOfDayAssignmentDto;
import com.capspay.model.rules.ChangeOfDayAssignment;

@Repository
public class ChangeOfDayAssignmentDaoImpl implements ChangeOfDayAssignmentDao {
	private static final Logger logger = LoggerFactory.getLogger(ChangeOfDayAssignmentDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	/**
	 * Get Change Of Day Assignment List
	 */
	@Override
	public List<ChangeOfDayAssignmentDto> getChangeOfDayAssignmentList(Integer contractId) {
		logger.info("ChangeOfDayAssignmentDaoImpl -> getChangeOfDayAssignmentList");
		List<ChangeOfDayAssignmentDto> changeOfDayAssignmentList = new ArrayList<ChangeOfDayAssignmentDto>();
		changeOfDayAssignmentList = sessionTemplate.selectList("changeOfDayAssignmentSqlMap.getChangeOfDayAssignmentList",contractId);
		return changeOfDayAssignmentList;
	}

	/**
	 * saving or update Change Of Day Assignment data to database .
	 */
	@Override
	public ChangeOfDayAssignment saveOrUpdateChangeOfDayAssignment(ChangeOfDayAssignment changeOfDayAssignment) {
		logger.info("ChangeOfDayAssignmentDaoImpl -> saveOrUpdateChangeOfDayAssignment");
		changeOfDayAssignment = entityManager.merge(changeOfDayAssignment);
		return changeOfDayAssignment;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
