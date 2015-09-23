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

@Service(value = "clientBenefitGroupService")
@Transactional
public class ClientBenefitGroupServiceImpl implements ClientBenefitGroupService{
	
	private static final Logger logger = LoggerFactory.getLogger(ClientBenefitGroupServiceImpl.class);

	@Autowired
	ClientBenefitGroupDao clientBenefitGroupDao;

	/**
	 * get all ClientBenefitGroup values from database and assign it to list of
	 * ClientBenefitGroup dtos.
	 */
	@Override
	public List<ClientBenefitGroupDto> getClientBenefitGroupList(final Long clientId) {
		List<ClientBenefitGroup> ClientBenefitGroupList = clientBenefitGroupDao.getClientBenefitGroupList(clientId);
		logger.info("ClientBenefitGroupServiceImpl -> getClientBenefitGroupList");
		List<ClientBenefitGroupDto> result = new ArrayList<ClientBenefitGroupDto>();
		for (ClientBenefitGroup clientBenefitGroup : ClientBenefitGroupList) {
			ClientBenefitGroupDto clientBenefitGroupDto = new ClientBenefitGroupDto();
			BeanUtils.copyProperties(clientBenefitGroup, clientBenefitGroupDto);
			
			BenefitGroup benefitGroup = clientBenefitGroup.getBenefitGroupObj();
			clientBenefitGroupDto.setBenefitGroup(benefitGroup.getBenefitGroup());
			clientBenefitGroupDto.setDescription(benefitGroup.getDescription());
			result.add(clientBenefitGroupDto);
		}
		return result;
	}
	
	

	/**
	 * adding/updating  ClientBenefitGroup values to database.
	 */

	@Override
	public ClientBenefitGroupDto saveOrUpdateClientBenefitGroup(ClientBenefitGroupDto ClientBenefitGroupDto) {
		ClientBenefitGroup ClientBenefitGroup = new ClientBenefitGroup();
		BeanUtils.copyProperties(ClientBenefitGroupDto, ClientBenefitGroup);
		if (ClientBenefitGroup.getClientBenefitGroupId() == null || ClientBenefitGroup.getClientBenefitGroupId() < 1) {
			ClientBenefitGroup.setClientBenefitGroupId(null);
			ClientBenefitGroup.setUpdateCount(0);
			ClientBenefitGroup.setCreateDatetime(new Date());
		}
		else{
			ClientBenefitGroup.setUpdateCount(ClientBenefitGroupDto.getUpdateCount()+1);
		}
		ClientBenefitGroup.setUpdateDatetime(new Date());
		ClientBenefitGroup = this.clientBenefitGroupDao.saveOrUpdateClientBenefitGroup(ClientBenefitGroup);
		logger.info("ClientBenefitGroupServiceImpl -> saveOrUpdateClientBenefitGroup");
		BeanUtils.copyProperties(ClientBenefitGroup, ClientBenefitGroupDto);
		return ClientBenefitGroupDto;
	}

	public void setClientBenefitGroupDao(ClientBenefitGroupDao clientBenefitGroupDao) {
		this.clientBenefitGroupDao = clientBenefitGroupDao;
	}

	

}
