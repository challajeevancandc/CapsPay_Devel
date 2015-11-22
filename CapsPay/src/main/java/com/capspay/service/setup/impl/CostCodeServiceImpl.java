package com.capspay.service.setup.impl;

import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.CostCodeDao;
import com.capspay.dto.combo.CostCodeComboDto;
import com.capspay.service.setup.CostCodeService;

@Service(value = "costCodeService")
@Transactional
public class CostCodeServiceImpl implements CostCodeService {
	private static final Logger logger = LoggerFactory.getLogger(CostCodeServiceImpl.class);
	
	@Autowired
	CostCodeDao costCodeDao;
	
	@Override
	public List<CostCodeComboDto> getCostCodeComboList(String tk1Value,
			String tk2Value, String tk3Value, String tk4Value, String tk5Value) {
		logger.info("CostCodeServiceImpl -> getCostCodeComboList");
		if (tk1Value == null) {
			tk1Value = "";
		}
		if (tk2Value == null) {
			tk2Value = "";
		}
		if (tk3Value == null) {
			tk3Value = "";
		}
		if (tk4Value == null) {
			tk4Value = "";
		}
		if (tk5Value == null) {
			tk5Value = "";
		}
		List<CostCodeComboDto> costCodeComboDtoList = this.costCodeDao.getCostCodeComboList(tk1Value, tk2Value, tk3Value, tk4Value, tk5Value);
		return costCodeComboDtoList;
	}

	public void setCostCodeDao(CostCodeDao costCodeDao) {
		this.costCodeDao = costCodeDao;
	}

}
