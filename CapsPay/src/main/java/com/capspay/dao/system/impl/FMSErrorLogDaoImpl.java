/**
 * 
 */
package com.capspay.dao.system.impl;

import java.util.Date;
import java.util.Iterator;
import java.util.Map;
import java.util.Map.Entry;

import javax.persistence.EntityManager;
import javax.persistence.EntityTransaction;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.FMSErrorLogDao;
import com.capspay.model.system.FMSErrorLog;

/**
 * @author vyella
 *
 */
@Repository
@Transactional
public class FMSErrorLogDaoImpl implements FMSErrorLogDao {
	
	private static final Logger logger = LoggerFactory.getLogger(FMSErrorLogDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public void saveFmsData(FMSErrorLog fmsErrorLog) {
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

	@Override
	public void saveFmsBulkData(Map<Long, String> errorMap) {
		Iterator<Entry<Long, String>> iterator = errorMap.entrySet().iterator();
		//EntityTransaction entityTransaction = entityManager.getTransaction();
		try {
			//entityTransaction.begin();
			while(iterator.hasNext()) {
				System.out.println("*****HHHHH****)");
				//entityTransaction.commit();
				//entityTransaction.begin();
				Entry<Long, String> entry = iterator.next();
				FMSErrorLog fmsErrorLog = new FMSErrorLog();
				fmsErrorLog.setCheckNumber(String.valueOf(entry.getKey()));
				fmsErrorLog.setErrorMessage(entry.getValue());
				fmsErrorLog.setUpdateDatetime(new Date());
				fmsErrorLog.setDeleted(0);
				entityManager.merge(fmsErrorLog);
			}
			//entityTransaction.commit();
		 } catch (RuntimeException e) {
		    throw e;
		} finally {
		    entityManager.close();
		}
	}

}
