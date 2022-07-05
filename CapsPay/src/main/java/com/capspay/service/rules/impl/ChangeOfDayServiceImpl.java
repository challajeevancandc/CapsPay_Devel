package com.capspay.service.rules.impl;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import com.capspay.dao.rules.ChangeOfDayDao;
import com.capspay.dto.combo.ChangeOfDayComboDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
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
				changeOfDayComboDto.setChangeOfDayRuleId(changeOfDay.getChangeOfDayRuleId());
				changeOfDayComboDto.setRuleName(changeOfDay.getRuleName());
				changeOfDayComboDto.setDescription(changeOfDay.getDescription());
				changeOfDayComboDtoList.add(changeOfDayComboDto);
			}
			return changeOfDayComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ChangeOfDayDto> getChangeOfDayList() throws Exception {
		logger.info("ChangeOfDayServiceImpl -> getChangeOfDayList");
		try {
			return changeOfDayDao.getChangeOfDayList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<RulesEffectiveDateComboDto> getChangeOfDayEffectiveDateList(Integer changeOfDayRuleId) throws Exception {
		logger.info("ChangeOfDayServiceImpl -> getChangeOfDayEffectiveDateList");
		try {
			return changeOfDayDao.getChangeOfDayEffectiveDateList(changeOfDayRuleId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public List<ChangeOfDayRuleDetailDto> getChangeOfDayRuleDetailList(Integer changeOfDayRuleId, String effectiveDate) throws Exception {
		logger.info("ChangeOfDayServiceImpl -> getChangeOfDayList");
		try {
			String dbEffectiveDate = null;
			Date newDate = new Date();
			if (!StringUtils.isEmpty(effectiveDate)) {
				dbEffectiveDate = effectiveDate;
			} else {
				dbEffectiveDate = new SimpleDateFormat("yyyy-MM-dd").format(newDate);
			}
			return changeOfDayDao.getChangeOfDayRulesDetails(changeOfDayRuleId, dbEffectiveDate);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

	}

	@Override
	public ChangeOfDayDto saveOrUpdateChangeOfDay(ChangeOfDayDto changeOfDayDto) throws Exception {
		logger.info("RestViolationRulesServiceImpl -> saveOrUpdatRestViolationRule");
		try {
			ChangeOfDay changeOfDayRule = new ChangeOfDay();
			if (changeOfDayDto.getChangeOfDayRuleId() != null && changeOfDayDto.getChangeOfDayRuleId() > 0) {
				changeOfDayRule = (ChangeOfDay) getEntityById( ChangeOfDay.class, changeOfDayDto.getChangeOfDayRuleId());
				checkConcurrencyControl(changeOfDayRule.getUpdateCount(), changeOfDayDto.getUpdateCount());
			}
			BeanUtils.copyProperties(changeOfDayDto, changeOfDayRule);
			if (changeOfDayRule.getChangeOfDayRuleId() == null || changeOfDayRule.getChangeOfDayRuleId() <= 0) {
				changeOfDayRule.setChangeOfDayRuleId(null);
				changeOfDayRule.setUpdateCount(0);
			} else {
				changeOfDayRule .setUpdateCount(changeOfDayDto.getUpdateCount() + 1);
			}
			changeOfDayRule.setUpdateDatetime(new Date());
			changeOfDayRule = changeOfDayDao.saveOrUpdateChangeOfDay(changeOfDayRule);

			if (changeOfDayDto.getChangeOfDayRuleDetailDtoList() != null && !changeOfDayDto.getChangeOfDayRuleDetailDtoList().isEmpty()) {
				for (ChangeOfDayRuleDetailDto changeOfDayRuleDetailDto : changeOfDayDto.getChangeOfDayRuleDetailDtoList()) {
					ChangeOfDayRuleDetail changeOfDayRuleDetail = new ChangeOfDayRuleDetail();
					BeanUtils.copyProperties(changeOfDayRuleDetailDto, changeOfDayRuleDetail);
					if (changeOfDayRuleDetail.getChangeOfDayRuleDetailId() == null || changeOfDayRuleDetail.getChangeOfDayRuleDetailId() <= 0) {
						changeOfDayRuleDetail.setChangeOfDayRuleDetailId(null);
					}
					changeOfDayRuleDetail.setChangeOfDayRuleId(changeOfDayRule.getChangeOfDayRuleId());
					changeOfDayRuleDetail.setDeleted(changeOfDayRule.getDeleted());
					changeOfDayRuleDetail = changeOfDayDao.saveOrUpdateChangeOfDayRuleDetail(changeOfDayRuleDetail);
				}
			}
			BeanUtils.copyProperties(changeOfDayRule, changeOfDayDto);
			return changeOfDayDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public void setChangeOfDayDao(ChangeOfDayDao changeOfDayDao) {
		this.changeOfDayDao = changeOfDayDao;
	}


}
