/**
 * 
 */
package com.capspay.dao.system.impl;

import java.util.HashMap;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.QueueLogDao;
import com.capspay.dto.eor.QueueLogVO;

/**
 * @author vyella
 *
 */
@Repository
@Transactional
public class QueueLogDaoImpl implements QueueLogDao {
	
	private static final Logger logger = LoggerFactory.getLogger(QueueLogDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public void saveQueueLog(QueueLogVO queueLogVO) {
		System.out.println("Entry into saveQueueLog ");
		Map<String, String> params = new HashMap<String, String>();
		params.put("queueName", queueLogVO.getQueueName());
		params.put("message", queueLogVO.getMessage());
		params.put("uniqueId", queueLogVO.getUniqueId());
		params.put("status", queueLogVO.getStatus());
		sessionTemplate.insert("reportSqlMap.saveQueueLog", params);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public boolean checkMessageExistByMessageId(String messageId, String status) {
		Map<String, String> params = new HashMap<>();
		params.put("messageId", messageId);
		params.put("status", status);
		String messageIdfromDB = sessionTemplate.selectOne("reportSqlMap.getQueueLogDataByMessageId", params);
		if(messageIdfromDB == null) {
			return true;
		}
		return false;
	}

}
