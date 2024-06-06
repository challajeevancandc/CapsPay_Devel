package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractUnionScheduleOccupationScaleDao;
import com.capspay.dto.setup.ContractUnionScheduleOccupationScaleDto;
import com.capspay.dto.setup.UnionOccupationDetailsComboDto;
import com.capspay.model.setup.ContractUnionScheduleOccupationScale;
import com.google.gson.Gson;

/**
 * 
 * @author svangara
 * 
 */
@Repository
public class ContractUnionScheduleOccupationScaleDaoImpl implements ContractUnionScheduleOccupationScaleDao {

	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationScaleDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Autowired
	private SqlSessionTemplate rptSessionTemplate;
	
	@Autowired
	private SqlSessionTemplate externalRSessionTemplate;


	@Override
	@SuppressWarnings("unchecked")
	public List<ContractUnionScheduleOccupationScale> getContractUnionScheduleOccupationScaleList(Integer contractUnionScheduleOccupationId) {
		logger.info("ContractUnionScheduleOccupationScaleDaoImpl -> getContractUnionScheduleOccupationScaleList");
		List<ContractUnionScheduleOccupationScale> occupationScaleList = new ArrayList<ContractUnionScheduleOccupationScale>();
		Query resultQuery = entityManager.createNamedQuery(ContractUnionScheduleOccupationScale.GET_CONTRACT_UNION_SCHEDULE_OCCUPATION_SCALE_LIST);
		resultQuery.setParameter("contractUnionScheduleOccupationId", contractUnionScheduleOccupationId);
		occupationScaleList = resultQuery.getResultList();
		return occupationScaleList;
	}

	@Override
	public ContractUnionScheduleOccupationScale saveOrUpdateContractUnionScheduleOccupationScale(ContractUnionScheduleOccupationScale occupationScale) {
		logger.info("ContractUnionScheduleOccupationScaleDaoImpl -> saveOrUpdateContractUnionScheduleOccupationScale");
		occupationScale = entityManager.merge(occupationScale);
		return occupationScale;
	}
	
	@Override
	public List<ContractUnionScheduleOccupationScaleDto> getContractScheduleRateByContractId(Integer contractId) {
		return sessionTemplate.selectList("contractSqlMap.getContractScheduleRateByContractId", contractId);
	}
	
	@Override
	public List<Map<String, Object>> getScaleRatebyDates(UnionOccupationDetailsComboDto unionOccupationDetailsComboDto) throws Exception{
		String workDateJson = new Gson().toJson(unionOccupationDetailsComboDto.getWorkDates());
		Map<String, Object> params = new HashMap<String, Object>();
		List<Map<String, Object>> response = new ArrayList<Map<String, Object>>();
		params.put("unionLocalId", unionOccupationDetailsComboDto.getUnionLocalId());
		params.put("projectId", unionOccupationDetailsComboDto.getProjectId());
		params.put("occupationCode", unionOccupationDetailsComboDto.getOccupationCode());
		params.put("workDates", workDateJson);
		params.put("contractId", unionOccupationDetailsComboDto.getContractId());
		params.put("scheduleId", unionOccupationDetailsComboDto.getScheduleId());
		response = externalRSessionTemplate.selectList("contractSqlMap.getScaleRatebyDates", params);
		return response;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
