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

import com.capspay.dao.setup.CostGroupDetailDao;
import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;
import com.capspay.model.setup.CostGroupOverHead;

/**
 * @author jgosala
 *
 */
@Repository
public class CostGroupDetailDaoImpl implements CostGroupDetailDao {
	private static final Logger logger = LoggerFactory.getLogger(CostGroupDetailDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<CostGroupDetailDto> getCostGroupDetailList(Long costGroupId, String costCode, Long categoryTypeId) {
		logger.info("CostGroupDetailDaoImpl -> getCostGroupDetailList");
		List<CostGroupDetailDto> costGroupDetailList = new ArrayList<CostGroupDetailDto>();
		try {
			CostGroupDetailDto costGroupDetail = new CostGroupDetailDto();
			if(costGroupId != null && !costGroupId.equals(0))
			{
				costGroupDetail.setCostGroupId(costGroupId);
			}else{
				costGroupDetail.setCostGroupId(null);
			}
			if(costCode != null && !costCode.isEmpty()){
				costGroupDetail.setCostCode(costCode);
			}else{
				costGroupDetail.setCostCode(null);
			}
			if(categoryTypeId != null && !categoryTypeId.equals(0)){
				costGroupDetail.setCategoryTypeId(categoryTypeId);
			}else{
				costGroupDetail.setCategoryTypeId(null);
			}
			costGroupDetailList = sessionTemplate.selectList("costGroupDetailSqlMap.getCostGroupDetailList", costGroupDetail);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return costGroupDetailList;
	}

	@Override
	public List<CostGroupOverHeadDto> getCostGroupOverHeadList(Long costGroupId, Long eorId, Long categoryTypeId) {
		logger.info("CostGroupDetailDaoImpl -> getCostGroupOverHeadList");
		List<CostGroupOverHeadDto> costGroupOverHeadList = new ArrayList<CostGroupOverHeadDto>();
		try {
			Map<String, Object> parameterMap = new HashMap<String, Object>();
			parameterMap.put("eorId", eorId);
			parameterMap.put("costGroupId", costGroupId);
			parameterMap.put("categoryTypeId", categoryTypeId);
			
			costGroupOverHeadList = sessionTemplate.selectList("costGroupDetailSqlMap.getCostGroupOverHeadList", parameterMap);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return costGroupOverHeadList;
	}
	
	@Override
	public CostGroupOverHead saveOrUpdateCostGroupOverHead(CostGroupOverHead costGroupOverHead) {
		logger.info("CostGroupDetailDaoImpl -> saveOrUpdateCostGroupOverHead");
		try {
			costGroupOverHead = entityManager.merge(costGroupOverHead);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return costGroupOverHead;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
