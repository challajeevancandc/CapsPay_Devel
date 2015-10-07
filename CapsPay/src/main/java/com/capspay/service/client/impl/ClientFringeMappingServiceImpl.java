package com.capspay.service.client.impl;

import java.math.BigInteger;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientFringeMappingDao;
import com.capspay.dto.client.ClientFringeMappingDto;
import com.capspay.dto.combo.FringeTypeComboDto;
import com.capspay.model.client.ClientFringeMapping;
import com.capspay.model.rules.FringeType;
import com.capspay.service.client.ClientFringeMappingService;

/**
 * @author apuppala
 *
 */
@Service(value = "clientFringeMappingService")
@Transactional
public class ClientFringeMappingServiceImpl implements ClientFringeMappingService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientFringeMappingServiceImpl.class);
	
	@Autowired
	ClientFringeMappingDao clientFringeMappingDao;
	
	/**
	 * get all Client Fringe Mapping list of client section(admin)
	 * 
	 * @return List of ClientFringeMapping
	 */
	@Override
	public List<ClientFringeMappingDto> getAllClientFringeMappingList(Long clientId,Long fringeRuleId) {
		logger.info("ClientFringeMappingServiceImpl->getAllClientFringeMappingList");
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
	}
	
	/**
	 * For adding/Updating/Deleting Client Fringe Mapping
	 * 
	 */

	@Override
	public ClientFringeMappingDto saveOrUpdateClientFringeMapping(ClientFringeMappingDto clientFringeMappingDto) {
		logger.info("ClientFringeMappingServiceImpl->saveOrUpdateClientFringeMapping");
		ClientFringeMapping clientFringeMapping = new ClientFringeMapping();
		//FringeType fringeType = clientFringeMapping.getFringeType();
		BeanUtils.copyProperties(clientFringeMappingDto, clientFringeMapping);
		if(clientFringeMapping.getClientFringeMappingId().equals("") || clientFringeMapping.getClientFringeMappingId() <= 0){
			clientFringeMapping.setClientFringeMappingId(null);
			clientFringeMapping.setUpdateCount(0);
		}else{
			clientFringeMapping.setUpdateCount(clientFringeMappingDto.getUpdateCount());
		}
		clientFringeMapping.setUpdateDatetime(new Date());
		
		clientFringeMapping = this.clientFringeMappingDao.saveOrUpdateClientFringeMapping(clientFringeMapping);
		BeanUtils.copyProperties(clientFringeMapping, clientFringeMappingDto);
		return clientFringeMappingDto;
	}

	@Override
	public List<FringeTypeComboDto> getFringeLineComboListByFringeRule(Long fringeRuleId) {
		logger.info("ClientFringeMappingServiceImpl->getFringeLineComboListByFringeRule");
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
	}

}
