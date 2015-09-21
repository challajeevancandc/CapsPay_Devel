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
import com.capspay.dto.setup.BenefitGroupDto;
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
			
			List<BenefitGroup> benefitGroupList = clientBenefitGroup.getBenefitGroupList();
			List<BenefitGroupDto> benefitGroupDtoList = new ArrayList<BenefitGroupDto>();
			if (benefitGroupList != null && !benefitGroupList.isEmpty()) {
				for (BenefitGroup benefitGroup : benefitGroupList) {
					BenefitGroupDto benefitGroupDto = new BenefitGroupDto(); 
					BeanUtils.copyProperties(benefitGroup, benefitGroupDto);
					benefitGroupDtoList.add(benefitGroupDto);
				}
			}
			clientBenefitGroupDto.setBenefitGroupList(benefitGroupDtoList);
			
			result.add(clientBenefitGroupDto);
		}
		return result;
		/*List<ExpenseDefinitionDto> result = new ArrayList<ExpenseDefinitionDto>();
		for (ExpenseDefinition expenseDefinition : expenseDefinitionList) {
			ExpenseDefinitionDto expenseDefinitionDto = new ExpenseDefinitionDto();
			BeanUtils.copyProperties(expenseDefinition, expenseDefinitionDto);
			
			List<ExpenseScaleRate> expenseScaleRatesList = expenseDefinition.getExpenseScaleRates();
			List<ExpenseScaleRateDto> expenseScaleRatesDtoList = new ArrayList<ExpenseScaleRateDto>();
			if (expenseScaleRatesList != null && !expenseScaleRatesList.isEmpty()) {
				for (ExpenseScaleRate expenseScaleRate : expenseScaleRatesList) {
					ExpenseScaleRateDto expenseScaleRateDto = new ExpenseScaleRateDto(); 
					BeanUtils.copyProperties(expenseScaleRate, expenseScaleRateDto);
					expenseScaleRatesDtoList.add(expenseScaleRateDto);
				}
			}
			
			expenseDefinitionDto.setExpenseScaleRateList(expenseScaleRatesDtoList);
			
			result.add(expenseDefinitionDto);
		}
		return result;*/
		
		
		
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
