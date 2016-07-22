package com.capspay.dao.venueInterface.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.venueInterface.VenueInterfaceEmployeeDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;
import com.capspay.utils.VenueInterfaceStatusEnum;

@Repository
public class VenueInterfaceEmployeeDaoImpl implements VenueInterfaceEmployeeDao {


	private static final Logger logger = LoggerFactory.getLogger(VenueInterfaceEmployeeDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	public List<VenueInterfaceEmployeeDto> getVenueInterfaceEmployee(Long interfaceBatchId) {
		List<VenueInterfaceEmployeeDto> venueInterfaceEmployeeDto = null;
		try{
		venueInterfaceEmployeeDto = sessionTemplate.selectList("venueInterfaceEmployeeSqlMap.getVenueInterfaceEmployeeById", interfaceBatchId);
		}
		catch(Exception e) {
			e.printStackTrace();
		}
		return venueInterfaceEmployeeDto;
	}
	
	public void updateEmployeeStatus(List<Integer> employeeIds, VenueInterfaceStatusEnum status, String message, Integer updateUser) {
		if (message != null && message.length() > 255) {
			message = message.substring(0, 255);
		}
		Map<String,Object> params = new HashMap<String,Object>();
		params.put("status",status);
		params.put("message",message);
		params.put("updateUser",updateUser);
		params.put("ids",employeeIds);
		sessionTemplate.update("venueInterfaceBatchSqlMap.updateVenueInterfaceBatchStatus", params);
		
	}
	
	public List<ClientEmployeeDto> getClientEmployeeBySsn(Integer clientId, List<String> ssns) {
		List<ClientEmployeeDto> clientEmployeeDto = null;
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("ssns", ssns);
		clientEmployeeDto = sessionTemplate.selectList("venueInterfaceEmployeeSqlMap.getClientEmployeeBySsn", params);
		return clientEmployeeDto;
	}
	
	public List<String> getExistingEorSsnList(List<String> ssns) {
		//List<String> ssns = new ArrayList<String>();
		return ssns = sessionTemplate.selectList("venueInterfaceBatchSqlMap.getExistingEorSsnList", ssns);
	}
	
}
