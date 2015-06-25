package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.SalespersonDao;
import com.capspay.dto.setup.SalespersonDto;
import com.capspay.model.setup.Salesperson;
import com.capspay.service.setup.SalespersonService;

/**
 * This service class performs CRUD operation for the ax_salesperson(setup Salesperson) table
 * @author svangara
 *
 */
@Service(value = "salespersonService")
@Transactional
public class SalespersonServiceImpl implements SalespersonService {

	@Autowired
	SalespersonDao salespersonDao;

	/**
	 * get all Salesperson values from database and assign it to list of Salesperson dtos.
	 */
	@Override
	public List<SalespersonDto> getSalespersonList() {
		List<Salesperson> salespersonList = salespersonDao.getSalespersonList();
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
		salespersonDto.setUpdateUser(8264L);
		Salesperson salesperson = new Salesperson();
		BeanUtils.copyProperties(salespersonDto, salesperson);
		salesperson = this.salespersonDao.saveOrUpdateSalesperson(salesperson);
		BeanUtils.copyProperties(salesperson, salespersonDto);
		return salespersonDto;
	}
	
	
	public void setSalespersonDao(SalespersonDao salespersonDao) {
		this.salespersonDao = salespersonDao;
	}
	
	
}
