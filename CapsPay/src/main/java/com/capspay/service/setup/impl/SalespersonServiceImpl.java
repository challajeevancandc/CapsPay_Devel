package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.SalespersonDao;
import com.capspay.dto.combo.SalespersonComboDto;
import com.capspay.dto.setup.SalespersonDto;
import com.capspay.model.setup.Salesperson;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.SalespersonService;

/**
 * 
 * @author svangara
 * 
 */
@Service(value = "salespersonService")
@Transactional
public class SalespersonServiceImpl extends ConcurrencyControllServiceUtility implements SalespersonService {

	private static final Logger logger = LoggerFactory.getLogger(SalespersonServiceImpl.class);

	@Autowired
	SalespersonDao salespersonDao;

	@Override
	public List<SalespersonDto> getSalespersonList() throws Exception {
		logger.info("SalespersonServiceImpl -> getSalespersonList");
		try {
			List<Salesperson> salespersonList = salespersonDao.getSalespersonList();
			List<SalespersonDto> result = new ArrayList<SalespersonDto>();
			for (Salesperson salesperson : salespersonList) {
				SalespersonDto salespersonDto = new SalespersonDto();
				BeanUtils.copyProperties(salesperson, salespersonDto);
				result.add(salespersonDto);
			}
			return result;
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	public SalespersonDto saveOrUpdateSalesperson(SalespersonDto salespersonDto) throws Exception {
		logger.info("SalespersonServiceImpl -> saveOrUpdateSalesperson");
		try {
			Salesperson salesperson = new Salesperson();
			
			//Concurrency Control
			if (salespersonDto.getSalespersonId() != null && salespersonDto.getSalespersonId() > 0) {
				salesperson = getEntityById(Salesperson.class, salespersonDto.getSalespersonId());
				checkConcurrencyControl(salesperson.getUpdateCount(), salespersonDto.getUpdateCount());
			}
			BeanUtils.copyProperties(salespersonDto, salesperson);
			
			//Save/Update/Delete Salesperson
			if (salesperson.getSalespersonId() == null || salesperson.getSalespersonId() < 1) {
				salesperson.setSalespersonId(null);
				salesperson.setUpdateCount(0);
				salesperson.setCreateDatetime(new Date());
			} else {
				salesperson.setUpdateCount(salespersonDto.getUpdateCount() + 1);
			}
			salesperson.setUpdateDatetime(new Date());
			salesperson = this.salespersonDao.saveOrUpdateSalesperson(salesperson);
			BeanUtils.copyProperties(salesperson, salespersonDto);
			return salespersonDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@Override
	public List<SalespersonComboDto> getSalespersonComboList() throws Exception {
		logger.info("SalespersonServiceImpl -> getSalespersonComboList");
		try {
			List<Salesperson> salespersonList = salespersonDao.getSalespersonComboList();
			List<SalespersonComboDto> salespersonComboDtoList = new ArrayList<SalespersonComboDto>();
			for (Salesperson salesperson : salespersonList) {
				SalespersonComboDto salespersonComboDto = new SalespersonComboDto();
				salespersonComboDto.setSalespersonId(salesperson.getSalespersonId());
				salespersonComboDto.setName(salesperson.getName());
				salespersonComboDto.setSalespersonCode(salesperson.getSalespersonCode());
				salespersonComboDtoList.add(salespersonComboDto);
			}
			return salespersonComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setSalespersonDao(SalespersonDao salespersonDao) {
		this.salespersonDao = salespersonDao;
	}

}
