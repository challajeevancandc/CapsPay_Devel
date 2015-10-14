package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.NonSymmetryTaxLocationDao;
import com.capspay.dto.system.NonSymmetryTaxLocationDto;
import com.capspay.model.system.NonSymmetryTaxLocation;

/**
 * @author apuppala
 *
 */
@Repository
public class NonSymmetryTaxLocationDaoImpl implements NonSymmetryTaxLocationDao {
	
	private static final Logger logger = LoggerFactory.getLogger(NonSymmetryTaxLocationDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * get all Non-Symmetry Tax Location list of system section(admin)
	 * 
	 * @return NonSymmetryTaxLocation
	 */
	@Override
	public List<NonSymmetryTaxLocationDto> getNonSymmetryTaxLocationList() {
		
		logger.info("NonSymmetryTaxLocationDaoImpl -> getNonSymmetryTaxLocationList");
		List<NonSymmetryTaxLocationDto> nonSymmetryTaxLocationDtoList = new ArrayList<NonSymmetryTaxLocationDto>(); 
		nonSymmetryTaxLocationDtoList = sessionTemplate.selectList("nonSymmetryTaxLocationSqlMap.getNonSymmetryTaxLocationList");
		return nonSymmetryTaxLocationDtoList;
	}
	
	/**
	 * For adding/Updating/Deleting Non-Symmetry Tax Location
	 * 
	 */
	@Override
	public NonSymmetryTaxLocation saveOrUpdateNonSymmetryTaxLocation(NonSymmetryTaxLocation nonSymmetryTaxLocation) {
		logger.info("NonSymmetryTaxLocationDaoImpl -> saveOrUpdateNonSymmetryTaxLocation");
		nonSymmetryTaxLocation = entityManager.merge(nonSymmetryTaxLocation);
		return nonSymmetryTaxLocation;
	}


	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
