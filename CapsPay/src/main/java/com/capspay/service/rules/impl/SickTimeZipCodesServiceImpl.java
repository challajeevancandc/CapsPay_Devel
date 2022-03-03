package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.rules.SickTimeAccrualRulesDao;
import com.capspay.dao.rules.SickTimeZipCodesDao;
import com.capspay.dto.rules.SickTimeZipCodesDto;
import com.capspay.model.rules.SickTimeZipCodes;
import com.capspay.service.rules.SickTimeZipCodesService;

/**
 * This service class performs CRUD operation for the
 * 
 * 
 */

@Service(value = "sickTimeZipCodesService")
@Transactional
public class SickTimeZipCodesServiceImpl implements SickTimeZipCodesService {

	private static final Logger logger = LoggerFactory.getLogger(SickTimeZipCodesServiceImpl.class);

	@Autowired
	SickTimeZipCodesDao  sickTimeZipCodesDao;
	
	@Autowired
	SickTimeAccrualRulesDao sickTimeAccrualRulesDao;


	@Override
	public List<SickTimeZipCodesDto> getSickTimeZipCodesList(Integer sickRuleId) throws Exception {
		logger.info("Entry into getSickTimeAccrualRulesList method sickRuleId : " + sickRuleId);
		return sickTimeZipCodesDao.getSickTimeZipCodesList(sickRuleId);
	}

	@Override
	public SickTimeZipCodesDto saveOrUpdateSickTimeZipCodes(SickTimeZipCodesDto sickTimeZipCodesDto) throws Exception {
		SickTimeZipCodes sickTimeZipCodes = new SickTimeZipCodes();
		BeanUtils.copyProperties(sickTimeZipCodesDto, sickTimeZipCodes);
		List<String> sickTimeZipCodesDtos = null;
		if(sickTimeZipCodesDto.getSickTimeZipCodeId() != null) {
			sickTimeZipCodesDtos = sickTimeZipCodesDao.validateSickTimeZipCodeFromToWithId(sickTimeZipCodesDto);
		} else {
			sickTimeZipCodesDtos = sickTimeZipCodesDao.validateSickTimeZipCodeFromTo(sickTimeZipCodesDto);
		}
		
		if( sickTimeZipCodesDto.getDeleted() == 1) {
			Integer data = sickTimeZipCodesDao.validateZipCodeUsingOrNot(sickTimeZipCodesDto);
			if(data != null && data.intValue() > 0) {
				throw new Exception("ZipCode can not be deleted because Sick Time Rule is in use");
			}
		}
		
		if(sickTimeZipCodesDtos != null && !sickTimeZipCodesDtos.isEmpty()  && sickTimeZipCodesDto.getDeleted() != 1) {
			throw new Exception("ZipCode range already exist in " + sickTimeZipCodesDtos.get(0));
		}
		if (sickTimeZipCodes.getSickTimeZipCodeId() == null || sickTimeZipCodes.getSickTimeZipCodeId() < 1) {
			sickTimeZipCodes.setSickTimeZipCodeId(null);
			sickTimeZipCodes.setUpdateCount(0);
		} else {
			sickTimeZipCodes.setUpdateCount(sickTimeZipCodes.getUpdateCount() == null ?0:sickTimeZipCodes.getUpdateCount() + 1);
		}
		sickTimeZipCodes.setUpdateDatetime(new Date());
		if(sickTimeZipCodes.getDeleted() == null) {
			sickTimeZipCodes.setDeleted(0);
		}
		sickTimeZipCodes =  sickTimeZipCodesDao.saveOrUpdateSickTimeZipCodes(sickTimeZipCodes);
		BeanUtils.copyProperties(sickTimeZipCodes, sickTimeZipCodesDto);
		return sickTimeZipCodesDto;
	}	

	

	@Override
	public void bulkInsertZipCodes(List<SickTimeZipCodesDto> sickTimeZipCodesDtos, Integer sickRuleId) throws Exception {
		logger.info("Entry into bulkInsertZipCodes method ");
		
		List<String> duplicateList = new ArrayList<String>();
		boolean existingZipCode = false;
		for (SickTimeZipCodesDto sickTimeZipCodesDto : sickTimeZipCodesDtos) {
			String key = sickTimeZipCodesDto.getZipCodeFrom() + "#" + sickTimeZipCodesDto.getZipCodeTo();
			if(!duplicateList.contains(key)) {
				List<String> inUse = null;
				//System.out.println("Zip code id  " + sickTimeZipCodesDto.getSickTimeZipCodeId());
				if(sickTimeZipCodesDto.getSickTimeZipCodeId() != null) {
				 inUse = sickTimeZipCodesDao.validateSickTimeZipCodeFromToWithId(sickTimeZipCodesDto);
				} else {
					 inUse = sickTimeZipCodesDao.validateSickTimeZipCodeFromTo(sickTimeZipCodesDto);
				}
				if(inUse == null || inUse.isEmpty()) {
					sickTimeZipCodesDao.saveOrUpdateSickTimeZipCodes(this.prepareSickTimeZipCodesDto(sickTimeZipCodesDto));
				}
				duplicateList.add(key);
			} else {
				existingZipCode = true;
			}
		}
		
//		if(existingZipCode) {
//			throw new Exception("Some ZipCode range already exist in System");
//		}
		
	} 

	private SickTimeZipCodes prepareSickTimeZipCodesDto(SickTimeZipCodesDto sickTimeZipCodesDto ) {
		SickTimeZipCodes sickTimeZipCodes  = new SickTimeZipCodes();
		BeanUtils.copyProperties(sickTimeZipCodesDto, sickTimeZipCodes);
		
		if (sickTimeZipCodes.getSickTimeZipCodeId() == null || sickTimeZipCodes.getSickTimeZipCodeId() < 1) {
			sickTimeZipCodes.setSickTimeZipCodeId(null);
			sickTimeZipCodes.setUpdateCount(0);
		} else {
			sickTimeZipCodes.setUpdateCount(sickTimeZipCodes.getUpdateCount() == null ?0:sickTimeZipCodes.getUpdateCount() + 1);
		}
		sickTimeZipCodes.setUpdateDatetime(new Date());
		if(sickTimeZipCodes.getDeleted() == null) {
			sickTimeZipCodes.setDeleted(0);
		}
		return sickTimeZipCodes;
	}
}
