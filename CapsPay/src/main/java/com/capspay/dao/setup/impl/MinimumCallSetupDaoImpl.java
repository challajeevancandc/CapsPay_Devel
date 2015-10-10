package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.MinimumCallSetupDao;
import com.capspay.dto.setup.MinimumCallSetupDto;
import com.capspay.model.setup.MinimumCallSetup;

@Repository
public class MinimumCallSetupDaoImpl implements MinimumCallSetupDao {

	private static final Logger logger = LoggerFactory.getLogger(MinimumCallSetupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<MinimumCallSetupDto> getMinimumCallSetupList(Long contractId) {
		List<MinimumCallSetupDto> minimumCallSetupList = new ArrayList<MinimumCallSetupDto>();
		logger.info("MinimumCallSetupDaoImpl -> getMinimumCallSetupList");
		try {
			minimumCallSetupList = sessionTemplate.selectList("minimumCallSetupSqlMap.getMinimumCallSetupList", contractId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return minimumCallSetupList;
	}

	/**
	 * saving or update Minimum Call Setup data to database .
	 */
	@Override
	public MinimumCallSetup saveOrUpdateMinimumCallSetup(MinimumCallSetup minimumCallSetup) {
		logger.info("MinimumCallSetupDaoImpl -> save MinimumCallSetup");
		minimumCallSetup = entityManager.merge(minimumCallSetup);
		return minimumCallSetup;
	}
	
	@Override
	public MinimumCallSetupDto getMinimumCallSetupListById(Long hgMinCallAssignmentId) {
		logger.info("MinimumCallSetupDaoImpl -> getMinimumCallSetupListById");
		MinimumCallSetupDto minimumCallSetupDto = new MinimumCallSetupDto();
		minimumCallSetupDto = sessionTemplate.selectOne("minimumCallSetupSqlMap.getMinimumCallSetupListById", hgMinCallAssignmentId);
		return minimumCallSetupDto;
		
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
