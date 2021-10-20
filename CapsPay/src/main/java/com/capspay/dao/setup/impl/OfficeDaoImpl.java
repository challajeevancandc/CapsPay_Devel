package com.capspay.dao.setup.impl;

import java.util.ArrayList;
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

import com.capspay.dao.setup.OfficeDao;
import com.capspay.dto.combo.BankAccountComboDto;
import com.capspay.dto.combo.OfficeComboDto;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.model.setup.Office;

/**
 * 
 * @author pdevi
 * 
 */

@Repository
public class OfficeDaoImpl implements OfficeDao {
	private static final Logger logger = LoggerFactory.getLogger(OfficeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	@SuppressWarnings("unchecked")
	public List<OfficeDto> getOfficeList(Integer eorId) {
		logger.info("OfficeDaoImpl -> getOfficeList");
		//return (List<Office>) entityManager.createNamedQuery(Office.GET_OFFICE_LIST).getResultList();
		List<OfficeDto> officeList = new ArrayList<OfficeDto>();
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("eorId", eorId);
		officeList = sessionTemplate.selectList("officeSqlMap.getOfficeList", parameterMap);
		return officeList;
	}

	@Override
	public Office saveOrUpdateOffice(Office office) {
		logger.info("OfficeDaoImpl -> saveOrUpdateOffice");
		office = entityManager.merge(office);
		return office;
	}

	@Override
	public List<OfficeComboDto> getOfficeComboList(Integer isVirtualOffice) {
		logger.info("OfficeDaoImpl -> getOfficeComboList");
		if (isVirtualOffice == null) {
			isVirtualOffice =0;
		}
//		List<OfficeComboDto> officeComboList = sessionTemplate.selectList("officeSqlMap.getOfficeComboList", isVirtualOffice);
		return sessionTemplate.selectList("officeSqlMap.getOfficeComboList", isVirtualOffice);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
