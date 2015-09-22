package com.capspay.service.rules.impl;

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
import com.capspay.model.rules.ChangeOfDay;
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
public class ChangeOfDayServiceImpl implements ChangeOfDayService {
	private static final Logger logger = LoggerFactory.getLogger(ChangeOfDayServiceImpl.class);

	@Autowired
	ChangeOfDayDao changeOfDayDao;

	/**
	 * To get the ChangeOfDay list for ChangeOfDay Assignment combo in Rules -
	 * ChangeOfDay
	 */

	@Override
	public List<ChangeOfDayComboDto> getChangeOfDayComboList() {
		logger.info("ChangeOfDayServiceImpl -> getChangeOfDayComboList");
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

	}

	public void setChangeOfDayDao(ChangeOfDayDao changeOfDayDao) {
		this.changeOfDayDao = changeOfDayDao;
	}

	@Override
	public List<ChangeOfDayDto> getChangeOfDayList() {
		List<ChangeOfDay> changeOfDayList = changeOfDayDao.getChangeOfDayList();
		logger.info("ChangeOfDayServiceImpl -> getChangeOfDayList");
		List<ChangeOfDayDto> changeOfDayDtoList = new ArrayList<ChangeOfDayDto>();
		for (ChangeOfDay changeOfDay : changeOfDayList) {
			ChangeOfDayDto changeOfDayDto = new ChangeOfDayDto();
			BeanUtils.copyProperties(changeOfDay, changeOfDayDto);
			changeOfDayDtoList.add(changeOfDayDto);
		}
		return changeOfDayDtoList;
	}

	@Override
	public ChangeOfDayDto saveOrUpdateChangeOfDay(ChangeOfDayDto changeOfDayDto) {
		ChangeOfDay changeOfDay = new ChangeOfDay();
		BeanUtils.copyProperties(changeOfDayDto, changeOfDay);
		if(changeOfDay.getChangeOfDayId() <= 0){
			changeOfDay.setChangeOfDayId(null);
		}
		changeOfDay = this.changeOfDayDao.saveOrUpdateChangeOfDay(changeOfDay);
		BeanUtils.copyProperties(changeOfDay, changeOfDayDto);
		return changeOfDayDto;
	}

}
