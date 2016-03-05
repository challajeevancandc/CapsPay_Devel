package com.capspay.service.common;

import org.springframework.transaction.annotation.Transactional;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.utils.ApplicationConstants;

@Service(value = "concurrencyControllServiceUtility")
@Transactional
public class ConcurrencyControllServiceUtility  {

	@Autowired
	CommonDao commonDao;
	
	public <T>  T getEntityById(Class<T> entityName, final Integer id) throws Exception {		
		return commonDao.getEntityById(entityName, id);		
	}
	
	public <T>  T getEntityById(Class<T> entityName, final Long id) throws Exception {		
		return commonDao.getEntityById(entityName, id);		
	}
	
	public void checkConcurrencyControl(int dtoUpdateCount, int dbUpdateCount) throws Exception {
		if (dtoUpdateCount != dbUpdateCount) {
			throw new Exception(ApplicationConstants.CONCURRENCY_ERROR);
		}
	}

		
	
	
}
