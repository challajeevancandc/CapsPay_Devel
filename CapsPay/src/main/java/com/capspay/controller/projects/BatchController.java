package com.capspay.controller.projects;

import com.capspay.Kafka.service.ActionType;
import com.capspay.Kafka.service.BatchEventProducerFPSProxy;
import com.capspay.controller.ErrorHandlingController;
import com.capspay.controller.common.CommonController;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.common.PayrollModificationsNotifierDao;
import com.capspay.dao.projects.BatchDao;
import com.capspay.dao.timecard.HourTimecardDao;
import com.capspay.dto.batch.BatchEventDto;
import com.capspay.dto.combo.ArrivalMethodDto;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.dto.combo.PayrollSourceDto;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.UploadBatchFMSDto;
import com.capspay.dto.projects.BatchDefaultDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.dto.projects.BatchGrossDefaultDetailDto;
import com.capspay.dto.projects.BatchGrossDefaultHeaderDto;
import com.capspay.dto.projects.BatchGrossDefaultsDto;
import com.capspay.dto.projects.BatchLastUpdatedByDto;
import com.capspay.dto.projects.MporOtApprovalStatusDto;
import com.capspay.dto.timecard.BatchFileUploadDto;
import com.capspay.dto.timecard.TimecardPaidGrossHeaderDto;
import com.capspay.model.common.Note;
import com.capspay.quartz.schedule.CreateOrgServiceV2;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.common.CommonService;
import com.capspay.service.common.NoteService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.timecard.AutomationTimecardService;
import com.capspay.service.timecard.HourTimecardService;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;

import java.util.ArrayList;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import javax.servlet.http.HttpServletResponse;
import org.apache.commons.lang3.StringEscapeUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.json.simple.JSONObject;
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
import org.springframework.web.multipart.MultipartFile;

@RestController
public class BatchController extends ErrorHandlingController  {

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
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;
    
    @Autowired
	CreateOrgServiceV2 createOrgServiceV2;
	
    @Autowired
	EmailService emailService;

	@Autowired
	TimecardService timecardService;

	@Autowired
	BatchDao batchDao;

	@Autowired
	BatchEventProducerFPSProxy batchEventProducerFPSProxy;

	@Autowired
	NoteService noteService;

	@Autowired
	HourTimecardDao hourTimecardDao;

	@Autowired
	HourTimecardService hourTimecardService;
	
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
			if (batchDto.getNotes() != null && !batchDto.getNotes().isEmpty() && CommonUtil.nullCheck(batchDto.getBatchId()) != 0 && "Add".equals(action)) {
				NoteDto note = new NoteDto();
				note.setDeleted(0);
				note.setNote(batchDto.getNotes());
				note.setParentTable("BAT");
				note.setUpdateCount(0);
				note.setUpdateUser(batchDto.getUpdateUser());
				note.setParentKey(batchDto.getBatchId());
				note.setIsShowOnInvoice(1);
				noteService.saveOrUpdateNote(note);
			}
			if(batchDto.getDeleted()==1){
				action="Delete";
			}
			if (batchDto.getUpdateCount() > 0 || "Add".equals(action) ) {
				BatchEventDto batchEventDto = new BatchEventDto(batchDto.getBatchId());
				batchEventProducerFPSProxy.sendEvent(batchEventDto, ActionType.resolve(action));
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
		try {
			String fileName=file.getOriginalFilename();
			BatchFileUploadDto batchFileUploadDto = new BatchFileUploadDto();
			batchFileUploadDto.setBatchId(batchId);
			batchFileUploadDto.setFile(file);
			batchFileUploadDto.setFileName(fileName);
			batchFileUploadDto.setCreatedBy(createdBy);
			batchFileUploadDto.setProjectId(projectId);
			jsonVo =batchService.uploadToFMSPayrollBackupTemplate(batchFileUploadDto);
		} catch (Exception e) {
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

	@RequestMapping(value = "/batchController/saveOrUpdateBatchDefaultDetail", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchGrossDefaultHeaderDto> saveOrUpdateBatchDefaultDetail(@RequestBody List<BatchGrossDefaultsDto> batchGrossDefaultsDto) throws Exception {
		batchService.saveOrUpdateBatchDefaultDetail(batchGrossDefaultsDto);
		List<BatchGrossDefaultHeaderDto> batchDefaultsDto = new ArrayList<BatchGrossDefaultHeaderDto>();

		batchDefaultsDto = batchService.getBatchGrossDefaultList(batchGrossDefaultsDto.get(0).getBatchId());
		List<TimecardPaidGrossHeaderDto> timecardPaidGrossHeaderDtos = batchService.checkForExistingTimecards(batchGrossDefaultsDto.get(0).getBatchId());
		if(timecardPaidGrossHeaderDtos!=null && !timecardPaidGrossHeaderDtos.isEmpty()) {
			for (TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto: timecardPaidGrossHeaderDtos) {
				timecardPaidGrossHeaderDto.setUpdateUser(batchGrossDefaultsDto.get(0).getUpdatedBy());
				hourTimecardService.deleteExistingGrosses(timecardPaidGrossHeaderDto.getTimecardHeaderId());
			}
			batchDefaultsDto.get(0).setTimecardPaidGrossHeaderDtos(timecardPaidGrossHeaderDtos);
		}
		return batchDefaultsDto;
	}
	@RequestMapping(value = "/batchController/deleteBatchDefaultDetail", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchGrossDefaultsDto> deleteBatchGrossDefaultDetail(@RequestBody List<BatchGrossDefaultsDto> batchGrossDefaultsDto) throws Exception {
		batchService.deleteBatchGrossDefaults(batchGrossDefaultsDto);
		List<BatchGrossDefaultHeaderDto> batchDefaultsDto = batchService.getBatchGrossDefaultList(batchGrossDefaultsDto.get(0).getBatchId());
		if(batchDefaultsDto.isEmpty()) {
			List<TimecardPaidGrossHeaderDto> timecardPaidGrossHeaderDtoList = batchDao.checkForExistingTimecards(batchGrossDefaultsDto.get(0).getBatchId());
			for (TimecardPaidGrossHeaderDto timecardPaidGrossHeaderDto : timecardPaidGrossHeaderDtoList) {
				timecardService.updateTimeCardStatus(timecardPaidGrossHeaderDto, 6);
			}
		}
		return batchGrossDefaultsDto;
	}
	@RequestMapping(value = "/batchController/updatePaidGrossForTimecards", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody List<TimecardPaidGrossHeaderDto> updatePaidGrossForTimecards(@RequestBody List<TimecardPaidGrossHeaderDto> timecardPaidGrossHeaderDtos) throws Exception {
		batchService.updatePaidGrossForTimecards(timecardPaidGrossHeaderDtos);
		return timecardPaidGrossHeaderDtos;
	}
	@RequestMapping(value = "/batchController/getIsTimecardsAvailable", method = RequestMethod.POST,headers = "Accept=application/json")
	Integer getIsTimecardsAvailable( Long batchId) throws Exception {
		return batchService.getIsTimecardsAvailable(batchId);
	}

	@RequestMapping(value = "/batchController/getFilesUploadedToFMS", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody List<Map<String, Object>> getFilesUploadedToFMS(Long batchId) throws Exception {
		List<Map<String, Object>> result = new ArrayList<>();
		result = batchService.getFilesUploadedToFMS(batchId);
		return result;
	}

	@RequestMapping(value = "/batchController/getArrivalMethodComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ArrivalMethodDto> getArrivalMethodComboList() throws Exception {
		logger.info("BatchController -> getArrivalMethodComboList");
		List<ArrivalMethodDto> arrivalMethodDtoList = new ArrayList<ArrivalMethodDto>();
		try {
			arrivalMethodDtoList = this.batchService.getArrivalMethodComboList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return arrivalMethodDtoList;
	}

	@RequestMapping(value = "/batchController/updateTaxFrequenciesForTimecards", method = RequestMethod.POST,headers = "Accept=application/json")
	void updateTaxFrequenciesForTimecards(Long batchId, String taxFrequency) throws Exception {
		batchService.updateTaxFrequenciesForTimecards(batchId, taxFrequency);
	}

	@RequestMapping(value = "/batchController/calculateDueDate", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody String calculateDueDate(String arrivalDate, String arrivalTime) throws Exception {
		String dueDate = this.batchService.calculateDueDate(arrivalDate, arrivalTime);
		return StringEscapeUtils.escapeHtml4(dueDate);
	}
	@RequestMapping(value = "/batchController/updateCheckPrintDateForInvoices", method = RequestMethod.POST,headers = "Accept=application/json")
	void updateCheckPrintDateForInvoices(Long batchId, String checkPrintDate) throws Exception {
		List<Long> batchIds = new ArrayList<>();
		batchIds.add(batchId);
		batchService.updateCheckPrintDate(batchIds, checkPrintDate, 1);
	}

	@RequestMapping(value = "/batchController/getIsStandardTimeData", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer getIsStandardTimeData(@RequestParam Integer projectId) throws Exception {
		logger.info("projectController -> getIsStandardTimeData");
		try {
			return batchService.getIsStandardTimeData(projectId);
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/batchController/isLineProducerAndMpApproved", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	MporOtApprovalStatusDto isLineProducerAndMpApproved(@RequestParam Integer projectId) throws Exception {
		logger.info("batchService -> isLineProducerAndMpApproved");
		try {
			return batchService.isLineProducerAndMpApproved(projectId);
		} catch (Exception e) {
			throw e;
		}
	}
}
