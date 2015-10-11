package com.capspay.service.setup.impl;

import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.CostGroupDetailDao;
import com.capspay.dto.setup.CostGroupDetailDto;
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

	public void setCostGroupDetailDao(CostGroupDetailDao costGroupDetailDao) {
		this.costGroupDetailDao = costGroupDetailDao;
	}
}
