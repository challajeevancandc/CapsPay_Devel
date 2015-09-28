package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.SalespersonDao;
import com.capspay.dto.combo.SalespersonComboDto;
import com.capspay.dto.setup.SalespersonDto;
import com.capspay.model.setup.Salesperson;
import com.capspay.service.setup.SalespersonService;

/**
 * This service class performs CRUD operation for the ax_salesperson(setup
 * Salesperson) table
 * 
 * @author svangara
 * 
 */
@Service(value = "salespersonService")
@Transactional
public class SalespersonServiceImpl implements SalespersonService {
	
	private static final Logger logger = LoggerFactory.getLogger(SalespersonServiceImpl.class);

	@Autowired
	SalespersonDao salespersonDao;

	/**
	 * get all Salesperson values from database and assign it to list of
	 * Salesperson dtos.
	 */
	@Override
	public List<SalespersonDto> getSalespersonList() {
		List<Salesperson> salespersonList = salespersonDao.getSalespersonList();
		logger.info("SalespersonServiceImpl -> getSalespersonList");
		List<SalespersonDto> result = new ArrayList<SalespersonDto>();
		for (Salesperson salesperson : salespersonList) {
			SalespersonDto salespersonDto = new SalespersonDto();
			BeanUtils.copyProperties(salesperson, salespersonDto);
			result.add(salespersonDto);
		}
		return result;
	}

	/**
	 * adding/updating setup salesperson values to database.
	 */

	@Override
	public SalespersonDto saveOrUpdateSalesperson(SalespersonDto salespersonDto) {
		Salesperson salesperson = new Salesperson();
		BeanUtils.copyProperties(salespersonDto, salesperson);
		if (salesperson.getSalespersonId() == null || salesperson.getSalespersonId() < 1) {
			salesperson.setSalespersonId(null);
			salesperson.setDeleted(0);
			salesperson.setUpdateCount(0);
			salesperson.setCreateDatetime(new Date());
		}
		else{
			salesperson.setUpdateCount(salesperson.getUpdateCount() + 1);
		}
		salesperson.setUpdateDatetime(new Date());
		salesperson = this.salespersonDao.saveOrUpdateSalesperson(salesperson);
		logger.info("SalespersonServiceImpl -> saveOrUpdateSalesperson");
		BeanUtils.copyProperties(salesperson, salespersonDto);
		return salespersonDto;
	}

	/**
	 * to get the all Salesperson combo
	 * 
	 * @author pdevi
	 */

	@Override
	public List<SalespersonComboDto> getSalespersonComboList() {
		List<Salesperson> salespersonList = salespersonDao.getSalespersonComboList();
		logger.info("SalespersonServiceImpl -> getSalespersonComboList");
		List<SalespersonComboDto> salespersonComboDtoList = new ArrayList<SalespersonComboDto>();
		for (Salesperson salesperson : salespersonList) {
			SalespersonComboDto salespersonComboDto = new SalespersonComboDto();
			salespersonComboDto.setSalespersonId(salesperson.getSalespersonId());
			salespersonComboDto.setName(salesperson.getName());
			salespersonComboDto.setSalespersonCode(salesperson.getSalespersonCode());
			salespersonComboDtoList.add(salespersonComboDto);
		}
		return salespersonComboDtoList;
	}

	public void setSalespersonDao(SalespersonDao salespersonDao) {
		this.salespersonDao = salespersonDao;
	}

}
