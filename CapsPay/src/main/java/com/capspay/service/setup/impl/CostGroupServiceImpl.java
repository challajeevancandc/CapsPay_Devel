package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.CostGroupDao;
import com.capspay.dto.combo.CostGroupComboDto;
import com.capspay.dto.setup.CostGroupDto;
import com.capspay.model.setup.CostGroup;
import com.capspay.service.setup.CostGroupService;

/**
 * This service class performs CRUD operation for the cc_cost_group(setup
 * CostGroup) table
 * 
 * @author svangara
 * 
 */
@Service(value = "costGroupService")
@Transactional
public class CostGroupServiceImpl implements CostGroupService {
	private static final Logger logger = LoggerFactory
			.getLogger(CostGroupServiceImpl.class);

	@Autowired
	CostGroupDao costGroupDao;

	/**
	 * get all CostGroup values from database and assign it to list of CostGroup
	 * dtos.
	 */
	@Override
	public List<CostGroupDto> getCostGroupList(Long eorId) {
		List<CostGroup> costGroupList = costGroupDao.getCostGroupList(eorId);
		logger.info("CostGroupServiceImpl -> getCostGroupList");
		List<CostGroupDto> result = new ArrayList<CostGroupDto>();
		for (CostGroup costGroup : costGroupList) {
			CostGroupDto costGroupDto = new CostGroupDto();
			BeanUtils.copyProperties(costGroup, costGroupDto);
			result.add(costGroupDto);
		}
		return result;
	}

	/**
	 * adding/updating setup costGroup values to database.
	 */

	@Override
	public CostGroupDto saveOrUpdateCostGroup(CostGroupDto costGroupDto) {
		CostGroup costGroup = new CostGroup();
		BeanUtils.copyProperties(costGroupDto, costGroup);
		if (costGroup.getCostGroupId() <= 0) {
			costGroup.setCostGroupId(null);
		}
		costGroup = this.costGroupDao.saveOrUpdateCostGroup(costGroup);
		logger.info("CostGroupServiceImpl -> saveOrUpdateCostGroup");
		BeanUtils.copyProperties(costGroup, costGroupDto);
		return costGroupDto;
	}

	/**
	 * to get the all CostGroup combo list based on eorid
	 * 
	 * @author svangara
	 */

	@Override
	public List<CostGroupComboDto> getCostGroupComboList(Long eorId,
			String filterParam) {
		List<CostGroup> costGroupList = costGroupDao.getCostGroupComboList(
				eorId, filterParam);
		logger.info("CostGroupServiceImpl -> getCostGroupComboList");
		List<CostGroupComboDto> costGroupComboDtoList = new ArrayList<CostGroupComboDto>();
		for (CostGroup costGroup : costGroupList) {
			CostGroupComboDto costGroupComboDto = new CostGroupComboDto();
			costGroupComboDto.setCostGroupid(costGroup.getCostGroupId());
			costGroupComboDto.setCostGroup(costGroup.getCostGroup());
			costGroupComboDto.setDescription(costGroup.getDescription());
			costGroupComboDto.setAcctType(costGroup.getAccountType());
			costGroupComboDtoList.add(costGroupComboDto);
		}
		return costGroupComboDtoList;
	}

	public void setCostGroupDao(CostGroupDao costGroupDao) {
		this.costGroupDao = costGroupDao;
	}

}
