package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.WcGroupDao;
import com.capspay.dto.combo.WcGroupComboDto;
import com.capspay.dto.setup.WcGroupDto;
import com.capspay.model.setup.WcGroup;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.WcGroupService;

/**
 * 
 * @author svangara
 * 
 */
@Service(value = "wcGroupService")
@Transactional
public class WcGroupServiceImpl extends ConcurrencyControllServiceUtility implements WcGroupService {

	private static final Logger logger = LoggerFactory.getLogger(WcGroupServiceImpl.class);

	@Autowired
	WcGroupDao wcGroupDao;

	@Override
	public List<WcGroupDto> getWcGroupList() throws Exception {
		logger.info("WcGroupServiceImpl -> getWcGroupList");
		try {
			List<WcGroup> WcGroupList = wcGroupDao.getWcGroupList();
			List<WcGroupDto> result = new ArrayList<WcGroupDto>();
			for (WcGroup wcGroup : WcGroupList) {
				WcGroupDto wcGroupDto = new WcGroupDto();
				BeanUtils.copyProperties(wcGroup, wcGroupDto);
				result.add(wcGroupDto);
			}
			return result;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public WcGroupDto saveOrUpdateWcGroup(WcGroupDto wcGroupDto) throws Exception {
		logger.info("WcGroupServiceImpl -> saveOrUpdatewcGroup");
		try {
			WcGroup wcGroup = new WcGroup();
			//Concurrency Control
			if (wcGroupDto.getWcGroupId() != null && wcGroupDto.getWcGroupId() > 0) {
				wcGroup = getEntityById(WcGroup.class, wcGroupDto.getWcGroupId());
				checkConcurrencyControl(wcGroup.getUpdateCount(), wcGroupDto.getUpdateCount());
			}
			BeanUtils.copyProperties(wcGroupDto, wcGroup);
			
			//SAve/Update/Delete WC group 
			if (wcGroup.getWcGroupId() == null || wcGroup.getWcGroupId() < 1) {
				wcGroup.setWcGroupId(null);
				wcGroup.setUpdateCount(0);
			} else {
				wcGroup.setUpdateCount(wcGroupDto.getUpdateCount() + 1);
			}
			wcGroup.setUpdateDatetime(new Date());
			wcGroup = this.wcGroupDao.saveOrUpdateWcGroup(wcGroup);
			BeanUtils.copyProperties(wcGroup, wcGroupDto);
			return wcGroupDto;
		} catch (BeansException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<WcGroupComboDto> getWcGroupComboList() throws Exception {
		logger.info("WcGroupServiceImpl -> getWcGroupComboList");
		List<WcGroupComboDto> wcGroupComboList = new ArrayList<WcGroupComboDto>();
		try {
			wcGroupComboList = this.wcGroupDao.getWcGroupComboList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return wcGroupComboList;
	}

	public void setWcGroupDao(WcGroupDao wcGroupDao) {
		this.wcGroupDao = wcGroupDao;
	}

}
