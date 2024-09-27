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
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.CostGroupDetailDao;
import com.capspay.dto.setup.CostCodeDto;
import com.capspay.dto.setup.CostCodeExportDataVO;
import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;
import com.capspay.dto.setup.OverheadCategoryTypesVO;
import com.capspay.dto.setup.OverheadExportDataVO;
import com.capspay.model.setup.CostCode;
import com.capspay.model.setup.CostGroupDetail;
import com.capspay.model.setup.CostGroupOverHead;

/**
 * @author jgosala
 * 
 */
@Repository
@Transactional
public class CostGroupDetailDaoImpl implements CostGroupDetailDao {
	private static final Logger logger = LoggerFactory.getLogger(CostGroupDetailDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<CostGroupDetailDto> getCostGroupDetailList(Integer eorId, Integer costGroupId, String tk1Value, Integer categoryTypeId, String tk2Value, String tk3Value, String tk4Value, String tk5Value) {
		logger.info("CostGroupDetailDaoImpl -> getCostGroupDetailList");
		List<CostGroupDetailDto> costGroupDetailList = new ArrayList<CostGroupDetailDto>();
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
		return costGroupDetailList;
	}

	@Override
	public List<CostGroupOverHeadDto> getCostGroupOverHeadList(Integer costGroupId, Integer eorId, Integer categoryTypeId) {
		logger.info("CostGroupDetailDaoImpl -> getCostGroupOverHeadList");
		List<CostGroupOverHeadDto> costGroupOverHeadList = new ArrayList<CostGroupOverHeadDto>();
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("eorId", eorId);
		parameterMap.put("costGroupId", costGroupId);
		parameterMap.put("categoryTypeId", categoryTypeId);
		costGroupOverHeadList = sessionTemplate.selectList("costGroupDetailSqlMap.getCostGroupOverHeadList", parameterMap);
		return costGroupOverHeadList;
	}

	@Override
	public CostGroupOverHead saveOrUpdateCostGroupOverHead(CostGroupOverHead costGroupOverHead) {
		logger.info("CostGroupDetailDaoImpl -> saveOrUpdateCostGroupOverHead");
		costGroupOverHead = entityManager.merge(costGroupOverHead);
		return costGroupOverHead;
	}

	@Override
	public CostGroupDetail saveOrUpdateCostGroupDetail(CostGroupDetail CostGroupDetail) {
		logger.info("CostGroupDetailDaoImpl -> saveOrUpdateCostGroupDetail");
		try {
		CostGroupDetail = entityManager.merge(CostGroupDetail);
		}catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return CostGroupDetail;
	}

	@Override
	public Integer checkCostGroupDetailAlternateKey(Integer costCodeId, Integer costGroupId) {
		logger.info("CostGroupDetailDaoImpl -> checkCostGroupDetailAlternateKey");
		Integer dupCount = 0;
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("costGroupId", costGroupId);
		parameterMap.put("costCodeId", costCodeId);
		dupCount = sessionTemplate.selectOne("costGroupDetailSqlMap.checkCostGroupDetailAlternateKey", parameterMap);
		/*if (dupCount != null)
			dupCount = dupCount.longValue();*/
		return dupCount;
	}

	@Override
	public CostCodeDto checkCostCodeId(Integer eorId, String tk1Value, String accountType) {
		logger.info("CostGroupDetailDaoImpl -> checkCostCodeId");
		CostCodeDto costCodeList = new CostCodeDto();
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("eorId", eorId);
		parameterMap.put("tk1Value", tk1Value);
		parameterMap.put("accountType", accountType);
		costCodeList = sessionTemplate.selectOne("costGroupDetailSqlMap.checkCostCodeId", parameterMap);
		return costCodeList;
	}

	@Override
	public CostCode saveOrUpdateCostCode(CostCode costCode) {
		logger.info("CostGroupDetailDaoImpl -> saveOrUpdateCostCode");
		try {
		costCode = entityManager.merge(costCode);
		}catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return costCode;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public List<CostCodeExportDataVO> getCostGroupCostCodeExportData(Integer eorId, Integer costGroupId, String tk1Value,
			Integer categoryTypeId) throws Exception {
		List<CostCodeExportDataVO> costGroupDetailList = new ArrayList<CostCodeExportDataVO>();
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		if(tk1Value.isEmpty() || "".equalsIgnoreCase(tk1Value)) {
			tk1Value = null;
		}
		parameterMap.put("eorId", eorId);
		parameterMap.put("costGroupId", costGroupId);
		parameterMap.put("categoryTypeId", categoryTypeId);
		parameterMap.put("tk1Value", tk1Value);
		System.out.println(parameterMap);
		costGroupDetailList = sessionTemplate.selectList("costGroupDetailSqlMap.getExportData", parameterMap);
		return costGroupDetailList;
	}
	
	@Override
	public Map<String, Integer> getOverheadTypeData(Integer eorId) throws Exception {
		Map<String, Integer> result = new HashMap<String, Integer>();
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("eorId", eorId);
		List<OverheadCategoryTypesVO> costGroupDetailList = sessionTemplate.selectList("costGroupDetailSqlMap.getOverheadTypeData", parameterMap);
		for(OverheadCategoryTypesVO obj : costGroupDetailList) {
			result.put(obj.getCategoryType(), obj.getCategoryTypeId());
		}
		return result;
	}

	@Override
	public List<OverheadExportDataVO> getOverheadExportData(Integer eorId, Integer costGroupId, String tk1Value,
			Integer categoryTypeId) throws Exception {
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		if(tk1Value.isEmpty() || "".equalsIgnoreCase(tk1Value)) {
			tk1Value = null;
		}
		parameterMap.put("eorId", eorId);
		parameterMap.put("costGroupId", costGroupId);
		parameterMap.put("categoryTypeId", categoryTypeId);
		parameterMap.put("tk1Value", tk1Value);
		List<OverheadExportDataVO> costGroupDetailList = sessionTemplate.selectList("costGroupDetailSqlMap.getOverheadExportData", parameterMap);
		return costGroupDetailList;
	}
	@Override
	public void deleteCostGroupDetails(List<CostGroupDetailDto> costGroupDetailDto) {		
		logger.info("CostGroupDetailDaoImpl -> deleteCostGroupDetails");
		sessionTemplate.update("costGroupDetailSqlMap.deleteCostGroupDetails", costGroupDetailDto);
	}
	@Override
	public void deleteCostGroupOverheadType(List<CostGroupOverHeadDto> costGroupOverHeadDto) {		
		logger.info("CostGroupDetailDaoImpl -> deleteCostGroupOverheadType");
		sessionTemplate.update("costGroupDetailSqlMap.deleteCostGroupOverheadType", costGroupOverHeadDto);
	}
}
