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
import com.capspay.dto.setup.CostCodeDto;
import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;
import com.capspay.model.setup.CostCode;
import com.capspay.model.setup.CostGroupDetail;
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
	public List<CostGroupDetailDto> getCostGroupDetailList(Long eorId, Long costGroupId, String tk1Value, Long categoryTypeId, String tk2Value,
	String tk3Value, String tk4Value, String tk5Value) {
		logger.info("CostGroupDetailDaoImpl -> getCostGroupDetailList");
		List<CostGroupDetailDto> costGroupDetailList = new ArrayList<CostGroupDetailDto>();
		try {
			Map<String, Object> parameterMap = new HashMap<String, Object>();
			parameterMap.put("eorId", eorId);
			parameterMap.put("costGroupId", costGroupId);
			parameterMap.put("categoryTypeId", categoryTypeId);
			parameterMap.put("tk1Value", tk1Value);
			parameterMap.put("tk2Value", tk2Value);
			parameterMap.put("tk3Value", tk3Value);
			parameterMap.put("tk4Value", tk4Value);
			parameterMap.put("tk5Value", tk5Value);
			
			costGroupDetailList = sessionTemplate.selectList("costGroupDetailSqlMap.getCostGroupDetailList", parameterMap);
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
	
	@Override
	public CostGroupDetail saveOrUpdateCostGroupDetail(CostGroupDetail CostGroupDetail) {
		logger.info("CostGroupDetailDaoImpl -> saveOrUpdateCostGroupDetail");
		try {
			CostGroupDetail = entityManager.merge(CostGroupDetail);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return CostGroupDetail;
	}
	
	@Override
	public Long checkCostGroupDetailAlternateKey(Long costCodeId, Long costGroupId) {
		logger.info( "CostGroupDetailDaoImpl -> checkCostGroupDetailAlternateKey");
		Long dupCount = 0L;
		try {
			Map<String, Object> parameterMap = new HashMap<String, Object>();
			parameterMap.put("costGroupId", costGroupId);
			parameterMap.put("costCodeId", costCodeId);
			dupCount = sessionTemplate.selectOne("costGroupDetailSqlMap.checkCostGroupDetailAlternateKey");
			if(dupCount != null)
				dupCount = dupCount.longValue();
			
		} catch (Exception e) {
			e.printStackTrace();
		}
		return dupCount;
	}
	
	@Override
	public CostCodeDto checkCostCodeId(Long eorId, String tk1Value, String accountType) {
		logger.info( "CostGroupDetailDaoImpl -> checkCostCodeId");
//		List<CostCodeDto> costCodeList = new ArrayList<CostCodeDto>();
		CostCodeDto costCodeList = new CostCodeDto();
		try {
			Map<String, Object> parameterMap = new HashMap<String, Object>();
			parameterMap.put("eorId", eorId);
			parameterMap.put("tk1Value", tk1Value);
			parameterMap.put("accountType", accountType);
			costCodeList = sessionTemplate.selectOne("costGroupDetailSqlMap.checkCostCodeId");
//			if(costCodeId != null)
//				costCodeId = costCodeId.longValue();
			
		} catch (Exception e) {
			e.printStackTrace();
		}
		return costCodeList;
	}
	
	/**
	 *Saving CostCode
	 */
	@Override
	public CostCode saveOrUpdateCostCode(CostCode costCode) {
		logger.info( "CostGroupDetailDaoImpl -> saveOrUpdateCostCode");
		try {
			costCode = entityManager.merge(costCode);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return costCode;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
