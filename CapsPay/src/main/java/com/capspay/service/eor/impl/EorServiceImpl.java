package com.capspay.service.eor.impl;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.EorDao;
import com.capspay.model.eor.Eor;
import com.capspay.service.eor.EorService;

/**
 * Eor service implementation
 * @author svangara
 *
 */

@Service(value = "eorService")
@Transactional
public class EorServiceImpl implements EorService {
	
	@Autowired
	EorDao eorDao;

	@Override
	public List<Eor> getEorComboList(String filterParam) {
		List<Eor> eorList = eorDao.getEorComboList(filterParam);
		return eorList;
	}
	
	public void setEorDao(EorDao eorDao) {
		this.eorDao = eorDao;
	}
	
	
}
