package com.capspay.dao.common.impl;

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

import com.capspay.dao.common.VendorDao;
import com.capspay.dto.common.VendorSearchDto;

@Repository
public class VendorDaoImpl implements VendorDao {

	private static final Logger logger = LoggerFactory.getLogger(VendorDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<VendorSearchDto> getVendorList(String vendorName, String vendorNumber, Long eorId) {
		logger.info("VendorDaoImpl -> getVendorList");
		Map<String, Object> param = new HashMap<String, Object>();
		if( vendorName == null){
			param.put("vendorName", "%");
		}else{
			param.put("vendorName", vendorName);
		}
		if( vendorNumber == null){
			param.put("vendorNumber", "%");
		}else{
			param.put("vendorNumber", vendorNumber);
		}
		param.put("eorId", eorId);
		return sessionTemplate.selectList("vendorListSqlMap.getVendorList", param);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
