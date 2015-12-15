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
import com.capspay.dao.rules.NightPremiumAssignmentDao;
import com.capspay.dto.rules.NightPremiumAssignmentDto;
import com.capspay.model.rules.NightPremiumAssignment;

@Repository
public class NightPremiumAssignmentDaoImpl implements NightPremiumAssignmentDao {
	
	private static final Logger logger = LoggerFactory.getLogger(NightPremiumAssignmentDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	/**
	 * Get Night Premium Assignment List
	 */
	@Override
	public List<NightPremiumAssignmentDto> getNightPremiumAssignmentList(Integer contractId) {
		logger.info("NightPremiumAssignmentDaoImpl -> getNightPremiumAssignmentList");
		List<NightPremiumAssignmentDto> nightPremiumAssignmentList = new ArrayList<NightPremiumAssignmentDto>();
		nightPremiumAssignmentList = sessionTemplate.selectList("nightPremiumAssignmentSqlMap.getNightPremiumAssignmentList",contractId);
		return nightPremiumAssignmentList;
	}

	/**
	 * saving or update Night Premium Assignment data to database .
	 */
	@Override
	public NightPremiumAssignment saveOrUpdateNightPremiumAssignment(NightPremiumAssignment nightPremiumAssignment) {
		logger.info("NightPremiumAssignmentDaoImpl -> saveOrUpdateNightPremiumAssignment");
		nightPremiumAssignment = entityManager.merge(nightPremiumAssignment);
		return nightPremiumAssignment;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
