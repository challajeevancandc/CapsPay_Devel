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

import com.capspay.dao.setup.CostGroupDetailDao;
import com.capspay.dto.setup.CostGroupDetailDto;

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

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
