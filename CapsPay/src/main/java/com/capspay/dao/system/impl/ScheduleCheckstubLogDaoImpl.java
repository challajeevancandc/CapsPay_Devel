/**
 * 
 */
package com.capspay.dao.system.impl;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.ScheduleCheckstubLogDao;
import com.capspay.model.system.ScheduleCheckstubLog;

/**
 * @author vyella
 *
 */
@Repository
@Transactional
public class ScheduleCheckstubLogDaoImpl implements ScheduleCheckstubLogDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ScheduleCheckstubLogDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public void saveFmsData(ScheduleCheckstubLog fmsErrorLog) {
		System.out.println("Entry into saveFmsData " + fmsErrorLog.toString());
		fmsErrorLog = entityManager.merge(fmsErrorLog);
		System.out.println(fmsErrorLog.getAuditId());
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
