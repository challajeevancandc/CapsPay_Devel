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

import com.capspay.dao.setup.ContractUnionScheduleOccupationDao;
import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;

/**
 * @author svangara
 *
 */
@Repository
public class ContractUnionScheduleOccupationDaoImpl implements ContractUnionScheduleOccupationDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationDaoImpl.class);
	
	@PersistenceContext	
	EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * to get the all Contract Union Schedule Occupation combo list by contractUnionSceduleId
	 * 
	 * @author svangara
	 */

	@Override
	public List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(Long contractUnionScheduleId) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> getContractUnionScheduleOccupationComboListByScheduleId");
		List<ContractUnionScheduleOccupationComboDto> contractUnionScheduleOccupationComboList = new ArrayList<ContractUnionScheduleOccupationComboDto>();
		try {
			contractUnionScheduleOccupationComboList = sessionTemplate.selectList("contractUnionSheduleOccupationSqlMap.getContractUnionScheduleOccupationComboListByScheduleId", contractUnionScheduleId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionScheduleOccupationComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
