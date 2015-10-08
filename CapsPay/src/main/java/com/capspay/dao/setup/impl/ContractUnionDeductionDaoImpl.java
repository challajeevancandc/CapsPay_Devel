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

import com.capspay.dao.setup.ContractUnionDeductionDao;
import com.capspay.dto.setup.ContractUnionDeductionDto;
import com.capspay.model.setup.ContractUnionDeduction;

@Repository
public class ContractUnionDeductionDaoImpl implements ContractUnionDeductionDao {
private static final Logger logger = LoggerFactory.getLogger(ContractUnionDeductionDaoImpl.class);
	
	@PersistenceContext	
	EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	/**
	 * to get the all Contract Union Deduction list by contractUnionId
	 * 
	 * @author svangara
	 */

	@Override
	public List<ContractUnionDeductionDto> getContractUnionDeductionList(Long contractUnionId) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> getContractUnionDeductionList");
		List<ContractUnionDeductionDto> contractUnionDeductionDtoList = new ArrayList<ContractUnionDeductionDto>();
		try {
			contractUnionDeductionDtoList = sessionTemplate.selectList("contractUnionDeductionSqlMap.getContractUnionDeductionList", contractUnionId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionDeductionDtoList;
	}
	
	/**
	 * adding /deleting/updating contarct union deduction
	 */
	
	@Override
	public ContractUnionDeduction saveOrUpdateContractUnionDeduction(ContractUnionDeduction contractUnionDeduction) {
		logger.info("ContractUnionScheduleOccupationDaoImpl -> saveOrUpdateContractUnionDeduction");
		try {
			contractUnionDeduction = entityManager.merge(contractUnionDeduction);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractUnionDeduction;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
