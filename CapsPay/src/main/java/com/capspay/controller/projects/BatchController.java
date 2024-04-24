package com.capspay.controller.projects;

import java.net.URLEncoder;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.text.SimpleDateFormat;
import java.util.ResourceBundle;
import java.util.Date;

import javax.servlet.http.HttpServletResponse;

import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.dto.projects.*;
import com.capspay.dto.timecard.BatchFileUploadDto;
import com.capspay.model.projects.BatchGrossDefaults;
import org.apache.commons.lang.StringEscapeUtils;
import org.apache.http.HttpResponse;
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

import com.capspay.controller.ErrorHandlingController;
import com.capspay.controller.common.CommonController;
import com.capspay.dao.batch.TimecardDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.combo.BatchComboDto;
import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.dto.combo.PayrollSourceDto;
import com.capspay.dto.eor.UploadBatchFMSDto;
import com.capspay.quartz.schedule.CreateOrgServiceV2;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSUploadUtilVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.GeneratePreSignedURLResponseVO;
import com.capspay.quartz.schedule.vo.MetadataResponseVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.service.common.CommonService;
import com.capspay.service.projects.BatchService;
import com.capspay.service.timecard.AutomationTimecardService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.FileStatusEnum;
import com.capspay.utils.HttpClientUtil;
import com.capspay.utils.ReviewFileUploadUtilEnum;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.capspay.utils.EmailService;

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
	PayrollInputDao payrollInputDao;
	
	@Autowired
	EmailService emailService;
		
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
			try {
				Map<String,Object> input =new HashMap<String,Object>();
				input.put("batchId",batchDto.getBatchId());
				input.put("action",action);

				payrollInputDao.payrollModificationsNotifier(input);
			}catch(Exception e) {
			//write log here	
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
	public JSONObject uploadBatchFileToFMS(@RequestParam("fileList") MultipartFile file, HttpServletResponse response, @RequestParam("batchId") Long batchId, @RequestParam("createdBy") Integer createdBy, AuthResponse authResponse) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "payRollBackUPUpload", "upload Batch File To FMS",null);
		JSONObject jsonVo = new JSONObject();
		String fileName=URLEncoder.encode(file.getOriginalFilename());
		BatchFileUploadDto batchFileUploadDto = new BatchFileUploadDto();
		batchFileUploadDto.setBatchId(batchId);
		batchFileUploadDto.setFile(file);
		batchFileUploadDto.setFileName(fileName);
		batchFileUploadDto.setCreatedBy(createdBy);
		try{
			jsonVo =batchService.uploadFilesToFMSTemplate(batchFileUploadDto);
		}catch (Exception e) {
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
		UploadBatchFMSDto uploadBatchFMSDto =commonService.getBatchFileMetaData(batchId);
		FileDataVO fileDataVO = new FileDataVO();
		fileDataVO.setProjectId(uploadBatchFMSDto.getProjectId());
		fileDataVO.setBatchId(uploadBatchFMSDto.getBatch());
		fileDataVO.setClientOrganizationId(uploadBatchFMSDto.getClientOrgId());
		fileDataVO.setDestinationSourceId(0);
		fileDataVO.setProjectName(StringEscapeUtils.escapeHtml(uploadBatchFMSDto.getProjectName()));
		fileDataVO.setClientName(StringEscapeUtils.escapeHtml(uploadBatchFMSDto.getClientName()));
		fileDataVO.setClientId(uploadBatchFMSDto.getClientId());
		fileDataVO.setProjectOrganizationId(uploadBatchFMSDto.getProjectOrgId());
		fileDataVO.setDefaultOrganizationId(String.valueOf(uploadBatchFMSDto.getProjectOrgId()));
		fileDataVO.setClientParentId(uploadBatchFMSDto.getParentClientId());
		fileDataVO.setClientParentOrgId(uploadBatchFMSDto.getParentClientOrgId());
		fileDataVO.setClientParentName(StringEscapeUtils.escapeHtml(uploadBatchFMSDto.getParentClientName()));
		fileDataVO=createOrgServiceV2.createOrg(fileDataVO,null);
		return fileDataVO;

	}

	@RequestMapping(value = "/batchController/saveOrUpdateBatchDefaultDetail", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchGrossDefaultsDto> saveOrUpdateBatchDefaultDetail(@RequestBody List<BatchGrossDefaultsDto> batchGrossDefaultsDto) throws Exception {
		List<BatchGrossDefaultsDto> batchDefaultsDto = batchService.saveOrUpdateBatchDefaultDetail(batchGrossDefaultsDto);
		return batchDefaultsDto;
	}

	@RequestMapping(value = "/batchController/deleteBatchGrossDefaults", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	void deleteBatchGrossDefaultDetail(@RequestBody List<BatchGrossDefaultsDto> batchGrossDefaultsDto) throws Exception {
		batchService.deleteBatchGrossDefaults(batchGrossDefaultsDto);
	}

}
