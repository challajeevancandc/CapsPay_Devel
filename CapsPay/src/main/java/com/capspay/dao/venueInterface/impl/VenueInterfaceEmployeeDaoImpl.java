package com.capspay.dao.venueInterface.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.apache.commons.lang.StringUtils;
import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.venueInterface.VenueInterfaceEmployeeDao;
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.dto.venueInterface.VenueInterfaceEmployeeDto;
import com.capspay.utils.VenueInterfaceStatusEnum;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return venueInterfaceEmployeeDto;
	}
	
	public void updateEmployeeStatus(List<Integer> employeeIds, VenueInterfaceStatusEnum status, String message, Integer updateUser) {
		Map<String,Object> params = new HashMap<String,Object>();
		params.put("status",status);
		params.put("message",message);
		params.put("updateUser",updateUser);
		params.put("ids",employeeIds);
		sessionTemplate.update("venueInterfaceBatchSqlMap.updateVenueInterfaceBatchStatus", params);	
	}
	
	public List<ClientEmployeeDto> getClientEmployeeBySsn(Integer clientId, List<String> sscns) {
		String ssn = null;
		ssn = StringUtils.join(sscns, ',');
		String employeeSsn= ssn.replaceAll(",","','");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("sscns", "('" + employeeSsn + "')");
		return sessionTemplate.selectList("venueInterfaceEmployeeSqlMap.getClientEmployeeBySsn", params);
	}

	public List<String> getExistingEorSsnList(List<String> sscns) {
		//List<String> sscns = new ArrayList<String>();
		return sscns = sessionTemplate.selectList("venueInterfaceEmployeeSqlMap.getExistingEorSsnList", sscns);
	}
	
}
