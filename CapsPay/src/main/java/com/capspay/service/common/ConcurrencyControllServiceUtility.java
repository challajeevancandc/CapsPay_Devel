package com.capspay.service.common;

import com.capspay.utils.CommonUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.common.CommonDao;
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
	
	public void checkConcurrencyControl(Integer dtoUpdateCount, Integer dbUpdateCount) throws Exception {
		if (!CommonUtil.nullCheck(dtoUpdateCount).equals(CommonUtil.nullCheck(dbUpdateCount))) {
			throw new Exception(ApplicationConstants.CONCURRENCY_ERROR);
		}
	}
}
