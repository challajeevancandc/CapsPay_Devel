package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.LookupDao;
import com.capspay.dto.combo.LookupComboDto;
import com.capspay.dto.system.LookupDto;
import com.capspay.model.system.Lookup;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.system.LookupService;

/**
 * This service class performs CRUD operation for the SU_LOOKUP table
 * 
 * @author svangara
 * 
 */
@Service(value = "lookupService")
@Transactional
public class LookupServiceImpl extends ConcurrencyControllServiceUtility implements LookupService {
	private static final Logger logger = LoggerFactory.getLogger(LookupServiceImpl.class);

	@Autowired
	LookupDao lookupDao;

	/**
	 * get all lookup values from database and assign it to list of lookup dtos.
	 */
	@Override
	public List<LookupDto> getAllLookupDetails() throws Exception {
		List<Lookup> lookupList = lookupDao.getAllLookupDetails();
		logger.info("LookupServiceImpl -> getAllLookupDetails");
		List<LookupDto> result = new ArrayList<LookupDto>();
		for (Lookup lookup : lookupList) {
			LookupDto lookupDto = new LookupDto();
			BeanUtils.copyProperties(lookup, lookupDto);
			result.add(lookupDto);
		}
		return result;
	}

	/**
	 * adding lookup values to database.
	 */
	@Override
	public LookupDto addLookupForm(LookupDto lookupDto) throws Exception {

		try {
			Lookup lookup = new Lookup();
			if (lookup.getLookupId() == null || lookup.getLookupId() <= 0) {
				lookup = (Lookup) getEntityById(Lookup.class, lookupDto.getLookupId());	
				checkConcurrencyControl(lookup.getUpdateCount(), lookupDto.getUpdateCount());
			}
			
			BeanUtils.copyProperties(lookupDto, lookup);
			
			if (lookup.getLookupId() == null || lookup.getLookupId() <= 0) {
				lookup.setLookupId(null);
				lookup.setUpdateCount(0);
			} else {
				 lookup.setUpdateCount(lookupDto.getUpdateCount() + 1);
			}
			
			lookup.setUpdateDatetime(new Date());
			lookup = this.lookupDao.addLookupForm(lookup);
			logger.info("LookupServiceImpl -> saveOrUpdateLookupTable");
			BeanUtils.copyProperties(lookup, lookupDto);
			return lookupDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	public List<LookupComboDto> getLookupComboList(String lookupName) throws Exception {

		List<Lookup> lookupList = lookupDao.getLookupComboList(lookupName);
		logger.info("LookupServiceImpl -> getLookupComboList");
		List<LookupComboDto> lookupComboDtoList = new ArrayList<LookupComboDto>();
		for (Lookup lookup : lookupList) {
			LookupComboDto lookupComboDto = new LookupComboDto();
			
			lookupComboDto.setLookupId(lookup.getLookupId());
			lookupComboDto.setLookupName(lookup.getLookupName());
			lookupComboDto.setValue(lookup.getValue());
			lookupComboDto.setDescription(lookup.getDescription());
			lookupComboDtoList.add(lookupComboDto);
		}
		return lookupComboDtoList;
	}

	public void setLookupDao(LookupDao lookupDao) {
		this.lookupDao = lookupDao;
	}

}
