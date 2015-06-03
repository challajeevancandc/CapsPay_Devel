package com.capspay.service.impl;

import java.util.ArrayList;
import java.util.List;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.LookupDao;
import com.capspay.dto.LookupDto;
import com.capspay.model.Lookup;
import com.capspay.service.LookupService;

/**
 * This service class performs CRUD operation for the SU_LOOKUP table
 * @author bpatil
 *
 */
@Service(value="lookupService")
@Transactional
public class LookupServiceImpl implements LookupService {

	@Autowired
	LookupDao lookupDao;
	
	/**
	 * get all lookup values from database and assign it to list of lookup dtos.
	 */
	@Override
	public List<LookupDto> getAllLookupDetails() {
		List<Lookup> lookupList = lookupDao.getAllLookupDetails();
		List<LookupDto> result = new ArrayList<LookupDto>();
		for (Lookup lookup : lookupList) {
			LookupDto lookupDto = new LookupDto();
			BeanUtils.copyProperties(lookup, lookupDto);
			result.add(lookupDto);
		}
		return result;
	}

	public void setLookupDao(LookupDao lookupDao) {
		this.lookupDao = lookupDao;
	}

}
