package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.CostGroupDetailDao;
import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;
import com.capspay.model.setup.CostGroupOverHead;
import com.capspay.service.setup.CostGroupDetailService;

/**
 * @author jgosala
 *
 */
@Service(value = "costGroupDetailService")
@Transactional
public class CostGroupDetailServiceImpl implements CostGroupDetailService {

	private static final Logger logger = LoggerFactory.getLogger(CostGroupDetailServiceImpl.class);
	
	@Autowired
	CostGroupDetailDao costGroupDetailDao;
	
	@Override
	public List<CostGroupDetailDto> getCostGroupCostCodeList(Long costGroupId, String costCode, Long categoryTypeId) {
		List<CostGroupDetailDto> costGroupDetailList = costGroupDetailDao.getCostGroupDetailList(costGroupId, costCode, categoryTypeId);
		logger.info("CostGroupDetailServiceImpl -> getCostGroupDetailList");
		return costGroupDetailList;
	}
	
	@Override
	public List<CostGroupOverHeadDto> getCostGroupOverHeadList(Long costGroupId, Long eorId, Long categoryTypeId) {
		logger.info("CostGroupDetailServiceImpl -> getCostGroupOverHeadList");
		List<CostGroupOverHeadDto> costGroupOverHeadList = costGroupDetailDao.getCostGroupOverHeadList(costGroupId, eorId, categoryTypeId);
		return costGroupOverHeadList;
	}
	
	@Override
	public CostGroupOverHeadDto saveOrUpdateCostGroupOverHead(CostGroupOverHeadDto costGroupOverHeadDto) {
		CostGroupOverHead costGroupOverHead = new CostGroupOverHead();
		BeanUtils.copyProperties(costGroupOverHeadDto, costGroupOverHead);
		
		if (costGroupOverHead.getCostGroupOverheadTypeId() == null || costGroupOverHead.getCostGroupOverheadTypeId() <= 0) {
			costGroupOverHead.setCostGroupOverheadTypeId(null);
			costGroupOverHead.setUpdateCount(0);
		} else {
			costGroupOverHead.setUpdateCount(costGroupOverHeadDto.getUpdateCount() + 1);
		}
		costGroupOverHead.setUpdateDatetime(new Date());
		
		logger.info("CostGroupServiceImpl -> saveOrUpdateCostGroup");		
		costGroupOverHead = this.costGroupDetailDao.saveOrUpdateCostGroupOverHead(costGroupOverHead);		
		BeanUtils.copyProperties(costGroupOverHead, costGroupOverHeadDto);
		return costGroupOverHeadDto;
	}

	public void setCostGroupDetailDao(CostGroupDetailDao costGroupDetailDao) {
		this.costGroupDetailDao = costGroupDetailDao;
	}
}
