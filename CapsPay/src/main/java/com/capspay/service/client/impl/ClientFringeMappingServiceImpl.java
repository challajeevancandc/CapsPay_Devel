package com.capspay.service.client.impl;

import java.math.BigInteger;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientFringeMappingDao;
import com.capspay.dto.client.ClientFringeMappingDto;
import com.capspay.dto.combo.FringeTypeComboDto;
import com.capspay.model.client.ClientFringeMapping;
import com.capspay.model.rules.FringeType;
import com.capspay.service.client.ClientFringeMappingService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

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
	
	/**
	 * get all Client Fringe Mapping list of client section(admin)
	 * 
	 * @return List of ClientFringeMapping
	 */
	@Override
	public List<ClientFringeMappingDto> getAllClientFringeMappingList(Long clientId,Long fringeRuleId) throws Exception {
		logger.info("ClientFringeMappingServiceImpl->getAllClientFringeMappingList");
		try {
			List<ClientFringeMapping> clientFringeMappingList = clientFringeMappingDao.getAllClientFringeMappingList(clientId, fringeRuleId);
			List<ClientFringeMappingDto> clientFringeMappingDtoList = new ArrayList<ClientFringeMappingDto>();
			
			for(ClientFringeMapping clientFringeMapping : clientFringeMappingList){
				ClientFringeMappingDto clientFringeMappingDto = new ClientFringeMappingDto();
				BeanUtils.copyProperties(clientFringeMapping, clientFringeMappingDto);
				FringeType fringeType = clientFringeMapping.getFringeType();
				clientFringeMappingDto.setFringeType(fringeType.getFringeType());
				clientFringeMappingDtoList.add(clientFringeMappingDto);
			}
			return clientFringeMappingDtoList;
		} catch (BeansException e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Client Fringe Mapping
	 * 
	 */

	@Override
	public ClientFringeMappingDto saveOrUpdateClientFringeMapping(ClientFringeMappingDto clientFringeMappingDto) throws Exception  {
		logger.info("ClientFringeMappingServiceImpl->saveOrUpdateClientFringeMapping");
		Boolean duplicate = false;
		try {
			ClientFringeMapping clientFringeMapping = new ClientFringeMapping();
			if (clientFringeMappingDto.getClientFringeMappingId() != null && clientFringeMappingDto.getClientFringeMappingId() > 0) {
				clientFringeMapping = getEntityById(ClientFringeMapping.class,clientFringeMappingDto.getClientFringeMappingId());
				checkConcurrencyControl(clientFringeMapping.getUpdateCount(),clientFringeMappingDto.getUpdateCount());
			}
			
			if (clientFringeMappingDto.getDayKeys().equalsIgnoreCase("All")) {
				if (clientFringeMappingDto.getDeleted() == 0) {
					if (clientFringeMappingDto.getClientFringeMappingId() == null || clientFringeMappingDto.getClientFringeMappingId().equals("") || clientFringeMappingDto.getClientFringeMappingId() <= 0) {
						clientFringeMappingDto.setClientFringeMappingId(0L);
					}
					Integer duplicateSet = this.clientFringeMappingDao.checkForDuplicateSet(clientFringeMappingDto);
					if (duplicateSet != null && duplicateSet > 0) {
						clientFringeMappingDto.setMessage("You cannot have more than one 'All' row for each rule line.");
						duplicate = true;
					}
				}
			}
			System.out.println(duplicate);
			System.out.println(clientFringeMappingDto.getMessage());
			if (!duplicate) {
				BeanUtils.copyProperties(clientFringeMappingDto, clientFringeMapping);
				
				if (clientFringeMapping.getClientFringeMappingId().equals("") || clientFringeMapping.getClientFringeMappingId() <= 0) {
					clientFringeMapping.setClientFringeMappingId(null);
					clientFringeMapping.setUpdateCount(0);
				} else {
					clientFringeMapping.setUpdateCount(clientFringeMappingDto.getUpdateCount());
				}
				
				clientFringeMapping.setUpdateDatetime(new Date());
				clientFringeMapping = this.clientFringeMappingDao.saveOrUpdateClientFringeMapping(clientFringeMapping);
				BeanUtils.copyProperties(clientFringeMapping,clientFringeMappingDto);
			}
			return clientFringeMappingDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<FringeTypeComboDto> getFringeLineComboListByFringeRule(Long fringeRuleId) throws Exception {
		logger.info("ClientFringeMappingServiceImpl->getFringeLineComboListByFringeRule");
		try {
			List<Object[]> fringeTypeComboDto = clientFringeMappingDao.getFringeLineComboListByFringeRule(fringeRuleId); 
			List<FringeTypeComboDto> fringeLineComboDtoList = new ArrayList<FringeTypeComboDto>();
			
			for(Object[] obj :fringeTypeComboDto)
			{
				FringeTypeComboDto fringeLineComboDto = new FringeTypeComboDto();
				fringeLineComboDto.setFringeTypeId((BigInteger) obj[0]);
				fringeLineComboDto.setFringeType((String) obj[1]);
				fringeLineComboDto.setFringeSubType((String) obj[2]);
				fringeLineComboDtoList.add(fringeLineComboDto);
			}
			
			return fringeLineComboDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

}
