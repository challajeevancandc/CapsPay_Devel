package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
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

	@Override
	@Transactional(readOnly = true)
	public List<LookupDto> getAllLookupDetails() throws Exception {
		logger.info("LookupServiceImpl -> getAllLookupDetails");
		try {
			List<LookupDto> lookupList = lookupDao.getAllLookupDetails();
			return lookupList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public LookupDto addLookupForm(LookupDto lookupDto) throws Exception {
		logger.info("LookupServiceImpl -> saveOrUpdateLookupTable");
		try {
			Lookup lookup = new Lookup();
			if (lookupDto.getLookupId() != null && lookupDto.getLookupId() > 0) {
				lookup = getEntityById(Lookup.class, lookupDto.getLookupId());
				checkConcurrencyControl(lookup.getUpdateCount(), lookupDto.getUpdateCount());
			}
			BeanUtils.copyProperties(lookupDto, lookup);
			if (lookup.getLookupId() == null || lookup.getLookupId() <= 0) {
				lookup.setLookupId(null);
				lookup.setUpdateCount(0);
				lookup.setDeleted(0);
			} else {
				lookup.setUpdateCount(lookupDto.getUpdateCount() + 1);
			}
			lookup.setUpdateDatetime(new Date());
			lookup = this.lookupDao.addLookupForm(lookup);
			BeanUtils.copyProperties(lookup, lookupDto);
			return lookupDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	@Transactional(readOnly = true)
	public List<LookupComboDto> getLookupComboList(String lookupName) throws Exception {
		logger.info("LookupServiceImpl -> getLookupComboList");
		List<LookupComboDto> lookupComboList = new ArrayList<LookupComboDto>();
		try {
			lookupComboList = lookupDao.getLookupComboList(lookupName);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;

		}
		return lookupComboList;
	}

	public void setLookupDao(LookupDao lookupDao) {
		this.lookupDao = lookupDao;
	}

}
