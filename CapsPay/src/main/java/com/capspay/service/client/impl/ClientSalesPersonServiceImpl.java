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

import com.capspay.dao.client.ClientSalesPersonDao;
import com.capspay.dto.client.ClientSalesPersonDto;
import com.capspay.model.client.ClientSalesPerson;
import com.capspay.model.setup.Salesperson;
import com.capspay.service.client.ClientSalesPersonService;

@Service(value = "clientSalesPersonService")
@Transactional
public class ClientSalesPersonServiceImpl implements ClientSalesPersonService{
	
	private static final Logger logger = LoggerFactory.getLogger(ClientSalesPersonServiceImpl.class);

	@Autowired
	ClientSalesPersonDao clientSalesPersonDao;

	/**
	 * Get all ClientSalesPerson values from database and assign it to list of
	 * ClientSalesPerson dtos.
	 */
	@Override
	public List<ClientSalesPersonDto> getClientSalesPersonList(final Long clientId) {
		List<ClientSalesPerson> clientSalesPersonList = clientSalesPersonDao.getClientSalesPersonList(clientId);
		logger.info("ClientSalesPersonServiceImpl -> getClientSalesPersonList");
		List<ClientSalesPersonDto> result = new ArrayList<ClientSalesPersonDto>();
		for (ClientSalesPerson clientSalesPerson : clientSalesPersonList) {
			ClientSalesPersonDto clientSalesPersonDto = new ClientSalesPersonDto();
			BeanUtils.copyProperties(clientSalesPerson, clientSalesPersonDto);
			Salesperson salesperson = clientSalesPerson.getSalesperson();
			clientSalesPersonDto.setSalespersonName(salesperson.getName());
			clientSalesPersonDto.setSalespersonCode(salesperson.getSalespersonCode());
			result.add(clientSalesPersonDto);
		}
		return result;
	}
	
	

	/**
	 * adding/updating  Client SalesPerson values to database.
	 */

	@Override
	public ClientSalesPersonDto saveOrUpdateClientSalesPerson(ClientSalesPersonDto clientSalesPersonDto) {
		ClientSalesPerson clientSalesPerson = new ClientSalesPerson();
		BeanUtils.copyProperties(clientSalesPersonDto, clientSalesPerson);
		if (clientSalesPerson.getClientSalesPersonId() == null || clientSalesPerson.getClientSalesPersonId() < 1) {
			clientSalesPerson.setClientSalesPersonId(null);
			clientSalesPerson.setUpdateCount(0);
			clientSalesPerson.setCreateDatetime(new Date());
		}
		else{
			clientSalesPerson.setUpdateCount(clientSalesPersonDto.getUpdateCount()+1);
		}
		clientSalesPerson.setUpdateDatetime(new Date());
		clientSalesPerson = this.clientSalesPersonDao.saveOrUpdateClientSalesPerson(clientSalesPerson);
		logger.info("ClientSalesPersonServiceImpl -> saveOrUpdateClientSalesPerson");
		BeanUtils.copyProperties(clientSalesPerson, clientSalesPersonDto);
		
		return clientSalesPersonDto;
	}

}
