package com.capspay.service.client.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.ResourceBundle;

import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dto.client.ClientDto;
import com.capspay.dto.client.ClientTrainingTrustLimitMetDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.combo.ClientProdCoHierarchyDto;
import com.capspay.dto.combo.ClientTKComboDto;
import com.capspay.model.client.Client;
import com.capspay.model.client.ClientTrainingTrustLimitMet;
import com.capspay.quartz.schedule.vo.FileDataVO;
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
			e.printStackTrace();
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
			e.printStackTrace();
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
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ClientHeaderComboDto> getCurrentClientDetailByClientId(final Integer clientId,final Integer userId) throws Exception {
		logger.info("ClientServiceImpl -> getCurrentClientDetailByClientId");
		try {
			return clientDao.getCurrentClientDetailByClientId(clientId,userId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public ClientDto saveOrUpdateClient(ClientDto clientDto) throws Exception {
		logger.info("ClientServiceImpl -> saveOrUpdateClient");
		try {
			Client client = new Client();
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
			
			client.setUpdateDatetime(new Date());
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
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<ClientComboDto> getClientItemSelectorList(Integer eorId) throws Exception {
		logger.info("ClientServiceImpl -> getClientItemSelectorList");
		try {
			return this.clientDao.getClientItemSelectorList(eorId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	
	public List<ClientComboDto> getClientParentList(final Integer eorId) throws Exception {
		logger.info("ClientServiceImpl -> getClientParentList");
		try {
			return this.clientDao.getClientParentList(eorId);
		} catch (Exception e) {
			e.printStackTrace();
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
			e.printStackTrace();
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
					filterParams.append(" AND (t1.client_name LIKE '%" + filter.getValue() + "%' OR t1.am_customer_num LIKE '%" + filter.getValue() + "%')");	
				} else if ("clientType".equals(filter.getProperty())) {
					filterParams.append(" AND clt.client_type LIKE '%" + filter.getValue() + "%'");	
				} else if ("amDepartment".equals(filter.getProperty())) {
					filterParams.append(" AND dpt.department_name LIKE '%" + filter.getValue() + "%'");	
				} else if ("userIdPrefix".equals(filter.getProperty())) {
					filterParams.append(" AND t1.user_id_prefix LIKE '%" + filter.getValue() + "%'");	
				} else if ("amCustomerNum".equals(filter.getProperty())) {
					filterParams.append(" AND t1.am_customer_num LIKE '%" + filter.getValue() + "%'");	
				} else if ("clientParent".equals(filter.getProperty())) {
					filterParams.append(" AND pcl.Am_Customer_Num LIKE '%" + filter.getValue() + "%'");	
				} else if ("akaName".equals(filter.getProperty())) {
					filterParams.append(" AND t1.aka_name LIKE '%" + filter.getValue() + "%'");	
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
					
					logger.info("Create folder structure on Studio+");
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
						errorMsg = errorMsg+"Error contacting Studio+ for folder creation for project ID "+project.getProjectName()+"</br>";
						logger.error(errorMsg);	
					}	
				}
				if(projectIds.length()>0) {
					updateCount=updateClientStudioPlusOnboarededFlag(clientDto.getClientId(), 1);
				}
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
			e.printStackTrace();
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
		List<ProjectDto> projectList = clientDao.getOnboardedToStudioPlusProjectsForClient(clientDto.getClientId());
		FileDataVO fileDataVO = new FileDataVO();
		fileDataVO.setClientId(clientDto.getClientId());
		List<StudioPlusClientCoordinatorDto> coordinatorList = this.getclientCoordinatorList(fileDataVO.getClientId());
		List<StudioPlusClientCoordinatorDto> existUserPermisionList = this.getStudioPlusUserPermisionList(fileDataVO.getClientId(),null);
		List<StudioPlusClientCoordinatorDto> userPermisionList = new ArrayList<StudioPlusClientCoordinatorDto>();
		if(coordinatorList.size() != existUserPermisionList.size()) {
			for(StudioPlusClientCoordinatorDto one : coordinatorList) {
				for(StudioPlusClientCoordinatorDto two : existUserPermisionList) {
					if(!(one.getUserId().equals(two.getUserId()))) {
						userPermisionList.add(one);
					}
				}
			}
		}	
		if(clientDto.getIsOnboardedToStudioPlus()!=null && clientDto.getIsOnboardedToStudioPlus()==1) {
				AddMemberToOrgResponse addMemberToOrgResponse =  null;
				int counter = 0;
				if(userPermisionList.isEmpty() && existUserPermisionList.isEmpty()) {
					userPermisionList = coordinatorList;
				}
				for(StudioPlusClientCoordinatorDto coordinator : userPermisionList) {
					for(ProjectDto project : projectList) {
						counter+=1;
						fileDataVO.setProjectId(project.getProjectId());
						fileDataVO.setProjectName(project.getProjectName());
						logger.info("Add User Provision to the folder in Studio+");
						if(counter%30 == 0) {
							fileDataVO.setStudioPlusToken(null);
						}
						try {
							addMemberToOrgResponse = studioPlusUserService.addUserToOrgProcess(fileDataVO,coordinator);
							this.insertStudioPlusUserPermision(fileDataVO,coordinator,clientDto.getUpdateUser(),StudioPlusPermisionEnum.CAPS_SUPERVISOR.getValue());
							if(addMemberToOrgResponse == null){
								throw new Exception("Error while adding coordinators to the folders for client "+clientDto.getClientName());
							}
						}catch (Exception e) {
							logger.error("total projs - "+projectList.size()+" | Counter - "+counter);
							logger.error(e.getMessage());
						}
			
					}
					//sendEmailToCoordinators(coordinator,clientDto);
				}		
		}
		else if (clientDto.getIsOnboardedToStudioPlus() != null && clientDto.getIsOnboardedToStudioPlus()==0) {
				RemoveMemberToOrgResponse removeMemberToOrgResponse =  null;
				int counter = 0;
				if(userPermisionList.isEmpty()) {
					userPermisionList = existUserPermisionList;
				}
				for(StudioPlusClientCoordinatorDto coordinator : userPermisionList) {
					for(ProjectDto project : projectList) {
						counter+=1;
						fileDataVO.setProjectId(project.getProjectId());
						fileDataVO.setProjectName(project.getProjectName());
						logger.info("Remove User Provision to the folder in Studio+");
						if(counter%30 == 0) {
							fileDataVO.setStudioPlusToken(null);
						}
						try {
							removeMemberToOrgResponse = studioPlusUserService.removeUserToOrgProcess(fileDataVO,coordinator);
							this.updateStudioPlusUserPermision(fileDataVO,coordinator,clientDto.getUpdateUser(),StudioPlusPermisionEnum.CAPS_SUPERVISOR.getValue());
							if(removeMemberToOrgResponse == null) {
								throw new Exception("Error while removing coordinators to the folders for client "+clientDto.getClientName());
							}
						}catch (Exception e) {
							logger.error("total projs - "+projectList.size()+" | Counter - "+counter);
							logger.error(e.getMessage());
						}
						
					}
					//sendEmailToCoordinators(coordinator,clientDto);
				}
		}
		return clientDto;
	}
	
	public void updateStudioPlusUserPermision(FileDataVO fileDataVO, StudioPlusClientCoordinatorDto coordinator,
			Integer updateUser, Integer permisionValue) throws Exception {
		clientDao.updateStudioPlusUserPermision(fileDataVO,coordinator,updateUser,permisionValue);
	}

	private void sendEmailToCoordinators(StudioPlusClientCoordinatorDto coordinator, ClientDto clientDto) {
		String toAddress = coordinator.getEmail();
		String ccAddress = EMPTY_STRING;
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String serverEnvironment = resource.getString("serverEnvironment");
		String environmentName = "";
		if (!"PROD".equals(serverEnvironment)) {
			environmentName = " in "+serverEnvironment;
		}
		String subject = "Studio+ Folder Access"+environmentName;
		StringBuilder message = new StringBuilder();
		if(clientDto.getIsOnboardedToStudioPlus()!=null && clientDto.getIsOnboardedToStudioPlus()==1) {
			message.append("Hi,\n\nYou have granted access to the below client folder and all project folders under this client" );
		}else if(clientDto.getIsOnboardedToStudioPlus()!=null && clientDto.getIsOnboardedToStudioPlus()==0) {
			subject = "Studio+ Folder Access Removed"+environmentName;
			message.append("Hi,\n\nStudio+ Folder Access Removed for below client folder and all project folders under this client" );
		}
		if (environment.getProperty("SKIP_NONPROD_EMAIL") != null
				&& environment.getProperty("NON_PROD_EMAILS") != null
				&& environment.getProperty("SKIP_NONPROD_EMAIL").equalsIgnoreCase("Y")) {
			toAddress = environment.getProperty("NON_PROD_EMAILS");
		}
		message.append("\nClient: ").append(clientDto.getClientName());
		message.append("\n\nThanks\nCapsPay Team");
		emailService.sendEmail(toAddress, ccAddress, subject, message.toString());
	
		
	}

	public void insertStudioPlusUserPermision(FileDataVO fileDataVO, StudioPlusClientCoordinatorDto coordinator,
			Integer updateUser, Integer permisionValue) throws Exception {
		clientDao.insertStudioPlusUserPermision(fileDataVO,coordinator,updateUser, permisionValue);
	}

	public List<StudioPlusClientCoordinatorDto> getStudioPlusUserPermisionList(Integer clientId, Integer projectId) throws Exception {
		return clientDao.getStudioPlusUserPermisionList(clientId, projectId);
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

}
