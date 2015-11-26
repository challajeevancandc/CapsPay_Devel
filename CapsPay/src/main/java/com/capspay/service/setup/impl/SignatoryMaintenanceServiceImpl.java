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

import com.capspay.dao.setup.SignatoryMaintenanceDao;
import com.capspay.dto.setup.SignatoryMaintenanceDto;
import com.capspay.model.setup.SignatoryMaintenance;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.SignatoryMaintenanceService;

/**
 * 
 * @author svangara
 * 
 */
@Service(value = "signatoryMaintenanceService")
@Transactional
public class SignatoryMaintenanceServiceImpl extends ConcurrencyControllServiceUtility implements SignatoryMaintenanceService {
	private static final Logger logger = LoggerFactory.getLogger(SignatoryMaintenanceServiceImpl.class);

	@Autowired
	SignatoryMaintenanceDao signatoryMaintenanceDao;

	@Override
	public List<SignatoryMaintenanceDto> getSignatoryMaintenanceList(Long ideor) throws Exception {
		logger.info("SignatoryMaintenanceServiceImpl -> getSignatoryMaintenanceList");
		try {
			List<SignatoryMaintenance> signatoryMaintenanceList = signatoryMaintenanceDao.getSignatoryMaintenanceList(ideor);
			List<SignatoryMaintenanceDto> result = new ArrayList<SignatoryMaintenanceDto>();
			for (SignatoryMaintenance signatoryMaintenance : signatoryMaintenanceList) {
				SignatoryMaintenanceDto signatoryMaintenanceDto = new SignatoryMaintenanceDto();
				BeanUtils.copyProperties(signatoryMaintenance, signatoryMaintenanceDto);
				result.add(signatoryMaintenanceDto);
			}
			return result;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public SignatoryMaintenanceDto saveOrUpdateSignatoryMaintenance(SignatoryMaintenanceDto signatoryMaintenanceDto) throws Exception {
		logger.info("SignatoryMaintenanceServiceImpl -> saveOrUpdateSignatoryMaintenance");
		try {
			SignatoryMaintenance signatoryMaintenance = new SignatoryMaintenance();
			//Concurrency Control 
			if (signatoryMaintenanceDto.getSignatoryId() != null && signatoryMaintenanceDto.getSignatoryId() > 0) {
				signatoryMaintenance = getEntityById(SignatoryMaintenance.class, signatoryMaintenanceDto.getSignatoryId());
				checkConcurrencyControl(signatoryMaintenance.getUpdateCount(), signatoryMaintenanceDto.getUpdateCount());
			}
			BeanUtils.copyProperties(signatoryMaintenanceDto, signatoryMaintenance);
			
			//save/Update/Delete SignatoryMaintenance
			if (signatoryMaintenance.getSignatoryId() == null || signatoryMaintenance.getSignatoryId() <= 0) {
				signatoryMaintenance.setSignatoryId(null);
				signatoryMaintenance.setUpdateCount(0);
			} else {
				signatoryMaintenance.setUpdateCount(signatoryMaintenanceDto.getUpdateCount() + 1);
			}
			signatoryMaintenance.setUpdateDatetime(new Date());
			signatoryMaintenance = this.signatoryMaintenanceDao.saveOrUpdateSignatoryMaintenance(signatoryMaintenance);
			BeanUtils.copyProperties(signatoryMaintenance,signatoryMaintenanceDto);
			return signatoryMaintenanceDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setSignatoryMaintenanceDao(
			SignatoryMaintenanceDao signatoryMaintenanceDao) {
		this.signatoryMaintenanceDao = signatoryMaintenanceDao;
	}
}
