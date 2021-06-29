/**
 * 
 */
package com.capspay.dao.system.impl;

import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.ScheduleErrorLogDao;
import com.capspay.model.system.ScheduleErrorLog;

/**
 * @author vyella
 *
 */
@Repository
@Transactional
public class ScheduleErrorLogDaoImpl implements ScheduleErrorLogDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ScheduleErrorLogDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	
	  @Override 
	  public void saveErrorLogData(ScheduleErrorLog fmsErrorLog, Map<String, String> params) { 
	  logger.error("Entry into saveScheduleErrorLogData ");
	  sessionTemplate.insert("reportSqlMap.saveScheduleErrorLog", params);
	  
	  }
	 
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public void saveErrorLogData(ScheduleErrorLog autoFundsErrorLog, Map<String, String> params) {
		System.out.println("Entry into saveErrorLogData ");
		sessionTemplate.insert("reportSqlMap.saveScheduleErrorLog", params);		
	}

}
