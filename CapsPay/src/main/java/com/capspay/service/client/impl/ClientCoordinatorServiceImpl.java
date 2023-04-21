package com.capspay.service.client.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.Date;
import java.util.List;
import java.util.ResourceBundle;
import java.util.stream.Collectors;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.UserClientCoordinatorComboDto;
import com.capspay.dto.security.UserDto;
import com.capspay.model.client.Client;
import com.capspay.model.client.ClientCoordinator;
import com.capspay.model.security.User;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.service.client.ClientCoordinatorService;
import com.capspay.service.client.ClientService;
import com.capspay.service.security.UserService;
import com.capspay.upload.studioplus.StudioPlusPermisionEnum;
import com.capspay.upload.studioplus.StudioPlusUserService;
import com.capspay.upload.studioplus.vo.AddMemberToOrgResponse;
import com.capspay.upload.studioplus.vo.RemoveMemberToOrgResponse;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.EmailService;

@Service(value = "clientCoordinatorService")
@Transactional
public class ClientCoordinatorServiceImpl implements ClientCoordinatorService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientCoordinatorServiceImpl.class);

	@Autowired
	ClientCoordinatorDao clientCoordinatorDao;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	Environment environment;
	
	@Autowired
	private ClientService clientService;
	
	@Autowired
	StudioPlusUserService studioPlusUserService;
	
	@Autowired
	UserService userService;
	
	@Autowired
	ProjectDao projectDao;
	
	
	@Autowired
	CommonDao commonDao;
		

	@Override
	public List<ClientCoordinatorDto> getClientCoordinatorList(final Integer clientId) throws Exception {
		logger.info("ClientCoordinatorServiceImpl -> getClientCoordinatorList");
		try {
			List<ClientCoordinatorDto> clientCoordinatorList = this.clientCoordinatorDao.getClientCoordinatorList(clientId);
			return clientCoordinatorList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public ClientCoordinatorDto saveOrUpdateClientCoordinator(ClientCoordinatorDto clientCoordinatorDto) throws Exception {
		logger.info("ClientCoordinatorServiceImpl -> saveOrUpdateClientCoordinator");
		Integer duplicate = 0;
		try {
			ClientCoordinator clientCoordinator = new ClientCoordinator();
			BeanUtils.copyProperties(clientCoordinatorDto, clientCoordinator);
			
			//Save/Update
			if (clientCoordinator.getClientCoordinatorId() == null || clientCoordinator.getClientCoordinatorId() < 1) {
				clientCoordinator.setClientCoordinatorId(null);
			}
			if (clientCoordinator.getSecurityUserId() == null || clientCoordinator.getSecurityUserId() == 0) {
				clientCoordinator.setSecurityUserId(null);
			}
			if (clientCoordinator.getCoordinatorType().isEmpty()) {
				clientCoordinator.setCoordinatorType(null);
			}
			clientCoordinator.setUpdateDatetime(new Date());
			//Checking Duplicates
			if (clientCoordinatorDto.getDeleted() != 1) {
				duplicate = this.clientCoordinatorDao.checkDuplicateCoOrdinator(clientCoordinatorDto.getClientId(), clientCoordinatorDto.getSecurityUserId());
			}
			if (duplicate > 0 && clientCoordinator.getClientCoordinatorId() == null) {
				clientCoordinatorDto.setMessage("Cannot Save - Coordinator is already added to this Client");
				clientCoordinatorDto.setUpdateCount(-1);
			} else {
				clientCoordinator = this.clientCoordinatorDao.saveOrUpdateClientCoordinator(clientCoordinator);
				BeanUtils.copyProperties(clientCoordinator, clientCoordinatorDto);
			}
			// getting the user based upon securityUserId
			if (clientCoordinatorDto.getDeleted() != 1 && duplicate <= 0) {
				User user = this.clientCoordinatorDao.getUserById(clientCoordinator.getSecurityUserId());
				clientCoordinatorDto.setClientCoordinatorName(user.getLastName() + ApplicationConstants.EMPTY_STRING + user.getFirstName());
				Client client = this.clientCoordinatorDao.getClientById(clientCoordinator.getClientId());
				clientCoordinatorDto.setClientName(client.getClientName());
			}
			return clientCoordinatorDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<UserClientCoordinatorComboDto> getClientCoordinatorComboList() throws Exception {
		logger.info("ClientCoordinatorsServiceImpl -> getClientCoordinatorComboList");
		try {
			List<UserClientCoordinatorComboDto> clientCoordinatorComboDtoList = this.clientCoordinatorDao.getClientCoordinatorComboList();
			return clientCoordinatorComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ClientCoordinatorDto> getClientCoordinatorComboWorkList(final Integer eorId) throws Exception {
		logger.info("ClientCoordinatorServiceImpl -> getClientCoordinatorComboWorkList");
		try {
			List<ClientCoordinatorDto> clientCoordinatorComboList = this.clientCoordinatorDao.getClientCoordinatorComboWorkList(eorId);
			return clientCoordinatorComboList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setClientCoordinatorDao(ClientCoordinatorDao clientCoordinatorDao) {
		this.clientCoordinatorDao = clientCoordinatorDao;
	}

	@Override
	public Integer checkIsClientOnboardedToStudioPlus(Integer clientId) throws Exception {
		return clientCoordinatorDao.checkIsClientOnboardedToStudioPlus(clientId);
	}

	@Override
	public List<StudioPlusClientCoordinatorDto> getStudioPlusClientCoordinatorList(Integer securityUserId)
			throws Exception {
		return clientCoordinatorDao.getStudioPlusClientCoordinatorList(securityUserId);
	}
	
	@Override
	public ClientCoordinatorDto saveOrUpdaeStudioPlusCoordinators(Integer clientId, String clientName, Integer updateUser, ClientCoordinatorDto clientCoordinatorDto, StudioPlusClientCoordinatorDto currentCoordinator) throws Exception {
		Integer isClientOnboardedToStudioPlus = 0;
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "Studio", "ClientCoordinator onBoarding Process Starts", updateUser.toString());
		isClientOnboardedToStudioPlus = this.checkIsClientOnboardedToStudioPlus(clientId);
		try {
			if(isClientOnboardedToStudioPlus != null && isClientOnboardedToStudioPlus.intValue() == 1) {
				FileDataVO fileDataVO = new FileDataVO();
				fileDataVO.setClientId(clientId);
				List<StudioPlusClientCoordinatorDto> coordinatorList = clientService.getStudioPlusUserPermisionList(clientId);
				if(currentCoordinator != null) {
					List<Integer> currentCoordinators = clientCoordinatorDao.getStudioPlusCoordinatorsList(clientId);
					if(!currentCoordinators.contains(currentCoordinator.getUserId()) ||
							(currentCoordinators.contains(currentCoordinator.getUserId()) && clientCoordinatorDto.getDeleted()==1 || clientCoordinatorDto.getDeleted()==0)) {
						int isRepeateCoord = 0;
						for(StudioPlusClientCoordinatorDto coord : coordinatorList) {
							if(coord.getUserId().equals(currentCoordinator.getUserId())) {
								isRepeateCoord = 1;
							}
						}
						if(isRepeateCoord == 0){
							coordinatorList.add(currentCoordinator);
						}
					}
				}
				List<StudioPlusClientCoordinatorDto> addcoordinatorList = coordinatorList.stream().filter(e -> e.getIsAdd()==1)
																				.collect(Collectors.toList());
				commonDao.saveAPILog(methodName, "Studio", "ClientCoordinator to be added"+addcoordinatorList.toString(), updateUser.toString());
				List<StudioPlusClientCoordinatorDto> removecoordinatorList = coordinatorList.stream().filter(e -> e.getIsRemove()==1)
																				.collect(Collectors.toList());
				commonDao.saveAPILog(methodName, "Studio", "ClientCoordinator to be removed"+removecoordinatorList.toString(), updateUser.toString());
				AddMemberToOrgResponse addMemberToOrgResponse =  null;
				RemoveMemberToOrgResponse removeMemberToOrgResponse =  null;
				StringBuilder message = new StringBuilder();
				int counter = 0;
				String projectIds = "";
				
				for(StudioPlusClientCoordinatorDto coordinator : addcoordinatorList) {
					commonDao.saveAPILog(methodName, "Studio", "Adding "+coordinator.getEmail(), updateUser.toString());
					List<ProjectDto> projectList = clientService.getOnboardedToStudioPlusProjectsRemaningForClient(clientId, coordinator.getUserId());
					commonDao.saveAPILog(methodName, "Studio", "Projects to be added to "+coordinator.getEmail()+projectList.toString(), updateUser.toString());
					for(ProjectDto project : projectList) {
						counter+=1;
						fileDataVO.setProjectId(project.getProjectId());
						fileDataVO.setProjectName(project.getProjectName());
						logger.debug("Add User Provision to the folder in Studio+");
						if(counter%30 == 0) {
							fileDataVO.setStudioPlusToken(null);
						}
						try {
							commonDao.saveAPILog(methodName, "Studio", "Adding User to Org Starts", updateUser.toString());
							addMemberToOrgResponse = studioPlusUserService.addUserToOrgProcess(fileDataVO,coordinator);
							commonDao.saveAPILog(methodName, "Studio", "Adding User to Org Complets", updateUser.toString());
							if(addMemberToOrgResponse == null || addMemberToOrgResponse.getErrors() != null){
								message.setLength(0);
								message.append(addMemberToOrgResponse == null ? "Error contacting Studio+. 400 Error."
										: "Error while adding coordinators to folders of the client "+clientName+" for below reason\n");
								for(int i=0; i<addMemberToOrgResponse.getErrors().length; i++) {
									message.append("-  "+addMemberToOrgResponse.getErrors()[i].getMessage()+"\n");
									logger.info(addMemberToOrgResponse.getErrors()[i].getMessage());
								}
								commonDao.saveAPILog(methodName, "Studio", "Not Added to "+project.getProjectName(), updateUser.toString());
								continue;
							}else {
								commonDao.saveAPILog(methodName, "Studio", "Added to "+project.getProjectName(), updateUser.toString());
								clientService.insertStudioPlusUserPermision(fileDataVO,coordinator,updateUser,StudioPlusPermisionEnum.CAPS_SUPERVISOR.getValue());
								projectIds = projectIds+project.getProjectId()+",";
							}
						}catch (Exception e) {
							logger.info("total projs - "+projectList.size()+" | Counter - "+counter);
							if(projectIds.length()>0) {
								//updateClientStudioPlusOnboarededFlag(clientDto.getClientId(), 1);
							}
							this.sendErrorEmail("Error adding coordinators to Studio+ folder", message.toString());
							throw new Exception("Error while adding coordinators - '"+coordinator.getEmail()+", to folders of the client '"+clientName+"'.");
						}
					}
					if(projectIds.length()>0) {
						//updateClientStudioPlusOnboarededFlag(clientDto.getClientId(), 1);
					}
					this.sendEmailToCoordinators(coordinator, clientName);
				}
				
				counter=0;
				projectIds = "";
				for(StudioPlusClientCoordinatorDto coordinator : removecoordinatorList) {
					commonDao.saveAPILog(methodName, "Studio", "Removing "+coordinator.getEmail(), updateUser.toString());
					List<ProjectDto> projectList = clientService.getOnboardedToStudioPlusProjectsForClient(clientId);
					commonDao.saveAPILog(methodName, "Studio", "Projects to be removed from "+coordinator.getEmail()+projectList.toString(), updateUser.toString());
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
							if(removeMemberToOrgResponse == null || removeMemberToOrgResponse.getErrors()!=null) {
								message.setLength(0);
								message.append(removeMemberToOrgResponse == null ? "Error contacting Studio+. 400 Error."
										: "Error while removing coordinators from folders of the client "+clientName+" for below reason \n");
								for(int i=0; i<removeMemberToOrgResponse.getErrors().length; i++) {
									message.append("-  "+removeMemberToOrgResponse.getErrors()[i].getMessage()+"\n");
									logger.info(removeMemberToOrgResponse.getErrors()[i].getMessage());
								}
								commonDao.saveAPILog(methodName, "Studio", " Not Removed from "+project.getProjectName(), updateUser.toString());
								continue;
							}else {
								commonDao.saveAPILog(methodName, "Studio", "Removed from "+project.getProjectName(), updateUser.toString());
								clientService.updateStudioPlusUserPermision(fileDataVO,coordinator,updateUser,StudioPlusPermisionEnum.CAPS_SUPERVISOR.getValue());
								projectIds = projectIds+project.getProjectId()+",";
							}
						}catch (Exception e) {
							if(projectIds.length()>0) {
								//updateClientStudioPlusOnboarededFlag(clientDto.getClientId(), 1);
							}
							logger.info("total projs - "+projectList.size()+" | Counter - "+counter);
							this.sendErrorEmail("Error removing coordinators from Studio+ folder", message.toString());
							throw new Exception("Error while removing coordinator - '"+coordinator.getEmail()+"', from folders of the client - '"+clientName+"'.");
						}
						
					}
					if(projectIds.length()>0) {
						//updateClientStudioPlusOnboarededFlag(clientDto.getClientId(), 1);
					}
					this.sendEmailToCoordinators(coordinator, clientName);
				}
			}
			return clientCoordinatorDto;
		}catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public void sendEmailToCoordinators(StudioPlusClientCoordinatorDto coordinator, String name) {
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
		if(coordinator.getIsAdd()!=null && coordinator.getIsAdd()==1 && !coordinator.isExternalUser()) {
			message.append("Hi,\n\nYou have granted access to the below client folder and all project folders under this client" );
			//message.append("\n"+coordinator.getEmail());
			message.append("\nClient: ").append(name);
		}else if(coordinator.getIsRemove()!=null && coordinator.getIsRemove()==1 && !coordinator.isExternalUser()) {
			subject = "Studio+ Folder Access Removed"+environmentName;
			message.append("Hi,\n\nStudio+ Folder Access Removed for below client folder and all project folders under this client" );
			//message.append("\n"+coordinator.getEmail());
			message.append("\nClient: ").append(name);
		}else if(coordinator.getIsAdd()!=null && coordinator.getIsAdd()==1 && coordinator.isExternalUser()) {
			message.append("Hi,\n\nYou have granted access to the below project folder" );	
			message.append("\nProject: ").append(name);
		}else if(coordinator.getIsRemove()!=null && coordinator.getIsRemove()==1 && coordinator.isExternalUser()) {
			subject = "Studio+ Folder Access Removed"+environmentName;
			message.append("Hi,\n\nStudio+ Folder Access Removed for below project folder" );	
			message.append("\nProject: ").append(name);
		}
		if (environment.getProperty("SKIP_NONPROD_EMAIL") != null
				&& environment.getProperty("NON_PROD_EMAILS") != null
				&& environment.getProperty("SKIP_NONPROD_EMAIL").equalsIgnoreCase("Y") && !coordinator.isExternalUser()) {
			toAddress = environment.getProperty("NON_PROD_EMAILS");
		}
		
		message.append("\n\nThanks\nCapsPay Team");
		emailService.sendEmail(toAddress, ccAddress, subject, message.toString());
		
	}
	
	
	@Override
	public UserDto getUserDetailsById(Integer userId) throws Exception {
		return userService.getUserDetailsById(userId);
	}
	
	@Override
	public void sendErrorEmail(String sub, String message) {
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
	
	public Integer updateCoordinatorsOnProject(Integer clientId, Integer Status) throws Exception {
		
		Integer updateCount;
		try {
			//projectDao.updateCoordinatorsOnProject(clientId, Status);
			updateCount = projectDao.getUpdateCount(clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return updateCount;
	}
}
