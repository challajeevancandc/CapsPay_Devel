package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.WcGroupDao;
import com.capspay.dto.combo.WcGroupComboDto;
import com.capspay.dto.setup.WcGroupDto;
import com.capspay.model.setup.WcGroup;
import com.capspay.service.setup.WcGroupService;

/**
 * This service class performs CRUD operation for the cf_wc_group(setup WcGroup)
 * table
 * 
 * @author svangara
 * 
 */
@Service(value = "wcGroupService")
@Transactional
public class WcGroupServiceImpl implements WcGroupService {
	
	private static final Logger logger = LoggerFactory.getLogger(WcGroupServiceImpl.class);

	@Autowired
	WcGroupDao wcGroupDao;

	/**
	 * get all WcGroup values from database and assign it to list of WcGroup
	 * dtos.
	 */
	@Override
	public List<WcGroupDto> getWcGroupList() {
		List<WcGroup> WcGroupList = wcGroupDao.getWcGroupList();
		logger.info("WcGroupServiceImpl -> getWcGroupList");
		List<WcGroupDto> result = new ArrayList<WcGroupDto>();
		for (WcGroup wcGroup : WcGroupList) {
			WcGroupDto wcGroupDto = new WcGroupDto();
			BeanUtils.copyProperties(wcGroup, wcGroupDto);
			result.add(wcGroupDto);
		}
		return result;
	}

	/**
	 * adding/updating setup WcGroup values to database.
	 */

	@Override
	public WcGroupDto saveOrUpdateWcGroup(WcGroupDto wcGroupDto) {
		WcGroup wcGroup = new WcGroup();
		BeanUtils.copyProperties(wcGroupDto, wcGroup);
		if (wcGroup.getWcGroupId() == null || wcGroup.getWcGroupId() < 1) {
			wcGroup.setWcGroupId(null);
			wcGroup.setUpdateCount(0);
		} else {
			wcGroup.setUpdateCount(wcGroupDto.getUpdateCount() + 1);
		}
		wcGroup.setUpdateDatetime(new Date());
		wcGroup = this.wcGroupDao.saveOrUpdateWcGroup(wcGroup);
		logger.info("WcGroupServiceImpl -> saveOrUpdatewcGroup");
		BeanUtils.copyProperties(wcGroup, wcGroupDto);
		return wcGroupDto;
	}

	/**
	 * to get the all WcGroup combo list
	 * 
	 * @author svangara
	 */

	@Override
	public List<WcGroupComboDto> getWcGroupComboList(String filterParam) {
		List<WcGroup> wcGroupList = wcGroupDao.getWcGroupComboList(filterParam);
		logger.info("WcGroupServiceImpl -> getWcGroupComboList");
		List<WcGroupComboDto> wcGroupComboDtoList = new ArrayList<WcGroupComboDto>();
		for (WcGroup wcGroup : wcGroupList) {
			WcGroupComboDto wcGroupComboDto = new WcGroupComboDto();
			wcGroupComboDto.setWcGroupId(wcGroup.getWcGroupId());
			wcGroupComboDto.setWcGroup(wcGroup.getWcGroup());
			wcGroupComboDto.setDescription(wcGroup.getDescription());
			wcGroupComboDto.setIsExcludeCorp(wcGroup.getIsExcludeCorp());
			wcGroupComboDtoList.add(wcGroupComboDto);
		}
		return wcGroupComboDtoList;
	}

	public void setWcGroupDao(WcGroupDao wcGroupDao) {
		this.wcGroupDao = wcGroupDao;
	}

}
