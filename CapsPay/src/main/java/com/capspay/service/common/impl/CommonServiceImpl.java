package com.capspay.service.common.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.system.LookupDao;
import com.capspay.dto.system.LookupDto;
import com.capspay.model.system.Lookup;
import com.capspay.service.common.CommonService;

@Service(value = "commonService")
@Transactional
public class CommonServiceImpl implements CommonService {

	@Autowired
	LookupDao lookupDao;
	
	@Override
	public List<LookupDto> getComboList(String filterParam) {
		
		List<Lookup> contractsList = lookupDao.getComboValues(filterParam);
		List<LookupDto> result = new ArrayList<LookupDto>();
		for (Lookup lookup : contractsList) {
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
