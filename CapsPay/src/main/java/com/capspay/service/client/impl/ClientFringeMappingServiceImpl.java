package com.capspay.service.client.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientFringeMappingDao;
import com.capspay.dto.client.ClientFringeMappingDto;
import com.capspay.dto.combo.FringeTypeComboDto;
import com.capspay.model.client.ClientFringeMapping;
import com.capspay.service.client.ClientFringeMappingService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.utils.ApplicationConstants;

/**
 * @author apuppala
 * 
 */
@Service(value = "clientFringeMappingService")
@Transactional
public class ClientFringeMappingServiceImpl extends ConcurrencyControllServiceUtility implements ClientFringeMappingService {

	private static final Logger logger = LoggerFactory.getLogger(ClientFringeMappingServiceImpl.class);

	@Autowired
	ClientFringeMappingDao clientFringeMappingDao;

	@Override
	public List<ClientFringeMappingDto> getAllClientFringeMappingList(Integer clientId, Integer fringeRuleId) throws Exception {
		logger.info("ClientFringeMappingServiceImpl-> getAllClientFringeMappingList");
		try {
			return clientFringeMappingDao.getAllClientFringeMappingList(clientId, fringeRuleId);
		} catch (BeansException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ClientFringeMappingDto saveOrUpdateClientFringeMapping(ClientFringeMappingDto clientFringeMappingDto) throws Exception {
		logger.info("ClientFringeMappingServiceImpl->saveOrUpdateClientFringeMapping");
		Boolean duplicate = false;
		try {
			ClientFringeMapping clientFringeMapping = new ClientFringeMapping();
			//Concurrency Control
			if (clientFringeMappingDto.getClientFringeMappingId() != null && clientFringeMappingDto.getClientFringeMappingId() > 0) {
				clientFringeMapping = getEntityById(ClientFringeMapping.class, clientFringeMappingDto.getClientFringeMappingId());
				checkConcurrencyControl(clientFringeMapping.getUpdateCount(), clientFringeMappingDto.getUpdateCount());
			}
			//Checking Rule Line (All)
			if (clientFringeMappingDto.getDayKeys().equalsIgnoreCase("All")) {
				if (clientFringeMappingDto.getDeleted() == 0) {
					if (clientFringeMappingDto.getClientFringeMappingId() == null || clientFringeMappingDto.getClientFringeMappingId().equals(ApplicationConstants.EMPTY_STRING) || clientFringeMappingDto.getClientFringeMappingId() <= 0) {
						clientFringeMappingDto.setClientFringeMappingId(0);
					}
					Integer duplicateSet = this.clientFringeMappingDao.checkForDuplicateSet(clientFringeMappingDto);
					if (duplicateSet != null && duplicateSet > 0) {
						clientFringeMappingDto.setMessage("You cannot have more than one 'All' row for each rule line.");
						clientFringeMappingDto.setUpdateCount(-1);
						duplicate = true;
					}
				}
			}
			//Save/Update
			if (!duplicate) {
				BeanUtils.copyProperties(clientFringeMappingDto, clientFringeMapping);
				if (clientFringeMapping.getClientFringeMappingId() == null || clientFringeMapping.getClientFringeMappingId() <= 0) {
					clientFringeMapping.setClientFringeMappingId(null);
					clientFringeMapping.setUpdateCount(0);
				} else {
					clientFringeMapping.setUpdateCount(clientFringeMappingDto.getUpdateCount());
				}
				clientFringeMapping.setUpdateDatetime(new Date());
				clientFringeMapping = this.clientFringeMappingDao.saveOrUpdateClientFringeMapping(clientFringeMapping);
				BeanUtils.copyProperties(clientFringeMapping, clientFringeMappingDto);
			}
			return clientFringeMappingDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<FringeTypeComboDto> getFringeLineComboListByFringeRule(Integer fringeRuleId) throws Exception {
		logger.info("ClientFringeMappingServiceImpl->getFringeLineComboListByFringeRule");
		try {
			return clientFringeMappingDao.getFringeLineComboListByFringeRule(fringeRuleId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

}
