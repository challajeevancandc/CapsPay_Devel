package com.capspay.controller.projects;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.controller.common.CommonController;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.dto.combo.PayrollSourceDto;
import com.capspay.dto.eor.UploadBatchFMSDto;
import com.capspay.dto.projects.*;
import com.capspay.dto.timecard.BatchFileUploadDto;
import com.capspay.dto.timecard.TimecardPaidGrossHeaderDto;
import com.capspay.quartz.schedule.CreateOrgServiceV2;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.common.CommonService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.timecard.AutomationTimecardService;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;
import org.apache.commons.lang3.StringEscapeUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.json.simple.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.net.URLEncoder;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;

@RestController
public class BatchController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(BatchController.class);

	@Autowired
	private BatchService batchService;
	
	@Autowired
	Environment environment;
	
	@Autowired
	TimecardDao timecardDao;
	
	@Autowired
	AutomationTimecardService automationTimecardService;
	
	@Autowired
	CommonController commoncontroller;
	
	@Autowired
	CommonService commonService;
	
	@Autowired
	CommonDao commonDao;
	
	@Autowired
	ProjectDao projectDao;
	
	@Autowired
	CreateOrgServiceV2 createOrgServiceV2;

	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;
	
	@Autowired
	EmailService emailService;

	@Autowired
	TimecardService timecardService;

	@Autowired
	BatchDao batchDao;
		
	@RequestMapping(value = "/batchController/getBatchHeaderComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, String batchStatus, String batchType, final Integer isClientUser, Integer userId) throws Exception {
		logger.info("BatchController -> getBatchHeaderComboList");
		batchStatus = escapeHtml(batchStatus);
		batchType = escapeHtml(batchType);
		List<BatchHeaderComboDto> batchHeaderComboDtoList = new ArrayList<BatchHeaderComboDto>();
		try {
			batchHeaderComboDtoList = this.batchService.getBatchHeaderComboList(projectId, batchStatus, batchType, isClientUser, userId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return batchHeaderComboDtoList;
	}
	
	@RequestMapping(value = "/batchController/getBatchHeaderComboByBatchNumber", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Long batchId, final Integer eorId, final Integer clientId) throws Exception {
		logger.info("BatchController -> getBatchHeaderComboByBatchNumber");
		List<BatchHeaderComboDto> batchHeaderComboDtoList = new ArrayList<BatchHeaderComboDto>();
		try {
			batchHeaderComboDtoList = this.batchService.getBatchHeaderComboByBatchNumber(batchId, eorId, clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return batchHeaderComboDtoList;
	}
	
	@RequestMapping(value = "/batchController/getCurrentBatchDetailByBatchId", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchHeaderComboDto> getCurrentBatchDetailByBatchId(final Integer batchId) throws Exception {
		logger.info("batchController -> getCurrentBatchDetailByBatchId");
		List<BatchHeaderComboDto> currentBatchDetailByBatchId = new ArrayList<BatchHeaderComboDto>();
		try {
			currentBatchDetailByBatchId = this.batchService.getCurrentBatchDetailByBatchId(batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return currentBatchDetailByBatchId;
	}

	@RequestMapping(value = "/batchController/getBatchList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchDto> getBatchList(Integer clientId, Integer projectId, String batchStatus, Integer clientUser) throws Exception {
		logger.info("BatchController -> getBatchList");
		batchStatus = escapeHtml(batchStatus);
		List<BatchDto> batchDtoList = new ArrayList<BatchDto>();
		try {
			batchDtoList = this.batchService.getBatchList(clientId, projectId, batchStatus, clientUser);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return batchDtoList;
	}
	
	@RequestMapping(value = "/batchController/getBatchDefaultList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchDefaultDto> getBatchDefaultList(Long batchId) throws Exception {
		logger.info("BatchController -> getBatchDefaultList");
		List<BatchDefaultDto> batchDefaultDtoList = new ArrayList<BatchDefaultDto>();
		try {
			batchDefaultDtoList = this.batchService.getBatchDefaultList(batchId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return batchDefaultDtoList;
	}
	
	@RequestMapping(value = "/batchController/saveOrUpdateBatch", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	BatchDto saveOrUpdateBatch(@RequestBody BatchDto batchDto) throws Exception {
		logger.info("BatchController -> saveOrUpdateBatch");
		try {
			batchDto = encodeClass(BatchDto.class, batchDto);
			String action="";
			if(batchDto.getBatchId() != null && batchDto.getBatchId() >0) {
				action="Update";
			}else {
				action="Add";
			}
			Integer isClientActive = batchService.getClientActiveStatus(batchDto.getProjectId(), batchDto.getClientId());
			if(isClientActive == null || isClientActive == 0 ) {
				batchDto.setMessage("Client is Inactive.");
				return batchDto;
			}
			batchDto = batchService.saveOrUpdateBatch(batchDto);
			if(batchDto.getDeleted()==1){
				action="Delete";
			}
			if (batchDto.getUpdateCount() > 0 || "Add".equals(action) ) {
				Map<String, Object> input = new HashMap<String, Object>();
				input.put("batchId", batchDto.getBatchId());
				input.put("action", action);
				CompletableFuture.runAsync(() -> {
					try {
						payrollModificationsNotifierDao.payrollModificationsNotifier(input);
					} catch (Exception e) {
						logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
					}
				});
			}
			return batchDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@RequestMapping(value = "/batchController/getBatchComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchComboDto> getBatchComboList(Long batchId, Boolean isOpenDiffProject) throws Exception {
		logger.info("BatchController -> getBatchComboList");
		List<BatchComboDto> batchComboDtoList = new ArrayList<BatchComboDto>();
		try {
			batchComboDtoList = this.batchService.getBatchComboList(batchId, isOpenDiffProject);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return batchComboDtoList;
	}
	
	@RequestMapping(value = "/batchController/getPayrollSourceComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<PayrollSourceDto> getPayrollSourceComboList() throws Exception {
		logger.info("BatchController -> getPayrollSourceComboList");
		List<PayrollSourceDto> payrollSourceDtoList = new ArrayList<PayrollSourceDto>();
		try {
			payrollSourceDtoList = this.batchService.getPayrollSourceComboList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return payrollSourceDtoList;
	}
	
	@RequestMapping(value = "/batchController/getWorkListBatchComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchHeaderComboDto> getWorkListBatchComboList(final Integer projectId) throws Exception {
		logger.info("BatchController -> getWorkListBatchComboList");
		List<BatchHeaderComboDto> batchHeaderComboDtoList = new ArrayList<BatchHeaderComboDto>();
		try {
			batchHeaderComboDtoList = this.batchService.getWorkListBatchComboList(projectId);
		} catch (Exception e) {
			throw e;
		}
		return batchHeaderComboDtoList;
	}
	
	@RequestMapping(value = "/batchController/getBatchesLastUpdatedByComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchLastUpdatedByDto> getBatchesLastUpdatedByComboList(String updatedBy) throws Exception {
		logger.info("BatchController -> getBatchesLastUpdatedByComboList");
		updatedBy = escapeHtml(updatedBy);
		List<BatchLastUpdatedByDto> userComboDtoList = new ArrayList<BatchLastUpdatedByDto>();
		try {
			userComboDtoList = this.batchService.getBatchesLastUpdatedByComboList(updatedBy);
		} catch (Exception e) {
			throw e;
		}
		return userComboDtoList;
	}
	
	public void setBatchService(BatchService batchService) {
		this.batchService = batchService;
	}
	
	@RequestMapping(value = "/batchController/uploadBatchFileToFMS", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public JSONObject uploadBatchFileToFMS(@RequestParam("fileList") MultipartFile file, HttpServletResponse response, @RequestParam("batchId") Long batchId, @RequestParam("createdBy") Integer createdBy, AuthResponse authResponse,Integer projectId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "payRollBackUPUpload", "upload Batch File To FMS",null);
		JSONObject jsonVo = new JSONObject();
		try{
			String fileName=file.getOriginalFilename();
			BatchFileUploadDto batchFileUploadDto = new BatchFileUploadDto();
			batchFileUploadDto.setBatchId(batchId);
			batchFileUploadDto.setFile(file);
			batchFileUploadDto.setFileName(fileName);
			batchFileUploadDto.setCreatedBy(createdBy);
			batchFileUploadDto.setProjectId(projectId);
			jsonVo =batchService.uploadToFMSPayrollBackupTemplate(batchFileUploadDto);
		}catch (Exception e) {
			commonDao.saveAPILog(methodName, "payRollBackUPUpload", "Error Occured in upload Batch File To FMS "+ExceptionUtils.getStackTrace(e),createdBy+"");
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return jsonVo;
	}

	@RequestMapping(value = "/batchController/getBatchStatusByBatchId", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	String getBatchStatusByBatchId(Long batchId) throws Exception {
		return batchService.getBatchStatusByBatchId(batchId);
	}

	@RequestMapping(value = "/batchController/getBatchGrossDefaultList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchGrossDefaultHeaderDto> getBatchGrossDefaultList(Long batchId) throws Exception {
		return batchService.getBatchGrossDefaultList(batchId);
	}

	@RequestMapping(value = "/batchController/saveOrUpdateBatchGrossHeader", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	BatchGrossDefaultDetailDto saveOrUpdateBatchGrossHeader(@RequestBody BatchGrossDefaultDetailDto batchGrossDefaultDetailDto) throws Exception {
		return batchService.saveOrUpdateBatchGrossHeader(batchGrossDefaultDetailDto);
	}
	@RequestMapping(value = "/batchController/getOrganizationDetailsByBatchId", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	FileDataVO getBatchDetailsByOrgid(Long batchId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "createUpdateOrg", "uploading Batch Files To FMS starts" + batchId, null);
		FileDataVO fileDataVO = new FileDataVO();
		Integer clientOrgId = null;
		Integer projectOrgId = null;
		try {
			UploadBatchFMSDto uploadBatchFMSDto = commonService.getBatchFileMetaData(batchId);
			if(uploadBatchFMSDto!=null) {
				clientOrgId = CommonUtil.nullCheck(uploadBatchFMSDto.getClientOrgId());
				projectOrgId = CommonUtil.nullCheck(uploadBatchFMSDto.getProjectOrgId());
				fileDataVO.setProjectId(uploadBatchFMSDto.getProjectId());
				fileDataVO.setBatchId(uploadBatchFMSDto.getBatch());
				fileDataVO.setClientOrganizationId(uploadBatchFMSDto.getClientOrgId());
				fileDataVO.setDestinationSourceId(0);
				fileDataVO.setProjectName(StringEscapeUtils.escapeHtml4(uploadBatchFMSDto.getProjectName()));
				fileDataVO.setClientName(StringEscapeUtils.escapeHtml4(uploadBatchFMSDto.getClientName()));
				fileDataVO.setClientId(uploadBatchFMSDto.getClientId());
				fileDataVO.setProjectOrganizationId(uploadBatchFMSDto.getProjectOrgId());
				fileDataVO.setDefaultOrganizationId(String.valueOf(uploadBatchFMSDto.getProjectOrgId()));
				fileDataVO.setClientParentId(uploadBatchFMSDto.getParentClientId());
				fileDataVO.setClientParentOrgId(uploadBatchFMSDto.getParentClientOrgId());
				fileDataVO.setClientParentName(StringEscapeUtils.escapeHtml4(uploadBatchFMSDto.getParentClientName()));
				fileDataVO.setIsClientRequest(true);
				fileDataVO.setIsProjectRequest(true);
				fileDataVO.setJobType("PRBKP");
				if(CommonUtil.nullCheck(clientOrgId)==0 || CommonUtil.nullCheck(projectOrgId)==0) {
					fileDataVO = createOrgServiceV2.createOrg(fileDataVO, null);
					fileDataVO.setClientOrganizationId(fileDataVO.getClientOrganizationId());
					fileDataVO.setProjectOrganizationId(fileDataVO.getProjectOrganizationId());
				}
			}else{
				commonDao.saveAPILog(methodName, "createUpdateOrg", "Error occurred in batch upload, No Data found for batchId : " +batchId, null);
				throw new Exception("No Data found for batchId- " +batchId);
			}
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
			commonDao.saveAPILog(methodName, "createUpdateOrgFails", "Error occurred in batch upload : " + batchId + "" + ExceptionUtils.getStackTrace(e), null);
			throw e;
		}
		if(CommonUtil.nullCheck(fileDataVO.getClientOrganizationId())==0 || CommonUtil.nullCheck(fileDataVO.getProjectOrganizationId())==0) {
			commonDao.saveAPILog(methodName, "createUpdateOrgFails", "Error occurred in batch upload, clientOrgId/projectOrgId is not found  " + batchId, null);
			throw new Exception("Error occurred in batch upload, clientOrgId/projectOrgId is not found ");
		}else{
			return	fileDataVO;
		}

	}

	@RequestMapping(value = "/batchController/saveOrUpdateBatchDefaultDetail", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchGrossDefaultHeaderDto> saveOrUpdateBatchDefaultDetail(@RequestBody List<BatchGrossDefaultsDto> batchGrossDefaultsDto) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		if (!batchGrossDefaultsDto.isEmpty() && batchGrossDefaultsDto != null) {
			commonDao.saveAPILog(methodName, "saveOrUpdateBatchDefaultDetail", "Saving Batch defaults with batchId" + batchGrossDefaultsDto.get(0).getBatchId(), batchGrossDefaultsDto.get(0).getUpdatedBy().toString());
		}
		List<BatchGrossDefaultHeaderDto> batchDefaultsDto = new ArrayList<BatchGrossDefaultHeaderDto>();
		try {
			batchService.saveOrUpdateBatchDefaultDetail(batchGrossDefaultsDto);
			batchDefaultsDto = batchService.getBatchGrossDefaultList(batchGrossDefaultsDto.get(0).getBatchId());
			List<TimecardPaidGrossHeaderDto> timecardPaidGrossHeaderDtos = batchService.checkForExistingTimecards(batchGrossDefaultsDto.get(0).getBatchId());
			if (timecardPaidGrossHeaderDtos != null && !timecardPaidGrossHeaderDtos.isEmpty()) {
				for (TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto : timecardPaidGrossHeaderDtos) {
					timecardPaidGrossHeaderDto.setUpdateUser(batchGrossDefaultsDto.get(0).getUpdatedBy());
				}
				batchDefaultsDto.get(0).setTimecardPaidGrossHeaderDtos(timecardPaidGrossHeaderDtos);
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "saveOrUpdateBatchDefaultDetail", "Error occurred in batch Defaults Create/Update for the " + batchGrossDefaultsDto.get(0).getBatchId(), batchGrossDefaultsDto.get(0).getUpdatedBy().toString());
			throw new Exception("Error occurred in batch Defaults Create/Update");
		}
		return batchDefaultsDto;
	}

	@RequestMapping(value = "/batchController/deleteBatchDefaultDetail", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchGrossDefaultsDto> deleteBatchGrossDefaultDetail(@RequestBody List<BatchGrossDefaultsDto> batchGrossDefaultsDto) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		if (!batchGrossDefaultsDto.isEmpty() && batchGrossDefaultsDto != null) {
			commonDao.saveAPILog(methodName, "deleteBatchDefaultDetail", "Deleting Batch defaults with batchId" + batchGrossDefaultsDto.get(0).getBatchId(), batchGrossDefaultsDto.get(0).getUpdatedBy().toString());
		}
		try {
			batchService.deleteBatchGrossDefaults(batchGrossDefaultsDto);
			List<BatchGrossDefaultHeaderDto> batchDefaultsDto = batchService.getBatchGrossDefaultList(batchGrossDefaultsDto.get(0).getBatchId());
			if (batchDefaultsDto.isEmpty()) {
				List<TimecardPaidGrossHeaderDto> timecardPaidGrossHeaderDtoList = batchDao.checkForExistingTimecards(batchGrossDefaultsDto.get(0).getBatchId());
				for (TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto : timecardPaidGrossHeaderDtoList) {
					timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, 6);
				}
			}
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "deleteBatchDefaultDetail", "Error occurred in batch Defaults Delete for the " + batchGrossDefaultsDto.get(0).getBatchId(), batchGrossDefaultsDto.get(0).getUpdatedBy().toString());
			throw new Exception("Error occurred in batch Defaults Delete");
		}
		return batchGrossDefaultsDto;
	}

	@RequestMapping(value = "/batchController/updatePaidGrossForTimecards", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody List<TimecardPaidGrossHeaderDto> updatePaidGrossForTimecards(@RequestBody List<TimecardPaidGrossHeaderDto> timecardPaidGrossHeaderDtos) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		if (!timecardPaidGrossHeaderDtos.isEmpty() && timecardPaidGrossHeaderDtos != null) {
			commonDao.saveAPILog(methodName, "updatePaidGrossForTimecards", "Updating Timecards after regenrating the batch default" + timecardPaidGrossHeaderDtos.get(0).getBatchId(), "");
		}
		try {
			batchService.updatePaidGrossForTimecards(timecardPaidGrossHeaderDtos);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName, "updatePaidGrossForTimecards", "Error occurred in updating Timecards after regenrating the batch default" + timecardPaidGrossHeaderDtos.get(0).getBatchId(), "");
			throw new Exception("Error occurred in updating Timecards after regenrating the batch default");
		}
		return timecardPaidGrossHeaderDtos;
	}
}
