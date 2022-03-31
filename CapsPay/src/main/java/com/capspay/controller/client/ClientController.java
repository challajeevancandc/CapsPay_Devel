package com.capspay.controller.client;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.List;
import java.util.ResourceBundle;

import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.client.ClientDto;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.combo.ClientProdCoHierarchyDto;
import com.capspay.dto.combo.ClientTKComboDto;
import com.capspay.service.client.ClientService;
import com.capspay.utils.EmailService;
import com.capspay.utils.ResponseList;

/**
 * Client Controller handles all CRUD operations for the client screen. 
 * It loads all client information for the client combo
 * 
 * @author svangara
 * 
 */
@RestController
public class ClientController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ClientController.class);

	@Autowired
	private ClientService clientService;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	Environment environment;

	/**
	 * To get the Clients combo list for Clients page (admin's client section)
	 */

	@RequestMapping(value = "/clientController/clientHeaderComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientHeaderComboDto> getClientHeaderComboList(Integer eorId, Integer clientId, String clientName) throws Exception {
		logger.info("ClientController -> getClientHeaderComboList");
		clientName = escapeHtml(clientName);
		clientName = unescapeHtml(clientName);
		return this.clientService.getClientHeaderComboList(eorId, clientId, clientName);
	}
	
	@RequestMapping(value = "/clientsController/getClientsList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<List<ClientDto>> getClientsLists(@RequestParam Integer clientId, @RequestParam Integer eorId, @RequestParam Integer page, @RequestParam Integer startIndex, @RequestParam Integer pageSize, 
				@RequestParam String sortColumn, @RequestParam String sortOrder,  String filter) {
		logger.info("ClientController -> getClientsLists");
		try {
			sortOrder = escapeHtml(sortOrder);
			sortColumn = escapeHtml(sortColumn);
			filter = escapeHtml(filter);
			filter = unescapeHtml(filter);
			List<ClientDto> clientDtoList = this.clientService.getClientLists(eorId, clientId, page, startIndex, pageSize, sortColumn, sortOrder, filter);
			Integer totalRecords = this.clientService.getTotalClients(eorId,clientId, filter);
			ResponseList<List<ClientDto>> response = new ResponseList<List<ClientDto>>(clientDtoList, totalRecords, true);
			return response;
		} catch (Exception e) {
			return new ResponseList<List<ClientDto>>(null, 0, false);
		}
	}
	
	// For adding/Updating/Deleting(means just update deleted column) Clients data
	@RequestMapping(value = "/clientsController/saveOrUpdateClients", method = RequestMethod.POST)
	public @ResponseBody
	ClientDto saveOrUpdateClients(@RequestBody ClientDto clientDto)  throws Exception {
		logger.info("clientController -> saveOrUpdateClients");
		clientDto = encodeClass(ClientDto.class, clientDto);
		if(clientDto.getDeleted() != null && clientDto.getDeleted() == 1) {
			boolean status = clientService.checkClientHasChilds(clientDto);
			if(status) {
				throw new Exception("You can not delete this client, because it is having child clients");
			}
		}
		if(clientDto.getPayPeriodStartDate() == null || clientDto.getPayPeriodStartDate().isEmpty()) {
			clientDto.setPayPeriodStartDate(null);
		}
		if(clientDto.getOriginalSetupDate() == null || clientDto.getOriginalSetupDate().isEmpty()) {
			clientDto.setOriginalSetupDate(null);
		}
		Integer isNewClient = 0;
		if(clientDto.getClientId() == null) {
			isNewClient = 1;
		}
		if(environment.getProperty("STUDIO_CLIENT") != null && !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
			if(!(clientDto.getIsOnboardedToStudioPlus() == 0 && isNewClient == 1)) {
				try {
					studioClientDto=clientService.createFoldersForProjectsOnStudioPlus(clientDto);
					clientDto.setUpdateCount(studioClientDto.getUpdateCount());
					clientDto=clientService.addUserProvisionToFolders(clientDto);
				}catch (Exception e) {
					String msg = StringUtils.isNotBlank(e.getMessage()) ? e.getMessage() : 
						"Error while creating folders on Studio+ for client/while adding coordinators to the folders for client "+clientDto.getClientName();
					throw new Exception(msg);
				}
			}
		}else {
			logger.info("Studio Plus Properties are not configured");
		}
		clientDto = this.clientService.saveOrUpdateClient(clientDto);
		if(studioClientDto!=null) {
			clientDto.setIsOnboardedToStudioPlus(studioClientDto.getIsOnboardedToStudioPlus());
		}else {
			updateCount=clientService.updateClientStudioPlusOnboarededFlag(clientDto.getClientId(), 0);
			clientDto.setUpdateCount(updateCount);
		}
		return clientDto;
	}
	
	private void sendEmailToCoordinators(ClientDto clientDto) throws Exception {
		List<StudioPlusClientCoordinatorDto> coordinatorList = clientService.getclientCoordinatorList(clientDto.getClientId());
		List<ProjectDto> projectList = clientService.getOnboardedToStudioPlusProjectsForClient(clientDto.getClientId());
		if(!(coordinatorList.isEmpty() || projectList.isEmpty())) {
			StringBuilder toAddresses = new StringBuilder();
			for(StudioPlusClientCoordinatorDto clientCoordinatorDto : coordinatorList){
				toAddresses.append(clientCoordinatorDto.getEmail()+",");
			}
			toAddresses.deleteCharAt(toAddresses.length() - 1);
			String toAddress = toAddresses.toString();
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
				message.append("\nClient: ").append(clientDto.getClientName());
			}else if(clientDto.getIsOnboardedToStudioPlus()!=null && clientDto.getIsOnboardedToStudioPlus()==0) {
				subject = "Studio+ Folder Access Removed"+environmentName;
				message.append("Hi,\n\nStudio+ Folder Access Removed for below client folder and all project folders under this client" );
				message.append("\nClient: ").append(clientDto.getClientName());
			}
			if (environment.getProperty("SKIP_NONPROD_EMAIL") != null
					&& environment.getProperty("NON_PROD_EMAILS") != null
					&& environment.getProperty("SKIP_NONPROD_EMAIL").equalsIgnoreCase("Y")) {
				toAddress = environment.getProperty("NON_PROD_EMAILS");
			}
			message.append("\n\nThanks\nCapsPay Team");
			emailService.sendEmail(toAddress, ccAddress, subject, message.toString());
		}
	}

	@RequestMapping(value = "/clientsController/getCurrentClientDetailByClientId", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientHeaderComboDto> getCurrentClientDetailByClientId(final Integer clientId) throws Exception {
		logger.info("clientController -> getCurrentClientDetailByClientId");
		return clientService.getCurrentClientDetailByClientId(clientId);
	}

	@RequestMapping(value = "/clientsController/getClientItemSelectorList", method = RequestMethod.GET)
	@ResponseBody
	public List<ClientComboDto> getClientItemSelectorList(Integer eorId) throws Exception {
		logger.info("ClientController -> getClientItemSelectorList");
		List<ClientComboDto> clientComboDtoList = null;
		try {
			clientComboDtoList = clientService.getClientItemSelectorList(eorId);
			return clientComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/clientsController/getClientParentList", method = RequestMethod.GET)
	@ResponseBody
	public List<ClientComboDto> getClientParentList(Integer eorId) throws Exception {
		logger.info("ClientController -> getClientParentList");
		List<ClientComboDto> clientComboDtoList = null;
		try {
			clientComboDtoList = clientService.getClientParentList(eorId);
			return clientComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/clientController/clientClientTkComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientTKComboDto> getClientTkComboList(Integer eorId, Integer clientId, String clientName) throws Exception {
		logger.info("ClientController -> getClientTkComboList");
		clientName = escapeHtml(clientName);
		clientName = unescapeHtml(clientName);
		return this.clientService.getClientTkComboList(eorId, clientId, clientName);
	}
	
	@RequestMapping(value = "/clientController/getProdCoNumbers", method = RequestMethod.GET)
	@ResponseBody
	public List<ClientProdCoHierarchyDto> getProdCoNumbers(Integer clientId, Long ccProdCo) throws Exception {
		logger.info("ClientController -> getProdCoNumbers");
		try {
			return clientService.getProdCoNumbers(clientId, ccProdCo);
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setClientService(ClientService clientService) {
		this.clientService = clientService;
	}
		
}
