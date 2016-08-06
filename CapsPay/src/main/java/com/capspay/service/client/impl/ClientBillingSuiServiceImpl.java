package com.capspay.service.client.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientBillingSuiDao;
import com.capspay.dto.client.ClientBillingSuiDto;
import com.capspay.model.client.ClientBillingSui;
import com.capspay.service.client.ClientBillingSuiService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.utils.ApplicationConstants;

@Service(value = "clientBillingSuiService")
@Transactional
public class ClientBillingSuiServiceImpl extends ConcurrencyControllServiceUtility implements ClientBillingSuiService {

	private static final Logger logger = LoggerFactory.getLogger(ClientBillingSuiServiceImpl.class);

	@Autowired
	ClientBillingSuiDao clientBillingSuiDao;

	@Override
	public List<ClientBillingSuiDto> getClientBillingSuiList(final Integer clientId, final Integer eorId, final Integer year) throws Exception {
		logger.info("ClientBillingSuiServiceImpl -> getClientBillingSuiList");
		try {
			/*List<ClientBillingSui> clientBillingSuiList = clientBillingSuiDao.getClientBillingSuiList(eorId, clientId, year);
			List<ClientBillingSuiDto> result = new ArrayList<ClientBillingSuiDto>();
			for (ClientBillingSui clientBillingSui : clientBillingSuiList) {
				ClientBillingSuiDto clientBillingDto = new ClientBillingSuiDto();
				BeanUtils.copyProperties(clientBillingSui, clientBillingDto);
				result.add(clientBillingDto);
			}*/
			return clientBillingSuiDao.getClientBillingSuiList(eorId, clientId, year);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public ClientBillingSuiDto saveOrUpdateClientBillingSui(ClientBillingSuiDto clientBillingSuiDto) throws Exception {
		logger.info("ClientBillingSuiServiceImpl -> saveOrUpdateClientBillingSui");
		try {
			ClientBillingSui clientBillingSui = new ClientBillingSui();
			//Concurrency Control
			if (clientBillingSuiDto.getClientBillingSuiId() != null && clientBillingSuiDto.getClientBillingSuiId() > 0) {
				clientBillingSui = getEntityById(ClientBillingSui.class, clientBillingSuiDto.getClientBillingSuiId());
				checkConcurrencyControl(clientBillingSui.getUpdateCount(), clientBillingSuiDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientBillingSuiDto, clientBillingSui);
			//Save/Update Record 
			if (clientBillingSui.getClientBillingSuiId() == null || clientBillingSui.getClientBillingSuiId() <= 0 || clientBillingSui.getClientBillingSuiId().equals(ApplicationConstants.EMPTY_STRING)) {
				clientBillingSui.setClientBillingSuiId(null);
				clientBillingSui.setUpdateCount(0);
			} else {
				clientBillingSui.setUpdateCount(clientBillingSuiDto.getUpdateCount() + 1);
			}
			clientBillingSui.setUpdateDatetime(new Date());
			clientBillingSui.setEorId(clientBillingSui.getEorId() == null || clientBillingSui.getEorId() == 0 ? null : clientBillingSui.getEorId());
			clientBillingSui = this.clientBillingSuiDao.saveOrUpdateClientBillingSui(clientBillingSui);
			BeanUtils.copyProperties(clientBillingSui, clientBillingSuiDto);
			return clientBillingSuiDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<Object[]> getClientBillingSuiYearComboList(final Integer eorId, final String filterParam) throws Exception {
		logger.info("ClientBillingSuiServiceImpl -> getClientBillingSuiYearComboList");
		try {
			return clientBillingSuiDao.getClientBillingSuiYearComboList(eorId, filterParam);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setClientBillingSuiDao(ClientBillingSuiDao clientBillingSuiDao) {
		this.clientBillingSuiDao = clientBillingSuiDao;
	}

}
