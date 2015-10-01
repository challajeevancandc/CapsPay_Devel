package com.capspay.service.eor.impl;

import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.capspay.dao.eor.EorDao;
import com.capspay.dto.eor.EorDto;
import com.capspay.model.eor.Eor;
import com.capspay.service.eor.EorService;

/**
 * Eor service implementation
 * 
 * @author svangara
 * 
 */

@Service(value = "eorService")
@Transactional
public class EorServiceImpl implements EorService {

	private static final Logger logger = LoggerFactory.getLogger(EorServiceImpl.class);
	@Autowired
	EorDao eorDao;

	/**
	 * get all Eor values from database and assign it to list of
	 * Eor dtos.
	 */
	@Override
	public List<EorDto> getEorList() {
		logger.info("EorServiceImpl -> getEorList");
		List<EorDto> eorList = eorDao.getEorList();
		return eorList;
	}


	/**
	 * adding/updating setup Eor values to database.
	 */

	@Override
	public EorDto saveOrUpdateEor(EorDto eorDto) {
		logger.info("EorServiceImpl -> saveOrUpdateEor");
		Eor eor = new Eor();
		BeanUtils.copyProperties(eorDto, eor);
		if(eor.getEorId() <= 0){
			eor.setEorId(null);
		}
		eor = this.eorDao.saveOrUpdateEor(eor);
		BeanUtils.copyProperties(eor, eorDto);
		return eorDto;
	}

	
	
	@Override
	public List<Eor> getEorComboList(String filterParam) {
		List<Eor> eorList = eorDao.getEorComboList(filterParam);
		return eorList;
	}

	public void setEorDao(EorDao eorDao) {
		this.eorDao = eorDao;
	}

}
