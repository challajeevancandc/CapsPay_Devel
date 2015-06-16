package com.capspay.service.system.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.LookupDao;
import com.capspay.dto.system.LookupDto;
import com.capspay.model.setup.Contract;
import com.capspay.model.system.Lookup;
import com.capspay.service.system.LookupService;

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
	
	
	/**
	 * adding lookup values to database.
	 */
	@Override
	public LookupDto addLookupForm(LookupDto lookupDto)
	{
		//lookupDto.setDeleted(0);
		/*int updateCount=0;
		updateCount=(lookupDto.getId() != null)?(lookupDto.getUpdateCount()+1):0;
		lookupDto.setUpdateCount(updateCount);*/
		lookupDto.setUpdateUser(8264L);
		/*Date today = new Date();
		lookupDto.setUpdateDateTime(today);*/
		Lookup lookup = new Lookup();
		BeanUtils.copyProperties(lookupDto, lookup);
		lookup=this.lookupDao.addLookupForm(lookup);
		BeanUtils.copyProperties(lookup, lookupDto);
		return lookupDto;		
	}
	
	public void setLookupDao(LookupDao lookupDao) {
		this.lookupDao = lookupDao;
	}

}
