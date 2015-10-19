package com.capspay.service.rules.impl;

import java.sql.Date;
import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.ChangeOfDayDao;
import com.capspay.dto.combo.ChangeOfDayComboDto;
import com.capspay.dto.rules.ChangeOfDayDto;
import com.capspay.dto.rules.ChangeOfDayRuleDetailDto;
import com.capspay.model.rules.ChangeOfDay;
import com.capspay.model.rules.ChangeOfDayRuleDetail;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.ChangeOfDayService;

/**
 * This service class performs CRUD operation for the
 * hg_change_of_day_rule(ChangeOfDay) table
 * 
 * @author svangara
 * 
 */

@Service(value = "changeOfDayService")
@Transactional
public class ChangeOfDayServiceImpl extends ConcurrencyControllServiceUtility implements ChangeOfDayService {
	private static final Logger logger = LoggerFactory.getLogger(ChangeOfDayServiceImpl.class);

	@Autowired
	ChangeOfDayDao changeOfDayDao;

	/**
	 * To get the ChangeOfDay list for ChangeOfDay Assignment combo in Rules -
	 * ChangeOfDay
	 */

	@Override
	public List<ChangeOfDayComboDto> getChangeOfDayComboList() throws Exception {
		logger.info("ChangeOfDayServiceImpl -> getChangeOfDayComboList");
		try {
			List<ChangeOfDay> changeOfDayArray = this.changeOfDayDao.getChangeOfDayComboList();
			List<ChangeOfDayComboDto> changeOfDayComboDtoList = new ArrayList<ChangeOfDayComboDto>();
			for (ChangeOfDay changeOfDay : changeOfDayArray) {
				ChangeOfDayComboDto changeOfDayComboDto = new ChangeOfDayComboDto();
				changeOfDayComboDto.setChangeOfDayId(changeOfDay.getChangeOfDayId());
				changeOfDayComboDto.setRuleName(changeOfDay.getRuleName());
				changeOfDayComboDto.setDescription(changeOfDay.getDescription());
				changeOfDayComboDtoList.add(changeOfDayComboDto);
			}
			return changeOfDayComboDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}

	}

	@Override
	public List<ChangeOfDayDto> getChangeOfDayList() throws Exception {
		try {
			logger.info("ChangeOfDayServiceImpl -> getChangeOfDayList");
			List<ChangeOfDay> changeOfDayList = changeOfDayDao.getChangeOfDayList();
			List<ChangeOfDayDto> changeOfDayDtoList = new ArrayList<ChangeOfDayDto>();
			for (ChangeOfDay changeOfDay : changeOfDayList) {
				ChangeOfDayDto changeOfDayDto = new ChangeOfDayDto();
				BeanUtils.copyProperties(changeOfDay, changeOfDayDto);
				changeOfDayDtoList.add(changeOfDayDto);
			}
			return changeOfDayDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	
	public List<ChangeOfDayRuleDetailDto> getChangeOfDayRuleDetailList(Long changeOfDayId, Date effectiveDate) throws Exception {
		
		try {
			logger.info("ChangeOfDayServiceImpl -> getChangeOfDayList");
			List<ChangeOfDayRuleDetail> changeOfDayList = changeOfDayDao.getChangeOfDayRulesDetails(changeOfDayId, effectiveDate);
			List<ChangeOfDayRuleDetailDto> changeOfDayRuleDetailDtoList = new ArrayList<ChangeOfDayRuleDetailDto>();
			for (ChangeOfDayRuleDetail changeOfDayRuleDetail : changeOfDayList) {
				ChangeOfDayRuleDetailDto changeOfDayRuleDetailDto = new ChangeOfDayRuleDetailDto();
				BeanUtils.copyProperties(changeOfDayRuleDetail, changeOfDayRuleDetailDto);
				changeOfDayRuleDetailDtoList.add(changeOfDayRuleDetailDto);
			}
			return changeOfDayRuleDetailDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
		
	}

	@Override
	public ChangeOfDayDto saveOrUpdateChangeOfDay(ChangeOfDayDto changeOfDayDto) throws Exception {
		logger.info("RestViolationRulesServiceImpl -> saveOrUpdatRestViolationRule");
		
		ChangeOfDay changeOfDayRule = new ChangeOfDay();
		
		if (changeOfDayDto.getChangeOfDayId()!= null && changeOfDayDto.getChangeOfDayId() > 0) {
			changeOfDayRule = (ChangeOfDay) getEntityById(ChangeOfDay.class, changeOfDayDto.getChangeOfDayId());
			checkConcurrencyControl(changeOfDayRule.getUpdateCount(), changeOfDayDto.getUpdateCount());
		}
		
		BeanUtils.copyProperties(changeOfDayDto, changeOfDayRule);
		
		if (changeOfDayRule.getChangeOfDayId() == null || changeOfDayRule.getChangeOfDayId() <= 0) {
			changeOfDayRule.setChangeOfDayId(null);
			changeOfDayRule.setUpdateCount(0);
		} else {
			changeOfDayRule.setUpdateCount(changeOfDayDto.getUpdateCount() + 1);
		}
		
		changeOfDayRule.setUpdateDatetime(new Date(0));
		changeOfDayRule = changeOfDayDao.saveOrUpdateChangeOfDay(changeOfDayRule);
			
			if (changeOfDayDto.getChangeOfDayRuleDetailDtoList()!= null 
					&& !changeOfDayDto.getChangeOfDayRuleDetailDtoList().isEmpty()) {
				for (ChangeOfDayRuleDetailDto changeOfDayRuleDetailDto : changeOfDayDto.getChangeOfDayRuleDetailDtoList()){
					ChangeOfDayRuleDetail changeOfDayRuleDetail = new ChangeOfDayRuleDetail();
					
					BeanUtils.copyProperties(changeOfDayRuleDetailDto, changeOfDayRuleDetail);
					
					if (changeOfDayRuleDetail.getChangeOfDayRuleDetailId() == null || changeOfDayRuleDetail.getChangeOfDayRuleDetailId() <= 0) {
						changeOfDayRuleDetail.setChangeOfDayRuleDetailId(null);
					}
					
	
					changeOfDayRuleDetail.setDeleted(changeOfDayRule.getDeleted());
					changeOfDayRuleDetail = changeOfDayDao.saveOrUpdateChangeOfDayRuleDetail(changeOfDayRuleDetail);
				}
				
				
		}
		BeanUtils.copyProperties(changeOfDayRule, changeOfDayDto);
		return changeOfDayDto;
	}
	public void setChangeOfDayDao(ChangeOfDayDao changeOfDayDao) {
		this.changeOfDayDao = changeOfDayDao;
	}



}
