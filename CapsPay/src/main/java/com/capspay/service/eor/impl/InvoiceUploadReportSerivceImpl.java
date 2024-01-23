package com.capspay.service.eor.impl;

import java.io.File;
import java.net.URLEncoder;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import org.apache.commons.lang.StringEscapeUtils;
import org.apache.commons.lang.StringUtils;
import org.json.simple.parser.JSONParser;
import org.json.simple.parser.ParseException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.controller.common.CommonController;
import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.reports.ReportGroupDetailDao;
import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dao.reports.UploadReportDao;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.dto.reports.UploadReportDto;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.quartz.schedule.CreateOrgServiceV2;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.ProjectInfoVO;
import com.capspay.service.eor.InvoiceUploadReportService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.upload.studioplus.vo.CreateOrgResponse;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.EmailService;
import com.capspay.utils.FileUploadDestinationEnum;

import net.sf.jasperreports.engine.JasperExportManager;


/**
 * 
 * @author Khusab, This service is used to process invoice packet & other Reports to FMS
 *
 */

@Service(value = "invoiceUploadReportService")
public class InvoiceUploadReportSerivceImpl implements InvoiceUploadReportService {
	private static final Logger logger = LoggerFactory.getLogger(InvoicePacketServiceImpl.class);

	@Autowired
	Environment environment;

	@Autowired
	UploadAPIService uploadAPIService;

	@Autowired
	SubmitReportService submitReportService;

	@Autowired
	CreateOrgServiceV2 createOrgServiceV2;

	@Autowired
	ClientDao clientDao;

	@Autowired
	SubmitReportDao submitReportDao;

	@Autowired
	GtnCalculationService gtnCalculationService;

	@Autowired
	ProjectDao projectDao;

	@Autowired
	EorDao eorDao;

	@Autowired
	CommonDao commonDao;

	@Autowired
	StudioPlusOrganizationService studioPlusOrganizationService;

	@Autowired
	UploadReportDao uploadReportDao;
	
	@Autowired
	ReportGroupDetailDao reportGroupDetailDao;
	
	@Autowired
	InvoiceDao invoiceDao;
	
	@Autowired
	CommonController commonController;
	
	String jobType = StringEscapeUtils.escapeHtml("UploadRpt");
	
	
	@Override
	public Map<String, FMSDataVO> processInvoicePacket(PreInvoiceAuditDto preInvoiceAuditDto, AuthResponse authResponse,
			Map<String, FMSDataVO> responseMap) throws Exception {
		this.uploadCostCodeReport(preInvoiceAuditDto,authResponse,responseMap);
		this.uploadBatchEntryAudit(preInvoiceAuditDto, authResponse, responseMap);
		List<UploadReportDto> reportsToUpload = uploadReportDao.getUploadReportList().stream().filter(e -> e.getIsUploadToFMS() == 1)
									.collect(Collectors.toList());
		commonDao.saveScheduleJobLog("", jobType, reportsToUpload.size()+"Reports to upload");
		String fileName = "";
		String paramId = preInvoiceAuditDto.getInvoiceGroupId().toString();
			for (UploadReportDto reports : reportsToUpload) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Started Uploading "+reports.getReportName());
				FileDataVO fileDetailsVo = new FileDataVO();
				
				if (reports.getReportName().contains("Client Batch Entry Audit")) {
					fileDetailsVo.setClientBatchEntryAuditFileName(preInvoiceAuditDto.getClientBatchEntryRpName());
					fileDetailsVo.setFileName(preInvoiceAuditDto.getClientBatchEntryRpName());
					preInvoiceAuditDto.setRpName(fileDetailsVo.getFileName());
				}
				if(!reports.getReportName().equalsIgnoreCase("Invoice Packet") && !reports.getReportName().contains("Client Batch Entry Audit") 
						&& !reports.getReportName().contains("Batch Cover Sheet")){
					fileName = this.getReportName(reports.getReportName(), preInvoiceAuditDto);
					preInvoiceAuditDto.setRpName(fileName);
					fileDetailsVo.setFileName(fileName);
				}
				fileDetailsVo.setFileExtn(reports.getFileFormat().toLowerCase());
				if(!reports.getReportName().contains("Batch Cover Sheet")) {
					try {
						responseMap = this.uploadToFMS(preInvoiceAuditDto, authResponse, responseMap, fileDetailsVo, reports);
					}catch (Exception e) {
						commonDao.saveScheduleJobLog(paramId, jobType, "Failed Uploading "+reports.getReportName()+" Reason "+e.getMessage());
					}
				}else {
					Integer CommonClientId= preInvoiceAuditDto.getClientId();
					Integer CommonProjectId= preInvoiceAuditDto.getProjectId();
					
					List<Map<String, String>> batchDetails = null;
					
					batchDetails = submitReportDao.getBatchesForBatchCoverSheetByInvoiceGroupId(preInvoiceAuditDto.getInvoiceGroupId());
					
					for(Map<String, String> batchDetail : batchDetails) {
						String clientId = String.valueOf(batchDetail.get("clientId"));
						String projectId = String.valueOf(batchDetail.get("projectId"));
						String batchId = String.valueOf(batchDetail.get("batchId"));
						
						commonDao.saveScheduleJobLog(paramId, jobType,reports.getReportName()+" for batch "+batchId+ "Started");
						preInvoiceAuditDto.setBatchId(Long.parseLong(batchId));
						
						fileName = this.getReportName(reports.getReportName(), preInvoiceAuditDto);
						
						Map<String, String> parameters = new LinkedHashMap<String, String>();
						parameters.put("Batch_Id", batchId);
						parameters.put("reportId", reports.getReportId().toString());
						parameters.put("Rpt_Fmt", "XLS");
						parameters.put("User_Id", "0");
						parameters.put("isCrystal", "0");
						parameters.put("pdfOnly", "0");
						parameters.put("userViewable", "1");
						parameters.put("reportName", fileName);
						parameters.put("outputFileName", fileName);
						
						submitReportService.buildReport(parameters);
						
						preInvoiceAuditDto.setRpName(fileName);
						fileDetailsVo.setFileName(fileName);
						preInvoiceAuditDto.setProjectId(Integer.parseInt(clientId));
						preInvoiceAuditDto.setProjectId(Integer.parseInt(projectId));
						
						this.deleteJprint(preInvoiceAuditDto.getRpName());
						
						responseMap = this.uploadToFMS(preInvoiceAuditDto, authResponse, responseMap, fileDetailsVo,  reports);
						commonDao.saveScheduleJobLog(paramId, jobType,reports.getReportName()+" for batch "+batchId+ "Finished");
					}
					preInvoiceAuditDto.setClientId(CommonClientId);
					preInvoiceAuditDto.setProjectId(CommonProjectId);
				}
				commonDao.saveScheduleJobLog(paramId, jobType, "Finished Uploading "+reports.getReportName());
			}		
		this.uploadInvoicePacket(preInvoiceAuditDto, authResponse, responseMap);
		return responseMap;
	}
	private void uploadCostCodeReport(PreInvoiceAuditDto preInvoiceAuditDto, AuthResponse authResponse,	Map<String, FMSDataVO> responseMap) throws Exception{
		
		commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId()+"", jobType, "Started Uploading Cost Code Export");
		FileDataVO fileDetailsVo = new FileDataVO();
		List<ReportGroupAutomationDetailDto> automationDetail = gtnCalculationService.getReportGroupAutomationDetailList(preInvoiceAuditDto.getProjectId(), preInvoiceAuditDto.getReportGroupId());
		String costCodeFileName = this.getCostCodeExportReportName(automationDetail, preInvoiceAuditDto, preInvoiceAuditDto.getIsSentToAccounting());
		fileDetailsVo.setCostCodeAuditFileName(costCodeFileName);
		fileDetailsVo.setFileName(costCodeFileName);
				
		String costCodeExportPath = eorDao.getExportDirectoryForEor(preInvoiceAuditDto.getEorId());
		fileDetailsVo.setCostCodeExportPath(costCodeExportPath);
		preInvoiceAuditDto.setCostCodeRpName(costCodeFileName);
		preInvoiceAuditDto.setReportId(automationDetail.get(0).getReportId());
		fileDetailsVo.setCostCodeUpload(true);
		
		this.uploadToFMS(preInvoiceAuditDto, authResponse, responseMap, fileDetailsVo, null);
		
		fileDetailsVo.setCostCodeAuditFileName(null);
		preInvoiceAuditDto.setCostCodeRpName(null);
		commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId()+"", jobType, "Finished Uploading Cost Code Export");
	}
	
	private void uploadBatchEntryAudit(PreInvoiceAuditDto preInvoiceAuditDto, AuthResponse authResponse, Map<String, FMSDataVO> responseMap) throws Exception {
		commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId()+"", jobType, "Started Uploading Batch Entry Audit");
		Integer reportID = reportGroupDetailDao.getReportIdByName("Batch Entry Audit");
		UploadReportDto uploadReportDto = new UploadReportDto();
		uploadReportDto.setReportName(preInvoiceAuditDto.getBatchEntryRpName());
		uploadReportDto.setReportId(reportID);
		
		FileDataVO fileDetailsVo = new FileDataVO();
		fileDetailsVo.setFileName(preInvoiceAuditDto.getBatchEntryRpName());
		
		preInvoiceAuditDto.setRpName(preInvoiceAuditDto.getBatchEntryRpName());
		this.uploadToFMS(preInvoiceAuditDto, authResponse, responseMap, fileDetailsVo, uploadReportDto);
		commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId()+"", jobType, "Finished Uploading Batch Entry Audit");
	}
	private void uploadInvoicePacket(PreInvoiceAuditDto preInvoiceAuditDto, AuthResponse authResponse, Map<String, FMSDataVO> responseMap) throws Exception {
		commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId()+"", jobType, "Started Uploading Invoice Packet");
		Integer reportID = reportGroupDetailDao.getReportIdByName("Invoice Packet");
		UploadReportDto uploadReportDto = new UploadReportDto();
		uploadReportDto.setReportName("Invoice Packet");
		uploadReportDto.setReportId(reportID);
		
		FileDataVO fileDetailsVo = new FileDataVO();
		fileDetailsVo.setFileName(preInvoiceAuditDto.getInvoiceRptName());
		preInvoiceAuditDto.setRpName(preInvoiceAuditDto.getInvoiceRptName());
		try {
			this.uploadToFMS(preInvoiceAuditDto, authResponse, responseMap, fileDetailsVo, uploadReportDto);
			commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId()+"", jobType, "Finished Uploading Invoice Packet");
		}catch (Exception e) {
			commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId()+"", jobType, "Failed Uploading "+uploadReportDto.getReportName()+" Reason "+e.getMessage());
		}	
	}
	private String getCostCodeExportReportName(List<ReportGroupAutomationDetailDto> automationDetail, PreInvoiceAuditDto preInvoiceAuditDto, Integer isSentToAccounting ) throws Exception{
		logger.info("InvoicePacketServiceImpl -> getCostCodeExportReportName Started");
		String fileName = null;
		String paramId = preInvoiceAuditDto.getInvoiceGroupId().toString();
		try {
		for (ReportGroupAutomationDetailDto report : automationDetail) {
			if (StringUtils.isNotBlank(report.getDiskFormat())  && (isSentToAccounting != null && isSentToAccounting == 1)) {
				ReportComboDto clientDiskReport = submitReportDao.getReportByDiskFormat(report.getDiskFormat());
				if(clientDiskReport != null) {
				if(report.getDiskFormat().contains("TELEMAX")) {
					String invoiceNum = Long.toString(preInvoiceAuditDto.getInvoiceNumber());
					fileName = "A"+invoiceNum.substring(invoiceNum.length()-6)+ "." + clientDiskReport.getReportFormats().toLowerCase();
				}else {
					fileName = preInvoiceAuditDto.getInvoiceNumber() + "." + clientDiskReport.getReportFormats().toLowerCase();
				}
				break;
				}
			}
		}
		}catch(Exception e) {			
			commonDao.saveScheduleJobLog(paramId, jobType,"Cost Code Export Report Failed");
			throw new Exception("Exception while generating Cost Code Export");
		}
		return fileName;
	}
	private Map<String, FMSDataVO> uploadToFMS(PreInvoiceAuditDto preInvoiceAuditDto, AuthResponse authResponse, Map<String, FMSDataVO> responseMap, FileDataVO fileDetailsVo,UploadReportDto reports) throws Exception {
		String errorMsg ="";
		String paramId = StringEscapeUtils.escapeHtml(preInvoiceAuditDto.getInvoiceGroupId().toString());
		try {
			String reportName = reports == null ? "Cost Code Export" : reports.getReportName();
			commonDao.saveScheduleJobLog(paramId, jobType,"Property setup for "+reportName);
			Integer reportId = reports != null? reports.getReportId() : (int)(long) preInvoiceAuditDto.getReportId();
			fileDetailsVo.setProjectId(preInvoiceAuditDto.getProjectId());

			ProjectInfoVO projectInfoVO = projectDao.getProjectNameByIdFromXml(preInvoiceAuditDto.getProjectId());

			fileDetailsVo.setProjectName(projectInfoVO.getProjectName());
			fileDetailsVo.setClientId(preInvoiceAuditDto.getClientId());
			fileDetailsVo.setClientName(projectInfoVO.getClientName());
			fileDetailsVo.setInvoiceGroupId(preInvoiceAuditDto.getInvoiceGroupId());
			fileDetailsVo.setProjectOrganizationId(projectInfoVO.getProjectOrgId());
			fileDetailsVo.setDestinationSourceId(null);
			fileDetailsVo.setStudioPlusRequest(true);
			fileDetailsVo.setToken(URLEncoder.encode(authResponse.getAccessToken()));
			String fileName = fileDetailsVo.getFileName();
			
			String FmsUrl = environment.getProperty("FMS_BASE_URL");
			String userName = environment.getProperty("FMS_USER_NAME");
			String pasword = environment.getProperty("FMS_USER_PWD");
			
			if(environment.getProperty("STUDIO_CLIENT")!= null && !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
				if(projectInfoVO.getIsStudioPlusClientFolderCreated() != null && projectInfoVO.getIsStudioPlusClientFolderCreated() > 0) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Studio+ Org Started");	 
					CreateOrgResponse createOrgResponse = studioPlusOrganizationService.createOrgProcess(fileDetailsVo);
					commonDao.saveScheduleJobLog(paramId, jobType, "Studio+ Org Completed");
					if(createOrgResponse.getErrors() == null) {
						projectDao.updateStudioPlusOrgStatus(fileDetailsVo.getProjectId(), 1);
						fileDetailsVo.setDestinationSourceId(FileUploadDestinationEnum.STUDIO_PLUS.ordinal());
					}else {
						String errMsg = createOrgResponse.getErrors().toString();
						commonDao.saveScheduleJobLog(paramId, jobType,errMsg );
						throw new Exception(errMsg);
					}
				}else {
					logger.error("Client not onboarded on studio Plus. Reports upload not initiated");
					errorMsg = errorMsg+"Client not onboarded on studio Plus. Reports upload not initiated";
				}
			}else {
					logger.debug("Studio Plus Properties are not configured");
			}

			if (StringUtils.isNotEmpty(FmsUrl) && StringUtils.isNotEmpty(userName)&& StringUtils.isNotEmpty(pasword)) {
				// Create Org structure on FMS
				commonDao.saveScheduleJobLog(paramId, jobType,"FMS Org Started");
				fileDetailsVo = createOrgServiceV2.createOrg(fileDetailsVo, authResponse);
				commonDao.saveScheduleJobLog(paramId, jobType,"FMS Org Completed");
				/*
				if (fileDetailsVo.getProjectOrganizationId() == null) {
					commonDao.saveScheduleJobLog(paramId, jobType,"FMS Org Started");
					fileDetailsVo = createOrgServiceV2.createOrg(fileDetailsVo, authResponse);
					commonDao.saveScheduleJobLog(paramId, jobType,"FMS Org Completed");
				}
				if (projectInfoVO.getClientOrgId() != null) {
					commonDao.saveScheduleJobLog(paramId, jobType,"Update Client Org in FMS");
					createOrgServiceV2.createOrg(fileDetailsVo,authResponse);
			//		createOrgServiceV2.updateOrganization(fileDetailsVo.getClientName(), URLEncoder.encode(fileDetailsVo.getToken()),fileDetailsVo.getClientId(), projectInfoVO.getClientOrgId(), fileDetailsVo.getInvoiceGroupId());
				}
				if (projectInfoVO.getProjectOrgId() != null && fileDetailsVo.getProjectOrganizationId() != null) {
					commonDao.saveScheduleJobLog(paramId, jobType,"Update Project Org in FMS");
					createOrgServiceV2.createOrg(fileDetailsVo,authResponse);
			//		createOrgServiceV2.updateOrganization(fileDetailsVo.getProjectName(), URLEncoder.encode(fileDetailsVo.getToken()),fileDetailsVo.getProjectId(), projectInfoVO.getProjectOrgId(), fileDetailsVo.getInvoiceGroupId());
				}
				*/
				String regex = ".*[a-zA-Z].*";
				if (!fileName.matches(regex)) {
					throw new Exception("In valid File");
				}

				File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), StringEscapeUtils.escapeHtml(fileName) + ".pdf");

				// If report not found in directory generating again
				if (!resultFile.exists() && !fileName.contains("Batch_Cover_Sheet") && reports != null) {
					if (reports.getReportName().equalsIgnoreCase("Invoice Packet")) {
						commonDao.saveScheduleJobLog(paramId, jobType,"Invoice Packet File not exist");
						PreInvoiceAuditDto preAuditDtoForReports = this.preparePreAuditDtoForReports(preInvoiceAuditDto);
						submitReportService.updateBatchInvoiceOffice(preAuditDtoForReports.getInvoiceGroupId());
						submitReportService.generateReports(preAuditDtoForReports, false);
						commonDao.saveScheduleJobLog(paramId, jobType,"Invoice Packet File generated");
					} else {
						commonDao.saveScheduleJobLog(paramId, jobType,"Report not exist");
						this.generateReportFromSubmitReport(preInvoiceAuditDto, reports);
						commonDao.saveScheduleJobLog(paramId, jobType,"Report generated");
					}

				} else {
					commonDao.saveScheduleJobLog(paramId, jobType,"File exist in remote server");
				}

				fileDetailsVo.setIsInvoiceReport(true);
				fileDetailsVo = prepareUploadMetaData(preInvoiceAuditDto, fileDetailsVo);
				if (responseMap == null) {
					responseMap = new HashMap<String, FMSDataVO>();
				}
				// Token timeout last for 24 hrs, hence generating single token per scheduled call
				if (authResponse == null || authResponse.getAccessToken() == null) {
					commonDao.saveScheduleJobLog(paramId, jobType, "No Token");

					authResponse = commonController.fmsAuthentication("uploadToFMS");
				}

				logger.info("upload file start - " + preInvoiceAuditDto.getInvoiceGroupId());
				// Start file Upload to FMS
				commonDao.saveScheduleJobLog(paramId, jobType,"Upload File Started");
				responseMap = uploadAPIService.uploadCall(fileDetailsVo, fileDetailsVo.getInvoiceAuditMetadataMap(),responseMap, authResponse);
				
				/*
				 * if(reportName.equalsIgnoreCase("Invoice Packet")) {
				 * invoiceDao.updateInvoiceGroupForFMS(preInvoiceAuditDto.getInvoiceGroupId(),
				 * responseMap.get("FileRefId").getFileRefId()); }
				 */
				commonDao.uploadReportFileReference(fileDetailsVo.getInvoiceGroupId().longValue(),responseMap.get("FileRefId").getFileRefId(),reportId,fileName,Integer.parseInt(environment.getProperty("CAPSPAY_SCHEDULER").trim()));
				commonDao.saveScheduleJobLog(paramId, jobType,"Upload File Completed");
				try {
					String status = environment.getProperty("PROD_JOB_SERVER");
					logger.debug("Status " + status);
					if (status != null && status.equals("Y")) {
						logger.debug("before deleting all files");
						if (resultFile.exists()) {
								resultFile.delete();
						}
					}
				} catch (Exception e) {
					logger.error("Error while delete files");
				}

			} else {
				logger.debug("FMS Configuration is not available in this environment");
			}

		} catch (Exception e) {
			if (e.getMessage() != null && !e.getMessage().isEmpty()) {
				ScheduleErrorLog autoChecksPrintErrorLog = new ScheduleErrorLog();
				autoChecksPrintErrorLog.setKeyValue(preInvoiceAuditDto.getInvoiceGroupId().toString());
				autoChecksPrintErrorLog.setErrorMessage(e.getMessage());
				submitReportService.saveErrorLogData(autoChecksPrintErrorLog, ScheduleErrorLog.INVOICE_REPORTS_CATEGORY_TYPE);
				throw new Exception("Error while processing " + preInvoiceAuditDto.getInvoiceGroupId() + " Invoice group id due to "+e.getMessage());
			}
		}
		return responseMap;
	}
	
	private String getReportName(String reportName, PreInvoiceAuditDto preInvoiceAuditDto) {
		logger.info("InvoicePacketServiceImpl -> getReportName Started");
		String fileName = "";
		if(reportName.contains("Batch Cover Sheet")) {
			fileName = reportName + "_"+preInvoiceAuditDto.getBatchId()+"_"+preInvoiceAuditDto.getInvoiceGroupId();
		}else {
			fileName = reportName + "_"+preInvoiceAuditDto.getInvoiceGroupId();
		}
		fileName = fileName.trim().replaceAll("\\s","_");
		return fileName;
	}

	private PreInvoiceAuditDto preparePreAuditDtoForReports(PreInvoiceAuditDto preInvoiceAuditDto) {
		logger.info("InvoicePacketServiceImpl -> preparePreAuditDtoForReports Started");
		PreInvoiceAuditDto dto = new PreInvoiceAuditDto();
		dto.setReportGroupId(preInvoiceAuditDto.getReportGroupId());
		dto.setInvoiceGroupId(preInvoiceAuditDto.getInvoiceGroupId());
		dto.setInvoiceGroupStatus(preInvoiceAuditDto.getInvoiceGroupStatus());
		dto.setProjectId(preInvoiceAuditDto.getProjectId());
		dto.setIsCheckReissue(preInvoiceAuditDto.getIsCheckReissue());
		dto.setUserId(String.valueOf(preInvoiceAuditDto.getUpdateUser()));
		return dto;
	}

	// TODO : add metadata
	private FileDataVO prepareUploadMetaData(PreInvoiceAuditDto preInvoiceAuditDto, FileDataVO fileDataVO)
			throws ParseException {
		logger.info("InvoicePacketServiceImpl -> prepareUploadMetaData Started");
		Map<String, Object> map = new HashMap<>();
		JSONParser parser = new JSONParser();
		Calendar cal = Calendar.getInstance();
		SimpleDateFormat ft = new SimpleDateFormat("yyyy-MM-dd");
		String weekEnding = null;
		String day = null;
		String month = null;

		if (fileDataVO.getClientParentName() == null && preInvoiceAuditDto.getClientParentId() != null) {
			List<ClientHeaderComboDto> clientDetails = clientDao.getClientDetailByClientId(preInvoiceAuditDto.getClientParentId());
			if (clientDetails != null && !clientDetails.isEmpty()) {
				fileDataVO.setClientParentName(clientDetails.get(0).getClientName());
			}
		}
		org.json.simple.JSONArray json = (org.json.simple.JSONArray) parser.parse(environment.getProperty("INVOICE_META_DATA"));
		for (int i = 0; i < json.size(); i++) {
			org.json.simple.JSONObject obj = (org.json.simple.JSONObject) json.get(i);
			if (obj.get("INV_GRP_ID") != null) {
				map.put(obj.get("INV_GRP_ID").toString(), preInvoiceAuditDto.getInvoiceGroupId());
			}
			if (obj.get("CL_NAME") != null) {
				map.put(obj.get("CL_NAME").toString(), preInvoiceAuditDto.getClientName());
			}
			if (obj.get("AM_CUST_NUM") != null) {
				map.put(obj.get("AM_CUST_NUM").toString(), preInvoiceAuditDto.getAmcustomerNumber());
			}
			if (obj.get("P_CL_NAME") != null) {
				map.put(obj.get("P_CL_NAME").toString(), fileDataVO.getClientParentName()); // parent clName
			}
			if (obj.get("P_CL_ID") != null) {
				map.put(obj.get("P_CL_ID").toString(), preInvoiceAuditDto.getClientParentId()); // parent clId
			}
			if (obj.get("JOB_ID") != null) {
				map.put(obj.get("JOB_ID").toString(), preInvoiceAuditDto.getJobId()); // job id
			}
			if (obj.get("INVOICE_DATE") != null) {
				map.put(obj.get("INVOICE_DATE").toString(), preInvoiceAuditDto.getPayDate());
			}
			if (obj.get("CHECK_DATE") != null) {
				map.put(obj.get("CHECK_DATE").toString(), preInvoiceAuditDto.getCheckDate());
			}
			if (obj.get("BATCH_ID") != null) {
				map.put(obj.get("BATCH_ID").toString(), preInvoiceAuditDto.getBatchList());
			}
			if (obj.get("OFC_ID") != null) {
				map.put(obj.get("OFC_ID").toString(), preInvoiceAuditDto.getOfficeId());
			}
			if (obj.get("OFC_NAME") != null) {
				map.put(obj.get("OFC_NAME").toString(), preInvoiceAuditDto.getOfficeName());
			}
			if (obj.get("INV_NUM") != null) {
				map.put(obj.get("INV_NUM").toString(), preInvoiceAuditDto.getInvoiceList());
			}
			if (obj.get("CL_ID") != null) {
				map.put(obj.get("CL_ID").toString(), preInvoiceAuditDto.getClientId());
			}
			if (obj.get("PROJ_NAME") != null) {
				map.put(obj.get("PROJ_NAME").toString(), preInvoiceAuditDto.getProjectName());
			}
			if (obj.get("PROJ_ID") != null) {
				map.put(obj.get("PROJ_ID").toString(), preInvoiceAuditDto.getProjectId());
			}
			if (obj.get("CATEGORY_NAME") != null) {
				map.put(obj.get("CATEGORY_NAME").toString(), ApplicationConstants.STUDIO_PLUS_CATEGORY);
			}
			if (obj.get("INVOICE_TYPE") != null) {
				map.put(obj.get("INVOICE_TYPE").toString(), ApplicationConstants.STUDIO_PLUS_INVOICE_TYPE_NORMAL);
			}
			if (obj.get("WEEK_ENDING") != null) {
				try {
					cal.setTime(ft.parse(preInvoiceAuditDto.getPayDate()));
				} catch (java.text.ParseException e) {
					logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : "+ e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				}
				// Calculate weekending date, cal.add(current date, No of days till weekend)
				cal.add(Calendar.DATE,cal.get(Calendar.DAY_OF_WEEK) != Calendar.SATURDAY? Calendar.FRIDAY - cal.get(Calendar.DAY_OF_WEEK): 6);
				// extracting day & Month of date,
				day = cal.get(Calendar.DAY_OF_MONTH) < 10 ? "0" + cal.get(Calendar.DAY_OF_MONTH): cal.get(Calendar.DAY_OF_MONTH) + "";
				month = (cal.get(Calendar.MONTH) + 1 < 10 ? "0" + (cal.get(Calendar.MONTH) + 1)	: (cal.get(Calendar.MONTH) + 1) + ""); // Month starts from 0
				// building weekending date, in desired format mm-dd-yyyy
				weekEnding = month + "-" + day + "-" + cal.get(cal.YEAR);
				map.put(obj.get("WEEK_ENDING").toString(), weekEnding);
			}
		}
		fileDataVO.setInvoiceAuditMetadataMap(map);
		return fileDataVO;
	}

	private void generateReportFromSubmitReport(PreInvoiceAuditDto preInvoiceAuditDto, UploadReportDto uploadReportDto)
			throws Exception {
		Map<String, String> parameterMap = this.prepareRequest(preInvoiceAuditDto, uploadReportDto);
		
		parameterMap.put("outputFileName", preInvoiceAuditDto.getRpName());
				
		File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"),preInvoiceAuditDto.getRpName() + ".pdf");
		if (!resultFile.exists()) {
			submitReportService.buildReport(parameterMap);
			resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"),preInvoiceAuditDto.getRpName() + ".pdf");
			File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"),preInvoiceAuditDto.getRpName() + ".jprint");
			JasperExportManager.exportReportToPdfFile(jprintFile.getAbsolutePath(), resultFile.getAbsolutePath());
			if(resultFile.exists()) {
				this.deleteJprint(preInvoiceAuditDto.getRpName());
			}
		}
	}

	private Map<String, String> prepareRequest(PreInvoiceAuditDto preInvoiceAuditDto, UploadReportDto uploadReportDto) {
		logger.info("InvoicePacketServiceImpl -> prepareRequest Started");
		Integer reportID = uploadReportDto.getReportId();
		Map<String, String> parameterMap = new HashMap<String, String>();
		parameterMap.put("pInvoiceGroup_from", String.valueOf(preInvoiceAuditDto.getInvoiceGroupId()));
		parameterMap.put("pInvoiceGroup_to", String.valueOf(preInvoiceAuditDto.getInvoiceGroupId()));
		parameterMap.put("pInvoice_Group", String.valueOf(preInvoiceAuditDto.getInvoiceGroupId()));
		parameterMap.put("pInvoiceGroup", String.valueOf(preInvoiceAuditDto.getInvoiceGroupId()));
		parameterMap.put("pRptFmt", uploadReportDto.getFileFormat());
		parameterMap.put("reportId", String.valueOf(reportID));
		parameterMap.put("isCrystal", "0");
		parameterMap.put("pdfOnly", "0");
		parameterMap.put("userViewable", "1");
		parameterMap.put("pUserId", "0");
		parameterMap.put("userName", "0");
		parameterMap.put("peor", String.valueOf(preInvoiceAuditDto.getEorId()));
		parameterMap.put("reportSubmitType", "0");
		parameterMap.put("exportDirectory", "UserSubmitted");
		parameterMap.put("userName", environment.getProperty("VAR_EXPORT_DIR"));
		parameterMap.put("isInvoicePushToFMS", "true");
		parameterMap.put("reportName", preInvoiceAuditDto.getRpName());
		return parameterMap;
	}
	
	private void deleteJprint(String rpName) {
		logger.info("InvoicePacketServiceImpl -> deleteJprint Started");
		File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"),rpName + ".jprint");
		try {
			if (jprintFile.exists()) {
				jprintFile.delete();
			}else {
				logger.debug("File not exist");
			}
		} catch (Exception e) {
			logger.error("File delete failed");
		}
	}

}
