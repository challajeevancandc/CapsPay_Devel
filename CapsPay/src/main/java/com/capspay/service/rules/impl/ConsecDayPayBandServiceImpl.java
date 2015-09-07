package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.rules.ConsecDayPayBandDao;
import com.capspay.dto.combo.ConsecDayPayBandComboDto;
import com.capspay.model.rules.ConsecDayPayBand;
import com.capspay.service.rules.ConsecDayPayBandService;

/**
 * This service class performs CRUD operation for the
 * hg_consec_day_pay_band(ConsecDayPayBand) table
 * 
 * @author svangara
 * 
 */

@Service(value = "consecDayPayBandService")
@Transactional
public class ConsecDayPayBandServiceImpl implements ConsecDayPayBandService {
	private static final Logger logger = LoggerFactory
			.getLogger(ConsecDayPayBandServiceImpl.class);

	@Autowired
	ConsecDayPayBandDao consecDayPayBandDao;

	/**
	 * To get the ConsecDayPayBand list for ConsecDay Rule combo in Rules -
	 * ConsecDayPayBand
	 */

	@Override
	public List<ConsecDayPayBandComboDto> getConsecDayPayBandComboList() {
		logger.info("ConsecDayPayBandServiceImpl -> getConsecDayPayBandComboList");
		List<ConsecDayPayBand> consecDayPayBandArray = this.consecDayPayBandDao
				.getConsecDayPayBandComboList();
		List<ConsecDayPayBandComboDto> consecDayPayBandComboDtoList = new ArrayList<ConsecDayPayBandComboDto>();
		for (ConsecDayPayBand consecDayPayBand : consecDayPayBandArray) {
			ConsecDayPayBandComboDto consecDayPayBandComboDto = new ConsecDayPayBandComboDto();
			consecDayPayBandComboDto.setId(consecDayPayBand.getId());
			consecDayPayBandComboDto.setPayBandName(consecDayPayBand.getPayBandName());
			consecDayPayBandComboDto.setDescription(consecDayPayBand.getDescription());
			consecDayPayBandComboDtoList.add(consecDayPayBandComboDto);
		}
		return consecDayPayBandComboDtoList;

	}

	public void setConsecDayPayBandDao(ConsecDayPayBandDao consecDayPayBandDao) {
		this.consecDayPayBandDao = consecDayPayBandDao;
	}

}
