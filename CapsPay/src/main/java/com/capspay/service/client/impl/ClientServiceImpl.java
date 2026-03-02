package com.capspay.service.client.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.*;
import org.apache.commons.lang3.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.client.ClientDto;
import com.capspay.dto.client.ClientTrainingTrustLimitMetDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.combo.ClientProdCoHierarchyDto;
import com.capspay.dto.combo.ClientTKComboDto;
import com.capspay.dto.combo.ClientTypeDto;
import com.capspay.model.client.Client;
import com.capspay.model.client.ClientTrainingTrustLimitMet;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.service.client.ClientCoordinatorService;
import com.capspay.service.client.ClientService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.upload.studioplus.StudioPlusPermisionEnum;
import com.capspay.upload.studioplus.StudioPlusUserService;
import com.capspay.upload.studioplus.vo.AddMemberToOrgResponse;
import com.capspay.upload.studioplus.vo.CreateOrgResponse;
import com.capspay.upload.studioplus.vo.Error;
import com.capspay.upload.studioplus.vo.RemoveMemberToOrgResponse;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;

/**
 * The ClientServiceImpl class performs CRUD operation for the client screen and load the data for client combo
 * 
 * @author svangara
 * 
 */

@Service(value = "clientService")
@Transactional
public class ClientServiceImpl extends ConcurrencyControllServiceUtility implements ClientService {

	private static final Logger logger = LoggerFactory.getLogger(ClientServiceImpl.class);

	@Autowired
	ClientDao clientDao;
	
	@Autowired
	ProjectDao projectDao;
	
	@Autowired
	StudioPlusOrganizationService studioPlusOrganizationService;
	
	@Autowired
	StudioPlusUserService studioPlusUserService;
	
	@Autowired
	Environment environment;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	ClientCoordinatorService coordinatorService;
	
	@Autowired
	CommonDao commonDao;

	@Override
	public List<ClientHeaderComboDto> getClientHeaderComboList(Integer eorId, Integer clientId, String clientName) throws Exception {
		logger.info("ClientServiceImpl -> getClientHeaderComboList");
		try {
			if (clientId == null) {
				clientId = 0;
			}
			if (clientName == null) {
				clientName = "%";
			} else {
				clientName = "%" + clientName.trim() + "%";
			}
			return clientDao.getClientHeaderComboList(eorId, clientId, clientName);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ClientDto> getClientLists(Integer eorId, Integer clientId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filterParam) throws Exception {
		logger.info("ClientServiceImpl -> getClientLists");
		
		try {
			
			if (StringUtils.isNotBlank(filterParam)) {
				clientId = null;
			}
			
			if (sortColumn == null || sortOrder.isEmpty()) {
				sortColumn = "t1.client_name";
			}
			
			if (sortOrder == null || sortOrder.isEmpty()) {
				sortOrder = "ASC";
			}
			
			StringBuilder sortParams = new StringBuilder();
			
			if ("clientName".equalsIgnoreCase(sortColumn)) {
				sortParams.append("t1.client_name " + sortOrder /*+ ", t1.client_type"*/);
			} else {
				if ("clientType".equalsIgnoreCase(sortColumn)) {
					sortParams.append("clt.client_type " + sortOrder + ", t1.client_name");
				} else if ("amDepartment".equalsIgnoreCase(sortColumn)) {
					sortParams.append("dpt.department_name " + sortOrder + ", t1.client_name");
				} else if ("akaName".equalsIgnoreCase(sortColumn)) {
					sortParams.append("t1.aka_name " + sortOrder);
				} else if ("clientParent".equalsIgnoreCase(sortColumn)) {
					sortParams.append("pcl.am_customer_num " + sortOrder);
				} else {
					sortParams.append("t1.client_name " + sortOrder);
				}
			}

			StringBuilder filterParams = getFilterParams(filterParam);

			return this.clientDao.getClientList(eorId, clientId, page, startIndex, pageSize, sortParams.toString(), filterParams.toString());
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public Integer getTotalClients(final Integer eorId, Integer clientId, final String filterParam) throws Exception {
		logger.info("ClientServiceImpl -> getTotalClients");
		try {
			if (StringUtils.isNotBlank(filterParam)) {
				clientId = null;
			}
			
			StringBuilder filterParams = getFilterParams(filterParam);
			
			return clientDao.getTotalClients(eorId, clientId, filterParams.toString());
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ClientHeaderComboDto> getCurrentClientDetailByClientId(final Integer clientId,final Integer userId) throws Exception {
		logger.info("ClientServiceImpl -> getCurrentClientDetailByClientId");
		try {
			return clientDao.getCurrentClientDetailByClientId(clientId,userId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ClientDto saveOrUpdateClient(ClientDto clientDto) throws Exception {
		logger.info("ClientServiceImpl -> saveOrUpdateClient");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "SOUC", "Entering into the client service clientId: "+clientDto.getClientId()+",clientOrgId: "+clientDto.getClientOrgId()+", clientParentId: "+clientDto.getClientParentId()+",clientParentOrgId: "+clientDto.getParentClientOrgId(),clientDto.getUpdateUser().toString());
		try {
			Integer	isAmCustomerNum = this.clientDao.checkIsAmCustomerNum(CommonUtil.nullCheck(clientDto.getAmCustomerNum()),CommonUtil.nullCheck(clientDto.getClientId()));
			if(isAmCustomerNum == 0) {
				throw new Exception("Client number already exists. Please enter another Client Number");
				
			}
			Client client = new Client();
			Client pClient = new Client();
			boolean clientNameChanged = false;
			// check for Concurrency Control
			if (clientDto.getClientId() != null && clientDto.getClientId() > 0) {
				client = getEntityById(Client.class, clientDto.getClientId());
				if(client != null && client.getClientName() != null && clientDto.getClientName() != null  
					&& !client.getClientName().equals(clientDto.getClientName())){
					clientNameChanged = true;
				}
				checkConcurrencyControl(client.getUpdateCount(), clientDto.getUpdateCount());
			}
			Integer clientParentId = client.getClientParentId();

			if(CommonUtil.nullCheck(clientDto.getDeleted()) !=1 && (client.getClientId()==null
					|| !clientDto.getClientName().equalsIgnoreCase(client.getClientName())
					|| !clientDto.getAmCustomerNum().equalsIgnoreCase(client.getAmCustomerNum())
					|| (clientDto.getClientOrgId()==null && ((clientDto.getClientParentId()==null || clientDto.getParentClientOrgId()!=null)) || (CommonUtil.nullCheck(clientParentId).equals(CommonUtil.nullCheck(clientDto.getClientParentId()))))
					|| ((clientDto.getClientOrgId()==null && (clientDto.getParentClientOrgId()!=null && !(CommonUtil.nullCheck(clientParentId).equals(CommonUtil.nullCheck(clientDto.getClientParentId()))))))
					|| (clientDto.getClientOrgId()!=null && ( clientDto.getParentClientOrgId()!=null && !CommonUtil.nullCheck(clientParentId).equals(CommonUtil.nullCheck(clientDto.getClientParentId()))))
					)){
				clientDto.setIsUpdateFMSOrg(true);
			}
			if(client != null && client.getClientOrgId()!=null){
				clientDto.setClientOrgId(client.getClientOrgId());
			}
			if(CommonUtil.nullCheck(clientDto.getClientParentId())>0 && CommonUtil.nullCheck(client.getParentClientOrgId())==0){
			pClient = getEntityById(Client.class, clientDto.getClientParentId());
			}
			if(pClient != null && CommonUtil.nullCheck(client.getClientId()) != CommonUtil.nullCheck(pClient.getClientId()) && CommonUtil.nullCheck(pClient.getClientOrgId())>=0){
				clientDto.setParentClientOrgId(pClient.getClientOrgId());
			}

			BeanUtils.copyProperties(clientDto, client);

			//Save/Update
			if (client.getClientId() == null || client.getClientId() <= 0) {
				client.setClientId(null);
				client.setUpdateCount(0);
				client.setIsActive(1);
				client.setCreateDate(new Date());
			} else {
				client.setUpdateCount(clientDto.getUpdateCount() + 1);
				clientDao.deleteClientTrainingTrustLimitMetList(clientDto.getClientId(), clientDto.getUpdateUser());
			}
			
			if (client.getDiskFormatId() == null || client.getDiskFormatId() == 0) {
				client.setDiskFormatId(null);
			}
			
			if (client.getClientBillingPoolId() == null || client.getClientBillingPoolId() == 0) {
				client.setClientBillingPoolId(null);
			}
			if (client.getProductLineId() == null || client.getProductLineId() == 0) {
				client.setProductLineId(null);
			}

			if (client.getWcGroupId() == null || client.getWcGroupId() == 0) {
				client.setWcGroupId(null);
			}
			
			if (client.getIsSendCheckToClient() == null) {
				client.setIsSendCheckToClient(0);
			}
			if (client.getAllowClientUse() == null) {
				client.setAllowClientUse(0);
			}
			if (client.getWaiveMp() == null) {
				client.setWaiveMp(0);
			}
			if (client.getStartOfProducersWeek() == null || client.getStartOfProducersWeek().equals(ApplicationConstants.EMPTY_STRING)) {
				client.setStartOfProducersWeek(null);
			}
			if (client.getStartOfWorkPeriod() == null || client.getStartOfWorkPeriod().equals(ApplicationConstants.EMPTY_STRING)) {
				client.setStartOfWorkPeriod(null);
			}
			if (client.getClientParentId() == null || client.getClientParentId() == 0) {
				client.setClientParentId(null);
			}
			if (client.getCostGroupId() == null || client.getCostGroupId() == 0) {
				client.setCostGroupId(null);
			}
			if (client.getClientTypeId() == null || client.getClientTypeId() == 0) {
				client.setClientTypeId(null);
			}
			if (client.getDepartmentId() == null || client.getDepartmentId() == 0) {
				client.setDepartmentId(null);
			}
			if (client.getProjectSpecialRuleId() == null || client.getProjectSpecialRuleId() == 0) {
				client.setProjectSpecialRuleId(null);
			}
			if (client.getReportGroupId() == null || client.getReportGroupId() == 0) {
				client.setReportGroupId(null);
			}
			if (client.getTrackingKeySetId() == null || client.getTrackingKeySetId() == 0) {
				client.setTrackingKeySetId(null);
			}
			
			if(clientDto.getIsAllowSpecialCharacterTKValues() == null || clientDto.getIsAllowSpecialCharacterTKValues() < 0) {
				client.setIsAllowSpecialCharacterTKValues(0);
			} else {
				client.setIsAllowSpecialCharacterTKValues(clientDto.getIsAllowSpecialCharacterTKValues());
			}
			
			client.setClientOrgId(client.getClientOrgId() != null && client.getClientOrgId() == 0 ? null : client.getClientOrgId());
			client.setParentClientOrgId(client.getParentClientOrgId() != null && client.getParentClientOrgId() == 0 ? null : client.getParentClientOrgId());

			client.setUpdateDatetime(new Date());
			if(client != null && client.getClientId() != null){
				if(clientParentId != client.getClientParentId()){
					client.setParentClientOrgId(null);
				}
			}
			if(client!=null && client.getWaiveMp()==null) {
				client.setWaiveMp(0);
			}
			if(client!=null && client.getCalcTaxes()==null) {
				client.setCalcTaxes(0);
			}
			if(client!=null && client.getUseCostcodeMapping()==null){
				client.setUseCostcodeMapping(0);
			}
			if(client!=null && client.getAllowClientUse()==null){
				client.setAllowClientUse(0);
			}
			if(client!=null && client.getHideGrossFromProjectUser()==null){
				client.setHideGrossFromProjectUser(0);
			}
			if(client!=null && client.getUnlockCommercialOccPayRates()==null){
				client.setUnlockCommercialOccPayRates(0);
			}
			if(client!=null && client.getIsAutoTimecardRefresh()==null){
				client.setIsAutoTimecardRefresh(0);
			}
			if(client!=null && client.getIsAllowEmployeePunch()==null){
				client.setIsAllowEmployeePunch(0);
			}
			if(client!=null && client.getIsForceSuiOnRes()==null){
				client.setIsForceSuiOnRes(0);
			}
			if(client!=null && client.getIsForceWcOnRes()==null){
				client.setIsForceWcOnRes(0);
			}
			if(client!=null && client.getIsForceNoFringeCalc()==null){
				client.setIsForceNoFringeCalc(0);
			}
			if(client!=null && client.getIsNoBillingCutoffs()==null){
				client.setIsNoBillingCutoffs(0);
			}
			if(client!=null && client.getIsNoBillFutaCr()==null){
				client.setIsNoBillFutaCr(0);
			}
			if(client!=null && client.getIsSendCheckToClient()==null){
				client.setIsSendCheckToClient(0);
			}
			if(client!=null && client.getIsActive()==null){
				client.setIsActive(0);
			}
//			if(client!=null && client.getDiskFormatId()==null){
//				client.setDiskFormatId(0);
//			}
			if(client!=null && client.getDeleted()==null){
				client.setDeleted(0);
			}
			if(client!=null && client.getWageBasePerClient()==null){
				client.setWageBasePerClient(0);
			}
			if(client!=null && client.getIsSickTimeAccrual()==null){
				client.setIsSickTimeAccrual(0);
			}
			if(client!=null && client.getIsEgnyte()==null){
				client.setIsEgnyte(0);
			}
			if(client!=null && client.getIsNegativeSickTimeWarning()==null){
				client.setIsNegativeSickTimeWarning(0);
			}
			if(client!=null && client.getIsAllowSpecialCharacterTKValues()==null){
				client.setIsAllowSpecialCharacterTKValues(0);
			}
			if(client!=null && client.getIsAICPMember()==null){
				client.setIsAICPMember(0);
			}
			if(client!=null && client.getIsOnboardedToStudioPlus()==null){
				client.setIsOnboardedToStudioPlus(0);
			}
			if(client!=null && client.getIsSelfInsured()==null){
				client.setIsSelfInsured(0);
			}
			if(client!=null && client.getIsVolumeBasedRebate()==null){
				client.setIsVolumeBasedRebate(0);
			}
			if(client!=null && client.getIsAutoSendInvoice()==null){
				client.setIsAutoSendInvoice(0);
			}
			if(client!=null && client.getIsOtAcrossProjects()==null){
				client.setIsOtAcrossProjects(0);
			}
			if(client!=null && client.getIsEnabledForAutomation()==null){
				client.setIsEnabledForAutomation(0);
			}
			if(client!=null && client.getIsAicp401k()==null){
				client.setIsAicp401k(0);
			}
			if(client!=null && client.getIsUseNondiscretionaryPaycodes()==null){
				client.setIsUseNondiscretionaryPaycodes(0);
			}
			if(client!=null && client.getAchDebitConsolidateToOneTransaction()==null){
				client.setAchDebitConsolidateToOneTransaction(0);
			}
			if(client!=null && client.getAchDebitNotes()==null){
				client.setAchDebitNotes("");
			}
			if(client!=null && client.getAchDebitSpecialRequirements()==null){
				client.setAchDebitSpecialRequirements(0);
			}
			client.setIsPaySheetPerTimecard((CommonUtil.nullCheck(client.getIsPaySheetPerTimecard())));

			client.setIsStandardTime((CommonUtil.nullCheck(client.getIsStandardTime())));
			client = this.clientDao.saveOrUpdateClient(client);
			if (client.getDeleted() == 1) {
				clientDao.deleteClientUser(client.getClientId(), client.getUpdateUser());
			}
			BeanUtils.copyProperties(client, clientDto);
			
			if (clientDto.getClientTrainingTrustLimitMetDtoList() != null && !clientDto.getClientTrainingTrustLimitMetDtoList().isEmpty()) {
				List<ClientTrainingTrustLimitMetDto> clientTrainingTrustLimitMetDtoList = new ArrayList<ClientTrainingTrustLimitMetDto>();
				for (ClientTrainingTrustLimitMetDto clientTrainingTrustLimitMetDto : clientDto.getClientTrainingTrustLimitMetDtoList()) {
					ClientTrainingTrustLimitMet clientTrainingTrustLimitMet = new ClientTrainingTrustLimitMet();
					if (clientTrainingTrustLimitMetDto.getClientId() == null || clientTrainingTrustLimitMetDto.getClientId() < 1) {
						clientTrainingTrustLimitMetDto.setClientId(client.getClientId());
					}
					BeanUtils.copyProperties(clientTrainingTrustLimitMetDto, clientTrainingTrustLimitMet);
					clientTrainingTrustLimitMet.setUpdateCount(0);
					clientTrainingTrustLimitMet.setUpdateDatetime(new Date());
					clientTrainingTrustLimitMet.setDeleted(0);
					clientTrainingTrustLimitMet.setUpdateUser(clientDto.getUpdateUser());
					clientTrainingTrustLimitMet = clientDao.saveClientTrainingTrustLimitMet(clientTrainingTrustLimitMet);
					BeanUtils.copyProperties(clientTrainingTrustLimitMet, clientTrainingTrustLimitMetDto);
					clientTrainingTrustLimitMetDtoList.add(clientTrainingTrustLimitMetDto);
				}
				clientDto.setClientTrainingTrustLimitMetDtoList(clientTrainingTrustLimitMetDtoList);
			}
			return clientDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			commonDao.saveAPILog(methodName,"Exception", "Exception Message : "+e.getMessage()+clientDto.getClientId()+clientDto.getAmCustomerNum(), clientDto.getUpdateUser().toString());
			throw e;
		}
	}
	
	@Override
	public List<ClientComboDto> getClientItemSelectorList(Integer eorId) throws Exception {
		logger.info("ClientServiceImpl -> getClientItemSelectorList");
		try {
			return this.clientDao.getClientItemSelectorList(eorId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	
	public List<ClientComboDto> getClientParentList(final Integer eorId) throws Exception {
		logger.info("ClientServiceImpl -> getClientParentList");
		try {
			return this.clientDao.getClientParentList(eorId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<ClientTKComboDto> getClientTkComboList(Integer eorId, Integer clientId, String clientName) throws Exception {
		logger.info("ClientServiceImpl -> getClientHeaderComboList");
		try {
			if (clientId == null) {
				clientId = 0;
			}
			if (clientName == null) {
				clientName = "%";
			} else {
				clientName = clientName.trim() + "%";
			}
			return clientDao.getClientTkComboList(eorId, clientId, clientName);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	private StringBuilder getFilterParams(String filterParam) {
		StringBuilder filterParams = new StringBuilder();
		
		if (filterParam != null && !filterParam.isEmpty()) {
			// AND t1.client_name LIKE 'TEST%'
			
			List<Filter> filterList  = JsonUtil.getJsonFilterObject(filterParam);
			
			for (Filter filter : filterList) {
				if ("clientName".equals(filter.getProperty())) {
					filterParams.append(" AND (t1.client_name LIKE '%" ).append(filter.getValue()).append("%' OR t1.aka_name LIKE '%").append(filter.getValue()).append("%')");
				} else if ("clientType".equals(filter.getProperty())) {
					filterParams.append(" AND clt.client_type LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("amDepartment".equals(filter.getProperty())) {
					filterParams.append(" AND dpt.department_name LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("userIdPrefix".equals(filter.getProperty())) {
					filterParams.append(" AND t1.user_id_prefix LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("amCustomerNum".equals(filter.getProperty())) {
					filterParams.append(" AND t1.am_customer_num LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("clientParent".equals(filter.getProperty())) {
					filterParams.append(" AND pcl.Am_Customer_Num LIKE '%" ).append(filter.getValue()).append("%'");
				} else if ("akaName".equals(filter.getProperty())) {
					filterParams.append(" AND t1.aka_name LIKE '%" ).append(filter.getValue()).append("%'");
				}
			}
		} else {
			filterParams.append(" AND 1 = 1 ");	
		}
		
		return filterParams;
	}
	
	@Override
	public List<ClientProdCoHierarchyDto> getProdCoNumbers(Integer clientId, Long ccProdCo) throws Exception {
		logger.info("ClientServiceImpl -> getProdCoNumbers");
		return clientDao.getProdCoNumbers(clientId, ccProdCo);
	}
	
	public void setClientDao(ClientDao clientDao) {
		this.clientDao = clientDao;
	}
	
	@Override
	public boolean checkClientHasChilds(ClientDto client)throws Exception {
		return clientDao.checkClientHasChilds(client.getClientId());
	}
	
	
	@Override
	public ClientDto createFoldersForProjectsOnStudioPlus(ClientDto clientDto) throws Exception {
		logger.info("ClientServiceImpl -> createFoldersForProjectsOnStudioPlus");
		List<ProjectDto> projectList = clientDao.getProjectsForClient(clientDto.getClientId());
		FileDataVO fileDataVO = new FileDataVO();
		fileDataVO.setClientId(clientDto.getClientId());
		String errorMsg = "";
		String projectIds = "";
		int counter = 0;
		Client client = getEntityById(Client.class, clientDto.getClientId());;
		int updateCount=clientDto.getUpdateCount();
		
		checkConcurrencyControl(client.getUpdateCount(), clientDto.getUpdateCount());
		
		if(clientDto.getIsOnboardedToStudioPlus()!=null && clientDto.getIsOnboardedToStudioPlus()==1) {
			if(projectList.size()>0) {
				for(ProjectDto project : projectList) {
					counter+=1;
					fileDataVO.setProjectId(project.getProjectId());
					fileDataVO.setProjectName(project.getProjectName());
					
					logger.debug("Create folder structure on Studio+");
					if(counter%30 == 0) {
						fileDataVO.setStudioPlusToken(null);
					}
					CreateOrgResponse createOrgResponse = studioPlusOrganizationService.createOrgProcess(fileDataVO);
					if(createOrgResponse.getErrors() == null) {
						/* if(counter==1) {
						 * projectDao.updateStudioPlusOrgStatusForClient(clientDto.getClientId(), 1); }*/
						projectIds = projectIds+project.getProjectId()+",";
					}else {
						for(Error er : createOrgResponse.getErrors()) {
							logger.error(er.getMessage());
							if(er.getMessage().contains("Cannot find organization for given PAY00|") && counter==1) {
								throw new Exception("Client not onboarded on Studio+");
							}
						}
						errorMsg = errorMsg+"Error contacting Studio+ for folder creation for project - "+project.getProjectId()+" - "+project.getProjectName()+"</br>";
						logger.error(errorMsg);	
					}	
				}
				if(projectIds.length()>0) {
					updateCount=updateClientStudioPlusOnboarededFlag(clientDto.getClientId(), 1);
				}
			}else {
				updateCount=updateClientStudioPlusOnboarededFlag(clientDto.getClientId(), 1);
			}
			
		}else if (clientDto.getIsOnboardedToStudioPlus()!=null && clientDto.getIsOnboardedToStudioPlus()==0) {
			updateCount=updateClientStudioPlusOnboarededFlag(clientDto.getClientId(), 0);
		}
		
		if(projectIds.length() >0) {
			projectIds = projectIds.substring(0, projectIds.length()-1);		
			projectDao.updateStudioPlusOrgStatusforProjects(projectIds, 1);
		}
		if(errorMsg.length()>0) {
			throw new Exception(errorMsg);
		}
		clientDto.setUpdateCount(updateCount);
		return clientDto;
	}
	
	@Override
	//@Transactional(propagation = Propagation.REQUIRES_NEW)
	public Integer updateClientStudioPlusOnboarededFlag(Integer clientId, Integer Status) throws Exception {
		
		Integer updateCount;
		try {
			projectDao.updateStudioPlusOrgStatusForClient(clientId, Status);
			updateCount = projectDao.getUpdateCount(clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return updateCount;
	}

	@Override
	public List<StudioPlusClientCoordinatorDto> getclientCoordinatorList(Integer clientId) throws Exception {
		return clientDao.getclientCoordinatorList(clientId);
	}

	@Override
	public ClientDto addUserProvisionToFolders(ClientDto clientDto) throws Exception {
		coordinatorService.saveOrUpdaeStudioPlusCoordinators(clientDto.getClientId(), clientDto.getClientName(), clientDto.getUpdateUser(), null, null);
		return clientDto;
	}
	
	public void updateStudioPlusUserPermision(FileDataVO fileDataVO, StudioPlusClientCoordinatorDto coordinator,
			Integer updateUser, Integer permisionValue) throws Exception {
		clientDao.updateStudioPlusUserPermision(fileDataVO,coordinator,updateUser,permisionValue);
	}
	
	
	private void sendErrorEmail(String sub, String message) {
		String toAddresses = environment.getProperty("CAPSPAY_DEV_EMAIL");
		String ccAddresses = EMPTY_STRING;
		StringBuilder msg = new StringBuilder();
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String serverEnvironment = resource.getString("serverEnvironment");
		String environmentName = "";
		if (!"PROD".equals(serverEnvironment)) {
			environmentName = " in "+serverEnvironment;
		}
		String subject = sub+environmentName;
		msg.append("Hi,\n\n" ).append(message);
		msg.append("\n\nThanks\nCapsPay Team");
		emailService.sendEmail(toAddresses, ccAddresses, subject, msg.toString());
	}


	public void insertStudioPlusUserPermision(FileDataVO fileDataVO, StudioPlusClientCoordinatorDto coordinator,
			Integer updateUser, Integer permisionValue) throws Exception {
		clientDao.insertStudioPlusUserPermision(fileDataVO,coordinator,updateUser, permisionValue);
	}

	@Override
	public List<StudioPlusClientCoordinatorDto> getStudioPlusUserPermisionList(Integer clientId) throws Exception {
		return clientDao.getStudioPlusUserPermisionList(clientId);
	}

	@Override
	public List<ProjectDto> getProjectsForClient(Integer clientId) throws Exception {
		return clientDao.getProjectsForClient(clientId);
	}

	@Override
	public List<ProjectDto> getOnboardedToStudioPlusProjectsForClient(Integer clientId) throws Exception {
		return clientDao.getOnboardedToStudioPlusProjectsForClient(clientId);
	}
	@Override
	public Integer getEorIdByClientId(Integer clientId) throws Exception {
		logger.info("ClientServiceImpl -> getEorIdByClientId");
		Integer eorId= clientDao.getEorIdByClientId(clientId);
		return eorId;
	}

	@Override
	public List<ProjectDto> getOnboardedToStudioPlusProjectsRemaningForClient(Integer clientId, Integer userId)
			throws Exception {
		return clientDao.getOnboardedToStudioPlusProjectsRemaningForClient(clientId, userId);
	}

	@Override
	public List<ClientHeaderComboDto> getCurrentClientDetailByClientIdAndISExternalForALL(final Integer clientId,final Integer userId) throws Exception {
		logger.info("ClientServiceImpl -> getCurrentClientDetailByClientId");
		try {
			return clientDao.getCurrentClientDetailByClientIdAndIsExternalForAll(clientId,userId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<Map<String,Object>> getClientDetailsList() throws Exception {
		return clientDao.getClientDetailsList();
	}

	public List<Map<String, Object>> getAllClients(Integer eorId, Integer clientId, Integer parentClientId,String searchString) throws Exception{
		logger.info("ClientServiceImpl -> getAllProjects eorId: "+eorId);
		return clientDao.getAllClients(eorId,clientId,parentClientId,searchString==null?"":searchString);
	}

	public List<Map<String, Object>> getParentClients(Integer eorId,String searchString) throws Exception{
		logger.info("ClientServiceImpl -> getParentClients eorId: "+eorId);
		return clientDao.getParentClients(eorId,searchString);
	}

	@Override
	public List<ClientTypeDto> getActiveClientTypes() throws Exception {
		logger.info("ClientServiceImpl -> getActiveClientTypes");
		return clientDao.getActiveClientTypes();
	}

}
