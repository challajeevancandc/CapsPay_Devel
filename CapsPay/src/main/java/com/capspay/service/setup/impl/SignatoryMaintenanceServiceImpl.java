package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.SignatoryMaintenanceDao;
import com.capspay.dto.setup.SignatoryMaintenanceDto;
import com.capspay.model.setup.SignatoryMaintenance;
import com.capspay.service.setup.SignatoryMaintenanceService;

/**
 * This service class performs CRUD operation for the aa_signatory(setup
 * SignatoryMaintenance) table
 * 
 * @author svangara
 * 
 */
@Service(value = "signatoryMaintenanceService")
@Transactional
public class SignatoryMaintenanceServiceImpl implements SignatoryMaintenanceService {
	private static final Logger logger = LoggerFactory.getLogger(SignatoryMaintenanceServiceImpl.class);

	@Autowired
	SignatoryMaintenanceDao signatoryMaintenanceDao;

	/**
	 * get all SignatoryMaintenance values from database and assign it to list
	 * of SignatoryMaintenance dtos.
	 */
	@Override
	public List<SignatoryMaintenanceDto> getSignatoryMaintenanceList(Long ideor) {
		List<SignatoryMaintenance> signatoryMaintenanceList = signatoryMaintenanceDao.getSignatoryMaintenanceList(ideor);
		logger.info("SignatoryMaintenanceServiceImpl -> getSignatoryMaintenanceList");
		List<SignatoryMaintenanceDto> result = new ArrayList<SignatoryMaintenanceDto>();
		for (SignatoryMaintenance signatoryMaintenance : signatoryMaintenanceList) {
			SignatoryMaintenanceDto signatoryMaintenanceDto = new SignatoryMaintenanceDto();
			BeanUtils.copyProperties(signatoryMaintenance,signatoryMaintenanceDto);
			result.add(signatoryMaintenanceDto);
		}
		return result;
	}

	/**
	 * adding/updating setup salesperson values to database.
	 */

	@Override
	public SignatoryMaintenanceDto saveOrUpdateSignatoryMaintenance(SignatoryMaintenanceDto signatoryMaintenanceDto) {
		//signatoryMaintenanceDto.setUpdateUser(8264L);
		SignatoryMaintenance signatoryMaintenance = new SignatoryMaintenance();
		BeanUtils.copyProperties(signatoryMaintenanceDto, signatoryMaintenance);
		if(signatoryMaintenance.getSignatoryId()<=0){
			signatoryMaintenance.setSignatoryId(null);
		}
		signatoryMaintenance = this.signatoryMaintenanceDao.saveOrUpdateSignatoryMaintenance(signatoryMaintenance);
		logger.info("SignatoryMaintenanceServiceImpl -> saveOrUpdateSignatoryMaintenance");
		BeanUtils.copyProperties(signatoryMaintenance, signatoryMaintenanceDto);
		return signatoryMaintenanceDto;
	}

	public void setSignatoryMaintenanceDao(
			SignatoryMaintenanceDao signatoryMaintenanceDao) {
		this.signatoryMaintenanceDao = signatoryMaintenanceDao;
	}
}
