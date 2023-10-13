package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.ClientNotAllowedTitlesDao;
import com.capspay.dao.setup.impl.ClientNotAllowedTitlesDaoImpl;
import com.capspay.dto.combo.ContractComboDto;
import com.capspay.dto.setup.ClientNotAllowedTitlesDto;
import com.capspay.model.setup.ClientNotAllowedTitles;
import com.capspay.service.setup.ClientNotAllowedTitlesService;
import com.capspay.utils.CommonUtil;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
@Service(value = "ClientNotAllowedTitlesService")
@Transactional
public class ClientNotAllowedTitlesServiceImpl extends ConcurrencyControllServiceUtility implements ClientNotAllowedTitlesService{
	
	@Autowired
	ClientNotAllowedTitlesDao clientNotAllowedTitlesDao;
	ClientNotAllowedTitlesDaoImpl clientNotAllowedTitlesDaoImpl = new ClientNotAllowedTitlesDaoImpl();
	
	@Override
	public List<ClientNotAllowedTitlesDto> getClientNotAllowedTitlesList(ClientNotAllowedTitlesDto clientNotAllowedTitlesDto)
			throws Exception {
		List<ClientNotAllowedTitlesDto> clientNotAllowedTitlesList = clientNotAllowedTitlesDao.getClientNotAllowedTitlesList(clientNotAllowedTitlesDto);
		return clientNotAllowedTitlesList;
	}
	
	@Override
	public List<ContractComboDto> getContractComboList(ClientNotAllowedTitlesDto clientNotAllowedTitlesDto) throws Exception {
		List<ContractComboDto> contractcombolist =clientNotAllowedTitlesDao.getContractComboList(clientNotAllowedTitlesDto);
		return contractcombolist;
		
	}
	
	@Override
	public ClientNotAllowedTitlesDto saveOrUpdateClientNotAllowedTitles(ClientNotAllowedTitlesDto clientNotAllowedTitlesDto) 
			throws Exception {
		ClientNotAllowedTitles clientNotAllowedTitles = new ClientNotAllowedTitles();
        //Concurrency Control
		if(clientNotAllowedTitlesDto.getClientNotAllowedTitleId()!= null && clientNotAllowedTitlesDto.getClientNotAllowedTitleId()> 0) {
			clientNotAllowedTitles = clientNotAllowedTitlesDao.getEntityById(ClientNotAllowedTitles.class,clientNotAllowedTitlesDto.getClientNotAllowedTitleId());
			checkConcurrencyControl(clientNotAllowedTitlesDto.getUpdateCount(),clientNotAllowedTitles.getUpdateCount());
		}
		BeanUtils.copyProperties(clientNotAllowedTitlesDto, clientNotAllowedTitles);
		
        if  (clientNotAllowedTitles.getClientNotAllowedTitleId() == null || clientNotAllowedTitles.getClientNotAllowedTitleId() < 1) {
	         clientNotAllowedTitles.setClientNotAllowedTitleId(null);
	         clientNotAllowedTitles.setUpdateCount(0);
	         clientNotAllowedTitles.setCreatedOn(new Date());
	         clientNotAllowedTitles.setCreatedUser(clientNotAllowedTitlesDto.getUpdatedBy());
	         
        }		else {
        	clientNotAllowedTitles.setUpdateTime(new Date());
	         clientNotAllowedTitles.setUpdateCount(clientNotAllowedTitlesDto.getUpdateCount()+1);
        }
        
		clientNotAllowedTitles = clientNotAllowedTitlesDao.saveOrUpdateClientNotAllowedTitles(clientNotAllowedTitles);
		BeanUtils.copyProperties(clientNotAllowedTitles, clientNotAllowedTitlesDto);
		return clientNotAllowedTitlesDto;
	}

	public void setClientNotAllowedTitlesDao(ClientNotAllowedTitlesDao clientNotAllowedTitlesDao) {
		this.clientNotAllowedTitlesDao = clientNotAllowedTitlesDao;
	}
}
