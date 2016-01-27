package com.capspay.service.timecard.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.DeductionDao;
import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.timecard.DeductionDto;
import com.capspay.service.timecard.DeductionService;

@Service(value = "deductionService")
@Transactional
public class DeductionServiceImpl implements DeductionService {
	
	private static final Logger logger = LoggerFactory.getLogger(DeductionServiceImpl.class);

	@Autowired
	private DeductionDao deductionDao;

	@Override
	public List<DeductionDto> getTimecardDeductionList(Long timecardHeaderId) throws Exception {
		logger.info("DeductionServiceImpl -> getTimecardDeductionList");
		List<DeductionDto> deductionDtoList = new ArrayList<DeductionDto>();
		try {
			deductionDtoList = deductionDao.getTimecardDeductionList(timecardHeaderId);		
			return deductionDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<DeductionTypeComboDto> getTimecardDeductionTypeComboList(String deductionTypeSearch, Integer isBillableDeduction) throws Exception {
		logger.info("DeductionServiceImpl -> getTimecardDeductionTypeComboList");
		List<DeductionTypeComboDto> deductionTypeDtoList = new ArrayList<DeductionTypeComboDto>();
		try {
			deductionTypeDtoList = deductionDao.getTimecardDeductionTypeComboList(deductionTypeSearch, isBillableDeduction);		
			return deductionTypeDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setDeductionDao(DeductionDao deductionDao) {
		this.deductionDao = deductionDao;
	}

	
}
