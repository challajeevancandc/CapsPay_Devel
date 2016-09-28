package com.capspay.dao.setup.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.WcGroupDetailDao;
import com.capspay.dto.setup.WcGroupDetailDto;
import com.capspay.dto.setup.wcGroupDetail;
import com.capspay.model.setup.WcCode;
import com.capspay.model.setup.WcGroupDetail;

@Repository
public class WcGroupDetailDaoImpl implements WcGroupDetailDao {

	private static final Logger logger = LoggerFactory.getLogger(WcGroupDetailDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<WcGroupDetailDto> getWcGroupDetailList(Integer wcGroupId, String state) {
		logger.info("WcGroupDetailDaoImpl -> getWcGroupDetailList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("wcGroupId", wcGroupId);
		params.put("state", state);
		return sessionTemplate.selectList("wcGroupComboSqlMap.getWcGroupDetailsList", params);
	}

	@Override
	public WcGroupDetail saveOrUpateWcGroupDetail(WcGroupDetail wcGroupDetail) {
		logger.info("WcGroupDetailDaoImpl -> saveOrUpateWcGroupDetail");
		wcGroupDetail = entityManager.merge(wcGroupDetail);
		return wcGroupDetail;
	}

	@Override
	public WcCode getWcCodeById(final Integer wcCodeId) {
		logger.info("WcGroupDetailDaoImpl -> getWcCodeById");
		WcCode wcCode = new WcCode();
		wcCode = (WcCode) entityManager.find(WcCode.class, wcCodeId);
		return wcCode;
	}
	
	@Override
	public List<WcGroupDetailDto> getWcGroupDetailExportList(Integer wcGroupId) {
		logger.info("WcGroupDetailDaoImpl -> getWcGroupDetailExportList");
		return sessionTemplate.selectList("wcGroupComboSqlMap.getWcGroupDetailExportList", wcGroupId);
	}
	
	@Override
	public wcGroupDetail getWcGroupDetails(Integer wcGroupId, String wcCode, String state) {
		logger.info("WcGroupDetailDaoImpl -> getWcGroupDetails");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("wcGroupId", wcGroupId);
		params.put("state", state);
		params.put("wcCode", wcCode);
		return sessionTemplate.selectOne("wcGroupComboSqlMap.getWcGroupDetails", params);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
