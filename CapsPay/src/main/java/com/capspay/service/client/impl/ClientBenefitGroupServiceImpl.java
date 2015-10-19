package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientBenefitGroupDao;
import com.capspay.dto.client.ClientBenefitGroupDto;
import com.capspay.model.client.ClientBenefitGroup;
import com.capspay.model.setup.BenefitGroup;
import com.capspay.service.client.ClientBenefitGroupService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

@Service(value = "clientBenefitGroupService")
@Transactional
public class ClientBenefitGroupServiceImpl extends ConcurrencyControllServiceUtility implements ClientBenefitGroupService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientBenefitGroupServiceImpl.class);

	@Autowired
	ClientBenefitGroupDao clientBenefitGroupDao;

	/**
	 * Get all ClientBenefitGroup values from database and assign it to list of
	 * ClientBenefitGroup dtos.
	 */
	@Override
	public List<ClientBenefitGroupDto> getClientBenefitGroupList(final Long clientId) throws Exception {
		logger.info("ClientBenefitGroupServiceImpl -> getClientBenefitGroupList");
		try {
			List<ClientBenefitGroup> clientBenefitGroupList = clientBenefitGroupDao.getClientBenefitGroupList(clientId);
			List<ClientBenefitGroupDto> result = new ArrayList<ClientBenefitGroupDto>();
			for (ClientBenefitGroup clientBenefitGroup : clientBenefitGroupList) {
				ClientBenefitGroupDto clientBenefitGroupDto = new ClientBenefitGroupDto();
				BeanUtils.copyProperties(clientBenefitGroup, clientBenefitGroupDto);
				
				BenefitGroup benefitGroup = clientBenefitGroup.getBenefitGroupObj();
				clientBenefitGroupDto.setBenefitGroup(benefitGroup.getBenefitGroup());
				clientBenefitGroupDto.setDescription(benefitGroup.getDescription());
				result.add(clientBenefitGroupDto);
			}
			return result;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	

	/**
	 * adding/updating  ClientBenefitGroup values to database.
	 */

	@Override
	public ClientBenefitGroupDto saveOrUpdateClientBenefitGroup(ClientBenefitGroupDto clientBenefitGroupDto) throws Exception {
		logger.info("ClientBenefitGroupServiceImpl -> saveOrUpdateClientBenefitGroup");
		try {
			ClientBenefitGroup clientBenefitGroup = new ClientBenefitGroup();
			if (clientBenefitGroupDto.getClientBenefitGroupId() != null && clientBenefitGroupDto.getClientBenefitGroupId() > 0) {
				clientBenefitGroup = getEntityById(ClientBenefitGroup.class,clientBenefitGroupDto.getClientBenefitGroupId());
				checkConcurrencyControl(clientBenefitGroup.getUpdateCount(),clientBenefitGroupDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientBenefitGroupDto, clientBenefitGroup);
			if (clientBenefitGroup.getClientBenefitGroupId() == null || clientBenefitGroup.getClientBenefitGroupId() < 1) {
				clientBenefitGroup.setClientBenefitGroupId(null);
				clientBenefitGroup.setUpdateCount(0);
				clientBenefitGroup.setCreateDatetime(new Date());
			}
			else{
				clientBenefitGroup.setUpdateCount(clientBenefitGroupDto.getUpdateCount()+1);
			}
			clientBenefitGroup.setUpdateDatetime(new Date());
			clientBenefitGroup = this.clientBenefitGroupDao.saveOrUpdateClientBenefitGroup(clientBenefitGroup);
			BeanUtils.copyProperties(clientBenefitGroup, clientBenefitGroupDto);
			//getting the benefit group based upon benefit group id
			if(clientBenefitGroupDto.getDeleted() != 1){
				BenefitGroup benefitGroup = this.clientBenefitGroupDao.getBenefitGroupById(clientBenefitGroup.getBenefitGroupId());
				clientBenefitGroupDto.setBenefitGroup(benefitGroup.getBenefitGroup());
				clientBenefitGroupDto.setDescription(benefitGroup.getDescription());
			}
			return clientBenefitGroupDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setClientBenefitGroupDao(ClientBenefitGroupDao clientBenefitGroupDao) {
		this.clientBenefitGroupDao = clientBenefitGroupDao;
	}

}
