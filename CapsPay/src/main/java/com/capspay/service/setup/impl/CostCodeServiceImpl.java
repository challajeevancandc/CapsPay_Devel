package com.capspay.service.setup.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.CostCodeDao;
import com.capspay.dto.combo.CostCodeComboDto;
import com.capspay.service.setup.CostCodeService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "costCodeService")
@Transactional
public class CostCodeServiceImpl implements CostCodeService {
	private static final Logger logger = LoggerFactory.getLogger(CostCodeServiceImpl.class);

	@Autowired
	CostCodeDao costCodeDao;

	@Override
	public List<CostCodeComboDto> getCostCodeComboList(String tk1Value, String tk2Value, String tk3Value, String tk4Value, String tk5Value) throws Exception {
		
		try {
			logger.info("CostCodeServiceImpl -> getCostCodeComboList");
			if (tk1Value == null) {
				tk1Value = ApplicationConstants.EMPTY_STRING;
			}
			if (tk2Value == null) {
				tk2Value = ApplicationConstants.EMPTY_STRING;
			}
			if (tk3Value == null) {
				tk3Value = ApplicationConstants.EMPTY_STRING;
			}
			if (tk4Value == null) {
				tk4Value = ApplicationConstants.EMPTY_STRING;
			}
			if (tk5Value == null) {
				tk5Value = ApplicationConstants.EMPTY_STRING;
			}
			List<CostCodeComboDto> costCodeComboDtoList = this.costCodeDao.getCostCodeComboList(tk1Value, tk2Value, tk3Value, tk4Value, tk5Value);
			return costCodeComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setCostCodeDao(CostCodeDao costCodeDao) {
		this.costCodeDao = costCodeDao;
	}

}
