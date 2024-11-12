package com.capspay.controller.client;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.*;
import java.util.concurrent.CompletableFuture;

import javax.annotation.Nullable;
import javax.servlet.http.HttpServletRequest;

import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.model.client.Client;
import com.capspay.quartz.schedule.vo.FileDataVO;
import org.apache.commons.lang3.StringUtils;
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
import com.capspay.dto.security.UserDto;
import com.capspay.service.client.ClientService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.EmailService;
import com.capspay.utils.ResponseList;
import com.capspay.controller.common.CommonController;
import com.capspay.dao.client.ClientDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.quartz.schedule.CreateOrgServiceV2;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.utils.CommonUtil;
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
	Environment environment;
	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;

	@Autowired(required = true)
	CreateOrgServiceV2 createOrgServiceV2;

	@Autowired(required = true)
	CommonController commonController;

	@Autowired(required = true)
	CommonDao commonDao;

	@Autowired(required = true)
	ClientDao clientDao;

	/**
	 * To get the Clients combo list for Clients page (admin's client section)
	 */

	@RequestMapping(value = "/clientController/clientHeaderComboList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<ClientHeaderComboDto> getClientHeaderComboList(Integer eorId, Integer clientId, String clientName) throws Exception {
		logger.info("ClientController -> getClientHeaderComboList");
		clientName = escapeHtml(clientName);
		clientName = unescapeHtml(clientName);
		return this.clientService.getClientHeaderComboList(eorId, clientId, clientName);
	}

	@RequestMapping(value = "/clientsController/getClientsList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<List<ClientDto>> getClientsLists(@RequestParam @Nullable Integer clientId, @RequestParam Integer eorId, @RequestParam Integer page, @RequestParam Integer startIndex, @RequestParam Integer pageSize,
												  @RequestParam String sortColumn, @RequestParam String sortOrder, String filter) {
		logger.info("ClientController -> getClientsLists");
		try {
			sortOrder = escapeHtml(sortOrder);
			sortColumn = escapeHtml(sortColumn);
			filter = escapeHtml(filter);
			filter = unescapeHtml(filter);
			List<ClientDto> clientDtoList = this.clientService.getClientLists(eorId, clientId, page, startIndex, pageSize, sortColumn, sortOrder, filter);
			Integer totalRecords = this.clientService.getTotalClients(eorId, clientId, filter);
			ResponseList<List<ClientDto>> response = new ResponseList<List<ClientDto>>(clientDtoList, totalRecords, true);
			return response;
		} catch (Exception e) {
			return new ResponseList<List<ClientDto>>(null, 0, false);
		}
	}

	// For adding/Updating/Deleting(means just update deleted column) Clients data
	@RequestMapping(value = "/clientsController/saveOrUpdateClients", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientDto saveOrUpdateClients(@RequestBody ClientDto clientDto) throws Exception {

		logger.info("clientController -> saveOrUpdateClients");
		clientDto = encodeClass(ClientDto.class, clientDto);
		ClientDto studioClientDto = null;
		int updateCount;
		String action = "";
		if (clientDto.getDeleted() != null && clientDto.getDeleted() == 1 && clientDto.getClientId() == 8289) {
			throw new Exception("All external app service accounts are linked to this client, so this client deletion is not allowed");
		}
		if (clientDto.getDeleted() != null && clientDto.getDeleted() == 1) {
			boolean status = clientService.checkClientHasChilds(clientDto);
			if (status) {
				throw new Exception("You can not delete this client, because it is having child clients");
			}
		}
		if (clientDto.getPayPeriodStartDate() == null || clientDto.getPayPeriodStartDate().isEmpty()) {
			clientDto.setPayPeriodStartDate(null);
		}
		if (clientDto.getOriginalSetupDate() == null || clientDto.getOriginalSetupDate().isEmpty()) {
			clientDto.setOriginalSetupDate(null);
		}
		Integer isNewClient = 0;
		if (clientDto.getClientId() == null) {
			isNewClient = 1;
			action = "Add";
		} else {
			action = "Update";
		}

		if (environment.getProperty("STUDIO_CLIENT") != null && !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
			if (!(clientDto.getIsOnboardedToStudioPlus() == 0 && isNewClient == 1)) {
				try {
					//studioClientDto=clientService.createFoldersForProjectsOnStudioPlus(clientDto);
					//clientDto.setUpdateCount(studioClientDto.getUpdateCount());
					//clientDto=clientService.addUserProvisionToFolders(clientDto);
				} catch (Exception e) {
					String msg = StringUtils.isNotBlank(e.getMessage()) ? e.getMessage() :
							"Error while creating folders on Studio+ for client/while adding coordinators to the folders for client " + clientDto.getClientName();
					throw new Exception(msg);
				}
			}
		} else {
			logger.debug("Studio Plus Properties are not configured");
		}
		clientDto = this.clientService.saveOrUpdateClient(clientDto);
		/*if(studioClientDto!=null) {
			clientDto.setIsOnboardedToStudioPlus(studioClientDto.getIsOnboardedToStudioPlus());
		}else {
			updateCount=clientService.updateClientStudioPlusOnboarededFlag(clientDto.getClientId(), 0);
			clientDto.setUpdateCount(updateCount);
		}*/
		if (clientDto.getDeleted() == 1) {
			action = "Delete";
		}
		if (clientDto.getClientId() != null && clientDto.getClientId() > 0) {
			Map<String, Object> input = new HashMap<String, Object>();
			input.put("client_id", clientDto.getClientId());
			input.put("userId", clientDto.getUpdateUser());
			input.put("action", action);
			CompletableFuture.runAsync(() -> {
				try {
					payrollModificationsNotifierDao.payrollModificationsNotifier(input);
				} catch (Exception e) {
					logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				}
			});
		}
		return clientDto;
	}

	@RequestMapping(value = "/clientsController/getCurrentClientDetailByClientId", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<ClientHeaderComboDto> getCurrentClientDetailByClientId(final Integer clientId, final Integer userId, HttpServletRequest request) throws Exception {
		logger.info("clientController -> getCurrentClientDetailByClientId");
		List<ClientHeaderComboDto> response = new ArrayList<ClientHeaderComboDto>();
		if (userId == null) {
			return response;
		}
		return clientService.getCurrentClientDetailByClientId(clientId, userId);
	}

	@RequestMapping(value = "/clientsController/getClientItemSelectorList", method = RequestMethod.GET, headers = "Accept=application/json")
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

	@RequestMapping(value = "/clientsController/getClientParentList", method = RequestMethod.GET, headers = "Accept=application/json")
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

	@RequestMapping(value = "/clientController/clientClientTkComboList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<ClientTKComboDto> getClientTkComboList(Integer eorId, Integer clientId, String clientName) throws Exception {
		logger.info("ClientController -> getClientTkComboList");
		clientName = escapeHtml(clientName);
		clientName = unescapeHtml(clientName);
		return this.clientService.getClientTkComboList(eorId, clientId, clientName);
	}

	@RequestMapping(value = "/clientController/getProdCoNumbers", method = RequestMethod.GET, headers = "Accept=application/json")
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

	@RequestMapping(value = "/clientController/createOrUpdateClientFMSOrg", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public void createOrUpdateClientFMSOrg(@RequestParam Integer clientId) throws Exception {
		//client create/update org
		String  jobType= "client", paramId = clientId.toString(),methodName= new Throwable().getStackTrace()[0].getMethodName();
		AuthResponse authResp = commonController.fmsAuthentication(jobType);
		if(authResp==null){
			commonDao.saveAPILog(methodName,paramId, "no auth response found for client "+clientId,"");
			return;
			//throw new Exception("no auth response found for client "+clientId);
		}
		FileDataVO fileDataVO = new FileDataVO();
		fileDataVO = clientDao.getClientFMSOrgDetailsByClientId(clientId);
		if(fileDataVO==null){
			commonDao.saveAPILog(methodName,paramId, "error in getting project details for client "+paramId+" errorMessage " ,"");
			return;
			//throw new Exception("no data found for client "+clientId);
		}
		fileDataVO.setJobType(jobType);
		fileDataVO.setIsClientRequest(true);
		try {
			createOrgServiceV2.createOrg(fileDataVO, authResp);
		} catch (Exception e) {
			logger.error("error in creating Org for client " + paramId + " errorMessage " + e.getMessage());
			commonDao.saveAPILog(methodName,paramId, "error in creating Org for client " + paramId + " errorMessage " + e.getMessage(),fileDataVO.getCreatedBy()+"");
		}
	}
}
