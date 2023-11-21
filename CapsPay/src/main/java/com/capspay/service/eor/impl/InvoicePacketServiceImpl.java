package com.capspay.service.eor.impl;


import java.io.File;
import java.net.URLEncoder;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Collections;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.io.CopyUtils;
import org.apache.commons.lang.StringEscapeUtils;
import org.apache.commons.lang.StringUtils;
import org.json.simple.parser.JSONParser;
import org.json.simple.parser.ParseException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.controller.common.CommonController;
import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dao.reports.ReportGroupDetailDao;
import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.eor.BatchAuditEntryDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.quartz.schedule.CreateOrgService;
import com.capspay.quartz.schedule.CreateOrgServiceV2;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.ProjectInfoVO;
import com.capspay.service.eor.InvoicePacketService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.upload.studioplus.vo.CreateOrgResponse;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.FileUploadDestinationEnum;
import com.capspay.utils.reports.ReportUtil;
import com.google.gson.Gson;

import net.sf.jasperreports.engine.JasperExportManager;


/**
 * 
 * @author vyella
 * This service is used to process invoice packet data to FMS
 *
 */

@Service(value = "invoicePacketService")
public class InvoicePacketServiceImpl implements InvoicePacketService {

	//private static final Logger logger = LoggerFactory.getLogger(InvoicePacketServiceImpl.class);


	@Autowired
	Environment environment;

	@Autowired
	UploadAPIService uploadAPIService;

	@Autowired
	SubmitReportService submitReportService;
	
	@Autowired
	CreateOrgService createOrgService;
	

	@Autowired
	CreateOrgServiceV2 createOrgServiceV2;
	
	@Autowired
	ClientDao clientDao;
	
	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;
	
	@Autowired
	SubmitReportDao submitReportDao;
	
	@Autowired
	GtnCalculationService gtnCalculationService;
	
	@Autowired
	ProjectDao projectDao;
	
	@Autowired
	GtnCalculationDao gtnCalculationDao;
	
	@Autowired
	ReportGroupDetailDao reportGroupDetailDao;
	
	@Autowired
	InvoiceDao invoiceDao;
	
	@Autowired
	EorDao eorDao;
	
	@Autowired
	CommonDao commonDao;

	@Autowired
	StudioPlusOrganizationService studioPlusOrganizationService;
	
	@Autowired
	CommonController commonController;
	
	String jobType="invp";

	@Override
	public Map<String, FMSDataVO> processInvoicePacket(PreInvoiceAuditDto preInvoiceAuditDto,
			AuthResponse authResponse, Map<String, FMSDataVO> responseMap) throws Exception{
		
		String paramId=preInvoiceAuditDto.getInvoiceGroupId()+"";
		
		//logger.info("Process invoice packet start - :"+preInvoiceAuditDto.getInvoiceGroupId());
		commonDao.saveScheduleJobLog(paramId, jobType, "Process invoice packet start");
		String errorMsg="";
		try {
			String reportNameFromDB = invoiceDao.getReportNameByInvoiceGrpId(preInvoiceAuditDto.getInvoiceGroupId(), ApplicationConstants.INVOICE);
			String fileName = null;
			if(reportNameFromDB == null || reportNameFromDB.trim().isEmpty()) {
				fileName = getReportName(preInvoiceAuditDto.getProjectId(), preInvoiceAuditDto.getReportGroupId(), preInvoiceAuditDto.getInvoiceGroupId(), preInvoiceAuditDto.getClientName(), preInvoiceAuditDto.getProjectName());
			} else {
				fileName = reportNameFromDB;
			}
			//String batchEntryAuditFileName = this.getBatchEntryAuditFileName(fileName, preInvoiceAuditDto.getBatchList(), preInvoiceAuditDto.getInvoiceGroupId());
			FileDataVO fileDetailsVo = new FileDataVO();
			fileDetailsVo.setFileName(fileName);
			//fileDetailsVo.setBatchEntryAuditFileName(batchEntryAuditFileName);
			//fileDetailsVo.setBatchEntryFileRefId(preInvoiceAuditDto.getBatchEntryFileRefId());
			List<ReportGroupAutomationDetailDto> automationDetail = gtnCalculationService.getReportGroupAutomationDetailList(preInvoiceAuditDto.getProjectId(), preInvoiceAuditDto.getReportGroupId());
			if(automationDetail == null) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Reports list is empty(automationDetail for project id "+preInvoiceAuditDto.getProjectId()+" and report group id "+preInvoiceAuditDto.getReportGroupId());
			}else {
				commonDao.saveScheduleJobLog(paramId, jobType, automationDetail.size()+"");
			}
			fileDetailsVo.setProjectId(preInvoiceAuditDto.getProjectId());
			ProjectInfoVO projectInfoVO = projectDao.getProjectNameByIdFromXml(preInvoiceAuditDto.getProjectId());			
			
			String costCodeFileName = this.getCostCodeExportReportName(automationDetail, preInvoiceAuditDto.getInvoiceNumber(), preInvoiceAuditDto.getIsSentToAccounting());
			fileDetailsVo.setCostCodeAuditFileName(costCodeFileName);
			fileDetailsVo.setCostCodeFileRefId(preInvoiceAuditDto.getCostCodeFileRefId());
			String costCodeExportPath = eorDao.getExportDirectoryForEor(preInvoiceAuditDto.getEorId());
			fileDetailsVo.setCostCodeExportPath(costCodeExportPath);
			commonDao.saveScheduleJobLog(paramId, jobType, "updating fileDetailsVo");
			String projectName = projectInfoVO.getProjectName();
			fileDetailsVo.setProjectName(projectName);			
			fileDetailsVo.setClientId(projectInfoVO.getClientId());
			fileDetailsVo.setClientParentId(projectInfoVO.getParentClientId());
			fileDetailsVo.setClientName(projectInfoVO.getClientName());
			fileDetailsVo.setInvoiceGroupId(preInvoiceAuditDto.getInvoiceGroupId());
			fileDetailsVo.setProjectOrganizationId(projectInfoVO.getProjectOrgId());
			fileDetailsVo.setDestinationSourceId(null);
			fileDetailsVo.setStudioPlusRequest(true);
			fileDetailsVo.setClientOrganizationId(projectInfoVO.getClientOrgId());
			fileDetailsVo.setClientParentOrgId(projectInfoVO.getParentClientOrgId());
			fileDetailsVo.setClientParentName(projectInfoVO.getParentClientName());

			String FmsUrl = environment.getProperty("FMS_BASE_URL");
			String userName = environment.getProperty("FMS_USER_NAME");
			String pasword = environment.getProperty("FMS_USER_PWD");
			
			commonDao.saveScheduleJobLog(paramId, jobType, "Common property setup");
			//Create Org structure on Studio+
			if(environment.getProperty("STUDIO_CLIENT")!= null && !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
				if(projectInfoVO.getIsStudioPlusClientFolderCreated() != null && projectInfoVO.getIsStudioPlusClientFolderCreated() > 0) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Studio+ Org Started");	 
					CreateOrgResponse createOrgResponse = studioPlusOrganizationService.createOrgProcess(fileDetailsVo);
					commonDao.saveScheduleJobLog(paramId, jobType, "Studio+ Org Completed");
					if(createOrgResponse.getErrors() == null) {
						projectDao.updateStudioPlusOrgStatus(fileDetailsVo.getProjectId(), 1);
						fileDetailsVo.setDestinationSourceId(FileUploadDestinationEnum.STUDIO_PLUS.ordinal());
					}else {
						Gson gSon = new Gson();
						String	errMsg = gSon.toJson(createOrgResponse.getErrors());
						errorMsg = errorMsg+"Error contacting Studio+ because "+errMsg;
						commonDao.saveScheduleJobLog(paramId, jobType, "Org Response Errored "+errorMsg);
						for(int i=0;i<createOrgResponse.getErrors().length;i++) {
							commonDao.saveScheduleJobLog(paramId, jobType, "Org Response Errored "+createOrgResponse.getErrors()[i].getMessage());
						}
						throw new Exception(errorMsg);
					}
				}else {
					//errorMsg = errorMsg+"Client not onboarded on studio Plus. Reports upload not initiated";
					commonDao.saveScheduleJobLog(paramId, jobType, "Client not onboarded on studio Plus. Reports upload not initiated");
				}
			}else {
				commonDao.saveScheduleJobLog(paramId, jobType, "Studio Plus Properties are not configured");
			}
			
			if(StringUtils.isNotEmpty(FmsUrl) && StringUtils.isNotEmpty(userName) && StringUtils.isNotEmpty(pasword)) {
				//Create Org structure on FMS
				if(fileDetailsVo.getProjectOrganizationId() == null || fileDetailsVo.getProjectOrganizationId() == 0) {
					commonDao.saveScheduleJobLog(paramId, jobType, "FMS Org Started");
					fileDetailsVo = createOrgServiceV2.createOrg(fileDetailsVo,authResponse);
					commonDao.saveScheduleJobLog(paramId, jobType, "FMS Org Completed");
				}
				if(CommonUtil.nullCheck( projectInfoVO.getClientOrgId()) != 0) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Update Client Org in FMS");
					createOrgServiceV2.updateOrganization(fileDetailsVo.getClientName(), fileDetailsVo.getToken(), fileDetailsVo.getClientId(), fileDetailsVo.getClientOrganizationId(),fileDetailsVo.getInvoiceGroupId());
				}
				if(projectInfoVO.getProjectOrgId() != null && fileDetailsVo.getProjectOrganizationId() != null) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Update Project Org in FMS");
					createOrgServiceV2.updateOrganization(fileDetailsVo.getProjectName(), fileDetailsVo.getToken(), fileDetailsVo.getProjectId(), fileDetailsVo.getProjectOrganizationId(),fileDetailsVo.getInvoiceGroupId());
				}
				
				File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"),
						fileName + ".pdf");
				File costCodeResultFile = null;
				if(!"".equalsIgnoreCase(CommonUtil.nullCheck(fileDetailsVo.getCostCodeAuditFileName()+""))) {
					costCodeResultFile = new File(fileDetailsVo.getCostCodeExportPath()+"CLIENTDISK",
							fileDetailsVo.getCostCodeAuditFileName());
				}
				if(!resultFile.exists()) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Invoice File not exist in remote server");
				}else {
					commonDao.saveScheduleJobLog(paramId, jobType, "Invoice File exist in remote server");
				}
				if(costCodeResultFile !=null) {
					if(!costCodeResultFile.exists()) {
						commonDao.saveScheduleJobLog(paramId, jobType, "Cost Code File not exist in remote server");
					}else {
						commonDao.saveScheduleJobLog(paramId, jobType, "Cost Code File exist in remote server");
					}
					
				}
				// If report not found in directory generating again
				if ((!resultFile.exists() || (costCodeResultFile !=null && !costCodeResultFile.exists()))) {
					commonDao.saveScheduleJobLog(paramId, jobType, "File not exist, regenerating report");
					//logger.info("File not exist in remote server, generating file manually - "+fileName);
					PreInvoiceAuditDto preAuditDtoForReports = this.preparePreAuditDtoForReports(preInvoiceAuditDto);
					submitReportService.updateBatchInvoiceOffice(preAuditDtoForReports.getInvoiceGroupId());
					submitReportService.generateReports(preAuditDtoForReports, true);
					commonDao.saveScheduleJobLog(paramId, jobType, "INVP generated");
				}				
				//preInvoiceAuditDto.setBatchEntryRpName(batchEntryAuditFileName);
				preInvoiceAuditDto.setCostCodeRpName(costCodeFileName);
				
			/*	File batchEntryResultFile = new File(environment.getProperty("FILESERVER_OUTPATH"),
						preInvoiceAuditDto.getBatchEntryRpName() + ".pdf");
				
				//If file not available in Generate reports it will go to submit reports process
				if(!batchEntryResultFile.exists()) {
					commonDao.saveScheduleJobLog(paramId, jobType, "BEA Not Exist");
					//logger.info(preInvoiceAuditDto.getBatchEntryRpName()+" - File dont exist, its regenerating.");
					fileDetailsVo.setIsInvoiceReport(true);			
					BatchAuditEntryDto baeMetadata=new BatchAuditEntryDto();
					//BeanUtils.copyProperties(baeMetadata, preInvoiceAuditDto);
					fileDetailsVo=prepareBAEMetaData(baeMetadata, fileDetailsVo);
					
					this.generateBatchEntryAuditReportFromSubmitReport(preInvoiceAuditDto);
					commonDao.saveScheduleJobLog(paramId, jobType, "BEA Generated");
				 }else {
					 commonDao.saveScheduleJobLog(paramId, jobType, "BEA exist in remote server");
				 }
				*/
				fileDetailsVo.setIsInvoiceReport(true);
				fileDetailsVo = prepareUploadMetaData(preInvoiceAuditDto, fileDetailsVo);
				if(responseMap == null) {
					responseMap = new HashMap<String, FMSDataVO>();
				}
				//Token timeout last for 24 hrs, hence generating single token per scheduled call
				if(authResponse==null || authResponse.getAccessToken() == null) {
					commonDao.saveScheduleJobLog(paramId, jobType, "No Token");
					authResponse = commonController.fmsAuthentication("processInvoicePacket","");
				}
	//			logger.info("upload file start - "+preInvoiceAuditDto.getInvoiceGroupId());
				
				//Batch Cover sheet upload 
				try {
					this.uploadBatchCoverSheet(fileDetailsVo, fileDetailsVo.getInvoiceAuditMetadataMap(), responseMap, authResponse,preInvoiceAuditDto);
				}catch(Exception e) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Batch Cover Sheet upload failed");
				}
				
	
				//Start file Upload to FMS
				commonDao.saveScheduleJobLog(paramId, jobType, "Upload File Started");
				responseMap = uploadAPIService.uploadCall(fileDetailsVo, fileDetailsVo.getInvoiceAuditMetadataMap(), responseMap, authResponse);
				commonDao.saveScheduleJobLog(paramId, jobType, "Upload File Completed");
				try {
					String status = environment.getProperty("PROD_JOB_SERVER");
	//				logger.debug("Status " + status);
					if(status != null && status.equals("Y")) {
	//					logger.debug("before deleting all files");
						/*if(batchEntryResultFile.exists()) {
							batchEntryResultFile.delete();
						}*/
						if(resultFile.exists()) {
							resultFile.delete();
						}
					}
				} catch (Exception e) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Error while delete files "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}

			}else {
				commonDao.saveScheduleJobLog(paramId, jobType, "FMS Configuration is not available in this environment");
			}
						
		} catch (Exception e) {	
			//errorMsg = errorMsg+" | "+"Error while Processing " + preInvoiceAuditDto.getInvoiceGroupId() + " Invoice group id ";
			commonDao.saveScheduleJobLog(paramId, jobType, "Error while Processing"+preInvoiceAuditDto.getInvoiceGroupId() +"due to"+ e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage() );
			throw new Exception("Error while processing " + preInvoiceAuditDto.getInvoiceGroupId() + " Invoice group id due to "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
		return responseMap;
	}
	
		
	private String getCostCodeExportReportName(List<ReportGroupAutomationDetailDto> automationDetail, long invoiceNumber, Integer isSentToAccounting ) throws Exception {
		String fileName = null;
		try {
		for (ReportGroupAutomationDetailDto report : automationDetail) {
			if (StringUtils.isNotBlank(report.getDiskFormat())  && (isSentToAccounting != null && isSentToAccounting == 1)) {
				ReportComboDto clientDiskReport = submitReportDao.getReportByDiskFormat(report.getDiskFormat());
		        if(clientDiskReport != null) {
				if(report.getDiskFormat().contains("TELEMAX")) {
					String invoiceNum = Long.toString(invoiceNumber);
					fileName = "A"+invoiceNum.substring(invoiceNum.length()-6)+ "." + clientDiskReport.getReportFormats().toLowerCase();
				}else {
					fileName = invoiceNumber + "." + clientDiskReport.getReportFormats().toLowerCase();
				}
				break;
		        }
			}
		}
		}catch(Exception e) {
			commonDao.saveScheduleJobLog(invoiceNumber+"", jobType, "Exception while retrieving Cost Code Filename");
			throw new Exception("Exception while retrieving Cost Code Filename");
		}
		return fileName;
	}

	private void generateBatchEntryAuditReportFromSubmitReport(PreInvoiceAuditDto preInvoiceAuditDto) throws Exception {
		Map<String, String> parameterMap = this.prepareBatchEntryAuditRequest(preInvoiceAuditDto);
		File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"),
				preInvoiceAuditDto.getBatchEntryRpName() + ".pdf");
		if(!resultFile.exists()) {
			submitReportService.buildReport(parameterMap);
			resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"),
					preInvoiceAuditDto.getBatchEntryRpName() + ".pdf");
			File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"),
					preInvoiceAuditDto.getBatchEntryRpName() + ".jprint");
			JasperExportManager.exportReportToPdfFile(jprintFile.getAbsolutePath(),
					resultFile.getAbsolutePath());
			try {
				if(resultFile.exists()) {
					jprintFile.delete();
				}
			} catch (Exception e) {
				commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId()+"", jobType, "File delete failed "+e.getMessage());
			}
		}
	}


	private Map<String, String> prepareBatchEntryAuditRequest(PreInvoiceAuditDto preInvoiceAuditDto) {
		Integer reportID = reportGroupDetailDao.getReportIdByName("Batch Entry Audit");
		Map<String, String> parameterMap = new HashMap<String, String>();
		parameterMap.put("pInvoiceGroup_from", String.valueOf(preInvoiceAuditDto.getInvoiceGroupId()));
		parameterMap.put("pInvoiceGroup_to", String.valueOf(preInvoiceAuditDto.getInvoiceGroupId()));
		parameterMap.put("pAggregateBy", "Timecard");
		parameterMap.put("pRadioButton", "Contract Type");
		parameterMap.put("pPrintParams", "false");
		parameterMap.put("pRptFmt", "PDF");
		parameterMap.put("reportId", String.valueOf(reportID));
		parameterMap.put("isCrystal", "0");
		parameterMap.put("pdfOnly", "0");
		parameterMap.put("userViewable", "1");
		parameterMap.put("pUserId", "0");
		parameterMap.put("userName", "0");
		parameterMap.put("peor", "1");
		parameterMap.put("reportSubmitType", "0");
		parameterMap.put("exportDirectory", "UserSubmitted");
		parameterMap.put("userName", environment.getProperty("VAR_EXPORT_DIR"));
		parameterMap.put("isInvoicePushToFMS", "true");
		parameterMap.put("batchEntryFileName", preInvoiceAuditDto.getBatchEntryRpName());
		return parameterMap;
	}


	private String getBatchEntryAuditFileName(String fileName, String batchId, Long invoiceGrpId) {
		String batchEntryFileName = "batch_entry_audit_edit_"+ invoiceGrpId;
		
		if(fileName != null && fileName.contains("_INVOICE_")) {
			batchEntryFileName = fileName.replace("_INVOICE_", "_BATCHAUDIT_");
		}
		
		return batchEntryFileName;
	}


	private PreInvoiceAuditDto preparePreAuditDtoForReports(PreInvoiceAuditDto preInvoiceAuditDto) {
		PreInvoiceAuditDto dto = new PreInvoiceAuditDto();
		dto.setReportGroupId(preInvoiceAuditDto.getReportGroupId());
		dto.setInvoiceGroupId(preInvoiceAuditDto.getInvoiceGroupId());
		dto.setInvoiceGroupStatus(preInvoiceAuditDto.getInvoiceGroupStatus());
		dto.setProjectId(preInvoiceAuditDto.getProjectId());
		dto.setIsCheckReissue(preInvoiceAuditDto.getIsCheckReissue());
		dto.setUserId(String.valueOf(preInvoiceAuditDto.getUpdateUser()));
		return dto;
	}

	private FileDataVO prepareUploadMetaData(PreInvoiceAuditDto preInvoiceAuditDto, FileDataVO fileDataVO) throws ParseException {
		Map<String, Object> map = new HashMap<>();
		JSONParser parser = new JSONParser();
		Calendar cal = Calendar.getInstance();
		SimpleDateFormat ft = new SimpleDateFormat("yyyy-MM-dd");
		String weekEnding = null;
		String day = null;
		String month = null;
		Map<String, String> studioPlusMap = new HashMap<>();
		String metaAttributes = "{\"batchId\" : \"" + preInvoiceAuditDto.getBatchList() + "\"}";
		
		if(fileDataVO.getClientParentName() == null && preInvoiceAuditDto.getClientParentId() != null) {
			List<ClientHeaderComboDto> clientDetails = clientDao.getClientDetailByClientId(preInvoiceAuditDto.getClientParentId());
			if(clientDetails != null && !clientDetails.isEmpty()) {
				fileDataVO.setClientParentName(clientDetails.get(0).getClientName());
			}
		}
		org.json.simple.JSONArray json = (org.json.simple.JSONArray) parser.parse(environment.getProperty("INVOICE_META_DATA"));
		for (int i = 0; i < json.size(); i++) {
			org.json.simple.JSONObject obj = (org.json.simple.JSONObject) json.get(i);
			if(obj.get("INV_GRP_ID") != null) {
				map.put(obj.get("INV_GRP_ID").toString(), preInvoiceAuditDto.getInvoiceGroupId());
			}
			if(obj.get("CL_NAME") != null) {
				map.put(obj.get("CL_NAME").toString(), preInvoiceAuditDto.getClientName());
			}
			if(obj.get("AM_CUST_NUM") != null) {
				map.put(obj.get("AM_CUST_NUM").toString(), preInvoiceAuditDto.getAmcustomerNumber());	
			}
			if(obj.get("P_CL_NAME") != null) {
				map.put(obj.get("P_CL_NAME").toString(), fileDataVO.getClientParentName()); //parent clName
			}
			if(obj.get("P_CL_ID") != null) {
				map.put(obj.get("P_CL_ID").toString(), preInvoiceAuditDto.getClientParentId()); //parent clId
			}
			if(obj.get("JOB_ID") != null) {
				map.put(obj.get("JOB_ID").toString(), preInvoiceAuditDto.getProjectId()); // job id
			}
			if(obj.get("INVOICE_DATE") != null) {
				map.put(obj.get("INVOICE_DATE").toString(), preInvoiceAuditDto.getPayDate());
			}
			if(obj.get("CHECK_DATE") != null) {
				map.put(obj.get("CHECK_DATE").toString(), preInvoiceAuditDto.getPayDate());
			}
			if(obj.get("BATCH_ID") != null) {
				map.put(obj.get("BATCH_ID").toString(), preInvoiceAuditDto.getBatchList());
					studioPlusMap.put("MetaAttributes", metaAttributes);
			}
			if(obj.get("OFC_ID") != null) {
				map.put(obj.get("OFC_ID").toString(), preInvoiceAuditDto.getOfficeId());
			}
			if(obj.get("OFC_NAME") != null) {
				map.put(obj.get("OFC_NAME").toString(), preInvoiceAuditDto.getOfficeName());
			}
			if(obj.get("INV_NUM") != null) {
				map.put(obj.get("INV_NUM").toString(), preInvoiceAuditDto.getInvoiceNumber());
			}
			if(obj.get("CL_ID") != null) {
				map.put(obj.get("CL_ID").toString(), preInvoiceAuditDto.getClientId());
			}
			if(obj.get("PROJ_NAME") != null) {
				map.put(obj.get("PROJ_NAME").toString(), preInvoiceAuditDto.getProjectName());
			}
			if(obj.get("PROJ_ID") != null) {
				map.put(obj.get("PROJ_ID").toString(), preInvoiceAuditDto.getProjectId());
			}
			if(obj.get("CATEGORY_NAME") != null) {
				map.put(obj.get("CATEGORY_NAME").toString(), ApplicationConstants.STUDIO_PLUS_CATEGORY);
			}
			if(obj.get("INVOICE_TYPE")!=null) {
				map.put(obj.get("INVOICE_TYPE").toString(), ApplicationConstants.STUDIO_PLUS_INVOICE_TYPE_NORMAL);
			}
			if(obj.get("WEEK_ENDING")!=null) {
				try {
					cal.setTime(ft.parse(preInvoiceAuditDto.getPayDate()));
				} catch (java.text.ParseException e) {
					commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId()+"", jobType, "Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
				//Calculate weekending date, cal.add(current date, No of days till weekend)
				cal.add(Calendar.DATE, cal.get(Calendar.DAY_OF_WEEK) != Calendar.SATURDAY  ?  Calendar.FRIDAY - cal.get(Calendar.DAY_OF_WEEK) : 6 );
				//extracting day & Month of date, 
				day = cal.get(Calendar.DAY_OF_MONTH) < 10 ? "0"+cal.get(Calendar.DAY_OF_MONTH) : cal.get(Calendar.DAY_OF_MONTH)+"";
				month = (cal.get(Calendar.MONTH)+1 < 10 ? "0"+(cal.get(Calendar.MONTH)+1) : (cal.get(Calendar.MONTH)+1)+""); //Month starts from 0
				//building weekending date, in desired format mm-dd-yyyy
				weekEnding = month +"-"+ day +"-"+  cal.get(cal.YEAR);
				map.put(obj.get("WEEK_ENDING").toString(), weekEnding);
				
			}
			
		}
		fileDataVO.setInvoiceAuditMetadataMap(map);
			fileDataVO.setStudioPlusMetadataMap(studioPlusMap);
		return fileDataVO;
	}
	
	private String prepareClientName(List<PreInvoiceAuditDto> dataFromDbForReports) {
		List<Integer> clientIds  = new ArrayList<Integer>();
		HashMap<String,String> map = new HashMap<>();
		for (PreInvoiceAuditDto preInvoiceAuditDto : dataFromDbForReports) {
			if(!map.containsKey(String.valueOf(preInvoiceAuditDto.getClientId()))) {
				clientIds.add(preInvoiceAuditDto.getClientId());
				map.put(String.valueOf(preInvoiceAuditDto.getClientId()), preInvoiceAuditDto.getClientName());
				//System.out.println(" data debug :: " +String.valueOf(preInvoiceAuditDto.getClientId()) + "         " +  preInvoiceAuditDto.getClientName());
			}
		}
		Collections.sort(clientIds);
		return this.commaSeperatedStringByList(clientIds, map);
	}
	private String commaSeperatedStringByList(List<Integer> clientIds, HashMap<String,String> map ) {
		String namesStr = "";
		for(Integer name : clientIds)
		{
			if(namesStr.length() > 0) {
				namesStr = namesStr+","+map.get(String.valueOf(name));
			} else {
				namesStr = namesStr+map.get(String.valueOf(name));
			}
		}
		return namesStr;
	}
	private String prepareProjectName(List<PreInvoiceAuditDto> dataFromDbForReports) {
		List<Integer> projectIds  = new ArrayList<Integer>();
		HashMap<String,String> map = new HashMap<>();
		for (PreInvoiceAuditDto preInvoiceAuditDto : dataFromDbForReports) {
			if(!map.containsKey(String.valueOf(preInvoiceAuditDto.getProjectId())) && !projectIds.contains(preInvoiceAuditDto.getProjectId())) {
				projectIds.add(preInvoiceAuditDto.getProjectId());
				map.put(String.valueOf(preInvoiceAuditDto.getProjectId()), preInvoiceAuditDto.getProjectName());
			}
		}
		Collections.sort(projectIds);
		return this.commaSeperatedStringByList(projectIds, map);
	}
	
	private String getReportName(Integer projectId, Integer reportGroupId, Long invoiceGroupId, String clName, String projectName) throws Exception {
		String collatedName = null;
		List<ReportGroupAutomationDetailDto> automationDetail = gtnCalculationService.getReportGroupAutomationDetailList(projectId, reportGroupId);
		if (automationDetail.size() == 0) {
			// If not reports set up under report group
			String errorMessage = "No reports are configured for idProject " + projectId + " - idReportGroup " + reportGroupId;
			commonDao.saveScheduleJobLog(invoiceGroupId+"", jobType, errorMessage);
		} else {
			List<Object[]> consolidatedReports = submitReportDao.adjestmentConsolidatedReportInfo(invoiceGroupId);
			if(consolidatedReports == null || consolidatedReports.isEmpty()) {
				List<PreInvoiceAuditDto> dataFromDbForReports = preInvoiceAuditDao.getInvoiceDataForReport(invoiceGroupId);
				String clientName = this.prepareClientName(dataFromDbForReports);
				projectName = this.prepareProjectName(dataFromDbForReports);
				PreInvoiceAuditDto dataFromDbForReport  = null;
				if(!dataFromDbForReports.isEmpty()) {
					dataFromDbForReport  = dataFromDbForReports.get(0);
					if(dataFromDbForReports.size() > 1) {
						dataFromDbForReport.setBatchList(",");
					}
				}

				collatedName = ReportUtil.getCollatedNameNew(clientName, projectName, dataFromDbForReport.getInvoiceList(), false, dataFromDbForReport.getBatchList(), invoiceGroupId);
			} else {
				collatedName = ReportUtil.getCollatedName(automationDetail.get(0).getProjectName(), invoiceGroupId, true);
			}
			if(collatedName.length() > 200) {
				collatedName = ReportUtil.getCollatedName(automationDetail.get(0).getProjectName(), invoiceGroupId, true);
			}
		}
		return collatedName;
	}
	
	private void uploadBatchCoverSheet(FileDataVO fileDetailsVo, Map<String, Object> invoiceAuditMetadataMap, Map<String, FMSDataVO> responseMap, AuthResponse authResponse,PreInvoiceAuditDto preInvoiceAudit) throws Exception {
		
		String paramId=fileDetailsVo.getInvoiceGroupId()+"";
		commonDao.saveScheduleJobLog(paramId, jobType, "upload batch cover sheet funtion STARTS");
		FileDataVO fileDetails = new FileDataVO();
		BeanUtils.copyProperties(fileDetails, fileDetailsVo);
			
		PreInvoiceAuditDto preInvoiceAuditDto = new  PreInvoiceAuditDto();
		BeanUtils.copyProperties(preInvoiceAuditDto, preInvoiceAudit);
		
		Integer CommonClientId= fileDetails.getClientId();
		Integer CommonProjectId= fileDetails.getProjectId();
		String reportName="Batch Cover Sheet";
		String fileName;
		
		Integer reportID = reportGroupDetailDao.getReportIdByName(reportName);
		
		List<Map<String, String>> batchDetails = null;
		
		batchDetails = submitReportDao.getBatchesForBatchCoverSheetByInvoiceGroupId(fileDetails.getInvoiceGroupId());
		
		for(Map<String, String> batchDetail : batchDetails) {
			String clientId = String.valueOf(batchDetail.get("clientId"));
			String projectId = String.valueOf(batchDetail.get("projectId"));
			String batchId = String.valueOf(batchDetail.get("batchId"));
			
			ProjectInfoVO projectInfoVO = projectDao.getProjectNameByIdFromXml(Integer.parseInt(projectId));			
			fileDetails.setProjectId(projectInfoVO.getProjectId());
			fileDetails.setProjectName(projectInfoVO.getProjectName());			
			fileDetails.setClientId(projectInfoVO.getClientId());
			fileDetails.setClientParentId(projectInfoVO.getParentClientId());
			fileDetails.setClientName(projectInfoVO.getClientName());
			fileDetails.setProjectOrganizationId(projectInfoVO.getProjectOrgId());
			fileDetails.setClientOrganizationId(projectInfoVO.getClientOrgId());
			fileDetails.setClientParentOrgId(projectInfoVO.getParentClientOrgId());
			fileDetails.setClientParentName(projectInfoVO.getParentClientName());
			fileDetails.setFileExtn("xls");
			fileDetails.setDestinationSourceId(null);
			
			if(fileDetails.getProjectOrganizationId() == null || fileDetails.getProjectOrganizationId() == 0) {
				commonDao.saveScheduleJobLog(paramId, jobType, "FMS Org Started for batch "+batchId);
				fileDetails = createOrgServiceV2.createOrg(fileDetails,authResponse);
				commonDao.saveScheduleJobLog(paramId, jobType, "FMS Org Completedfor batch "+batchId);
			}
			if(CommonUtil.nullCheck( projectInfoVO.getClientOrgId()) != 0) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Update Client Org in FMSfor batch "+batchId);
				createOrgServiceV2.updateOrganization(fileDetails.getClientName(), fileDetails.getToken(), fileDetails.getClientId(), fileDetails.getClientOrganizationId(),fileDetails.getInvoiceGroupId());
			}
			if(projectInfoVO.getProjectOrgId() != null && fileDetails.getProjectOrganizationId() != null) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Update Project Org in FMSfor batch "+batchId);
				createOrgServiceV2.updateOrganization(fileDetails.getProjectName(), fileDetails.getToken(), fileDetails.getProjectId(), fileDetails.getProjectOrganizationId(),fileDetails.getInvoiceGroupId());
			}
			
			commonDao.saveScheduleJobLog(paramId, jobType,reportName+" for batch "+batchId+ " Started");
					
			fileName = reportName + "_"+batchId+"_"+fileDetails.getInvoiceGroupId();
			String pattern = ".*\\d+.*";
			if(!fileName.toString().matches(pattern)){
				throw new Exception("Invalid file name");
			}
			Map<String, String> parameters = new LinkedHashMap<String, String>();
			parameters.put("Batch_Id", batchId);
			parameters.put("reportId", reportID.toString());
			parameters.put("Rpt_Fmt", "XLS");
			parameters.put("User_Id", "0");
			parameters.put("isCrystal", "0");
			parameters.put("pdfOnly", "0");
			parameters.put("userViewable", "1");
			parameters.put("reportName", fileName);
			parameters.put("outputFileName", fileName);
			
			submitReportService.buildReport(parameters);

			preInvoiceAuditDto.setRpName(fileName);
			fileDetails.setFileName(StringEscapeUtils.escapeHtml(fileName));
			preInvoiceAuditDto.setClientId(Integer.parseInt(clientId));
			preInvoiceAuditDto.setProjectId(Integer.parseInt(projectId));
			
			commonDao.saveScheduleJobLog(paramId, jobType,"prepare meta deta for project "+preInvoiceAuditDto.getProjectId()+" for batch "+batchId);
			this.prepareUploadMetaData(preInvoiceAuditDto, fileDetails);
			
			commonDao.saveScheduleJobLog(paramId, jobType, URLEncoder.encode(fileName)+StringEscapeUtils.escapeHtml("Upload Started for batch ")+StringEscapeUtils.escapeHtml(batchId));
			responseMap = uploadAPIService.uploadCall(fileDetails, fileDetails.getInvoiceAuditMetadataMap(), responseMap, authResponse);
			if(responseMap != null) {
				commonDao.saveScheduleJobLog(paramId, jobType, StringEscapeUtils.escapeHtml(fileName)+"Upload Completed for batch "+batchId);
				commonDao.uploadReportFileReference(fileDetails.getInvoiceGroupId().longValue(),responseMap.get("FileRefId").getFileRefId(),reportID,fileName,Integer.parseInt(environment.getProperty("CAPSPAY_SCHEDULER").trim()));
			}

			commonDao.saveScheduleJobLog(paramId, jobType,reportName+" for batch "+batchId+ "Finished");
		}
		preInvoiceAuditDto.setClientId(CommonClientId);
		preInvoiceAuditDto.setProjectId(CommonProjectId);
		
		commonDao.saveScheduleJobLog(paramId, jobType, "upload batch cover sheet funtion ENDS");
	}
	//TODO : add BAE metadata 
	private FileDataVO prepareBAEMetaData(BatchAuditEntryDto batchAuditEntryDto, FileDataVO fileDataVO) throws ParseException {
		Map<String, Object> map = new HashMap<>();
		JSONParser parser = new JSONParser();
		
		if(fileDataVO.getClientParentName() == null && batchAuditEntryDto.getClientParentId() != null) {
			List<ClientHeaderComboDto> clientDetails = clientDao.getClientDetailByClientId(batchAuditEntryDto.getClientParentId());
			if(clientDetails != null && !clientDetails.isEmpty()) {
				fileDataVO.setClientParentName(clientDetails.get(0).getClientName());
			}
		}
		org.json.simple.JSONArray json = (org.json.simple.JSONArray) parser.parse(environment.getProperty("BAE_META_DATA"));
		for (int i = 0; i < json.size(); i++) {
			org.json.simple.JSONObject obj = (org.json.simple.JSONObject) json.get(i);
			if(obj.get("InvoiceGroupId") != null) {
				map.put(obj.get("InvoiceGroupId").toString(), batchAuditEntryDto.getInvoiceGroupId());
			}
			if(obj.get("ClientName") != null) {
				map.put(obj.get("ClientName").toString(), batchAuditEntryDto.getClientName());
			}
			if(obj.get("AmCustomerNumber") != null) {
				map.put(obj.get("AmCustomerNumber").toString(), batchAuditEntryDto.getAmcustomerNumber());	
			}
			if(obj.get("ParentClientName") != null) {
				map.put(obj.get("ParentClientName").toString(), fileDataVO.getClientParentName()); //parent clName
			}
			if(obj.get("ParentClientId") != null) {
				map.put(obj.get("ParentClientId").toString(), batchAuditEntryDto.getClientParentId()); //parent clId
			}
			if(obj.get("InvoiceDate") != null) {
				map.put(obj.get("InvoiceDate").toString(), batchAuditEntryDto.getPayDate());
			}
			if(obj.get("CheckDate") != null) {
				map.put(obj.get("CheckDate").toString(), batchAuditEntryDto.getPayDate());
			}
			if(obj.get("BatchId") != null) {
				map.put(obj.get("BatchId").toString(), batchAuditEntryDto.getBatchList());
			}
			if(obj.get("OfficeId") != null) {
				map.put(obj.get("OfficeId").toString(), batchAuditEntryDto.getOfficeId());
			}
			if(obj.get("Office") != null) {
				map.put(obj.get("Office").toString(), batchAuditEntryDto.getOfficeName());
			}
			if(obj.get("InvoiceNo") != null) {
				map.put(obj.get("InvoiceNo").toString(), batchAuditEntryDto.getInvoiceNumber());
			}
			if(obj.get("ClientId") != null) {
				map.put(obj.get("ClientId").toString(), batchAuditEntryDto.getClientId());
			}
			if(obj.get("ProjectName") != null) {
				map.put(obj.get("ProjectName").toString(), batchAuditEntryDto.getProjectName());
			}
			if(obj.get("ProjectNumber") != null) {
				map.put(obj.get("ProjectNumber").toString(), batchAuditEntryDto.getProjectId());
			}
			if(obj.get("ProjectId") != null) {
				map.put(obj.get("ProjectId").toString(), batchAuditEntryDto.getProjectId());
			}
			}
		fileDataVO.setInvoiceAuditMetadataMap(map);
			return fileDataVO;
	}
	@Override
	public Map<String, FMSDataVO> processBatchEntryAudit(BatchAuditEntryDto batchAuditEntryDto,
			AuthResponse authResponse, Map<String, FMSDataVO> responseMap) throws Exception{
			String paramId=batchAuditEntryDto.getInvoiceGroupId()+"";
				   jobType="BAE";
		//logger.info("Process invoice packet start - :"+preInvoiceAuditDto.getInvoiceGroupId());
		commonDao.saveScheduleJobLog(paramId, jobType, "Process BatchAuditEntry start");
		String errorMsg="";
		try {
			String reportNameFromDB = invoiceDao.getReportNameByInvoiceGrpId(batchAuditEntryDto.getInvoiceGroupId(), ApplicationConstants.INVOICE);
			String fileName = null;
			if(reportNameFromDB == null || reportNameFromDB.trim().isEmpty()) {
				fileName = getReportName(batchAuditEntryDto.getProjectId(), batchAuditEntryDto.getReportGroupId(), batchAuditEntryDto.getInvoiceGroupId(), batchAuditEntryDto.getClientName(), batchAuditEntryDto.getProjectName());
			} else {
				fileName = reportNameFromDB;
			}
			String batchEntryAuditFileName = this.getBatchEntryAuditFileName(fileName, batchAuditEntryDto.getBatchList(), batchAuditEntryDto.getInvoiceGroupId());
			FileDataVO fileDetailsVo = new FileDataVO();
			
			fileDetailsVo.setFileName(fileName);
			fileDetailsVo.setBatchEntryAuditFileName(batchEntryAuditFileName);
			//fileDetailsVo.setBatchEntryFileRefId(batchAuditEntryDto.getBatchEntryFileRefId());
			List<ReportGroupAutomationDetailDto> automationDetail = gtnCalculationService.getReportGroupAutomationDetailList(batchAuditEntryDto.getProjectId(), batchAuditEntryDto.getReportGroupId());
			
			if(automationDetail == null) {
				commonDao.saveScheduleJobLog(paramId, jobType, "Reports list is empty(automationDetail for project id "+batchAuditEntryDto.getProjectId()+" and report group id "+batchAuditEntryDto.getReportGroupId());
			}else {
				commonDao.saveScheduleJobLog(paramId, jobType, automationDetail.size()+"");
			}
			fileDetailsVo.setProjectId(batchAuditEntryDto.getProjectId());
			ProjectInfoVO projectInfoVO = projectDao.getProjectNameByIdFromXml(batchAuditEntryDto.getProjectId());
			String projectName = projectInfoVO.getProjectName();
			fileDetailsVo.setProjectName(projectName);			
			fileDetailsVo.setClientId(projectInfoVO.getClientId());
			fileDetailsVo.setClientParentId(projectInfoVO.getParentClientId());
			fileDetailsVo.setClientName(projectInfoVO.getClientName());
			fileDetailsVo.setInvoiceGroupId(batchAuditEntryDto.getInvoiceGroupId());
			fileDetailsVo.setProjectOrganizationId(projectInfoVO.getProjectOrgId());
			fileDetailsVo.setDestinationSourceId(null);
			fileDetailsVo.setStudioPlusRequest(true);
			fileDetailsVo.setClientOrganizationId(projectInfoVO.getClientOrgId());
			fileDetailsVo.setClientParentOrgId(projectInfoVO.getParentClientOrgId());
			fileDetailsVo.setClientParentName(projectInfoVO.getParentClientName());

			String FmsUrl = environment.getProperty("FMS_BASE_URL");
			String userName = environment.getProperty("FMS_USER_NAME");
			String pasword = environment.getProperty("FMS_USER_PWD");
			if(StringUtils.isNotEmpty(FmsUrl) && StringUtils.isNotEmpty(userName) && StringUtils.isNotEmpty(pasword)) {
				//Create Org structure on FMS
				if(fileDetailsVo.getProjectOrganizationId() == null || fileDetailsVo.getProjectOrganizationId() == 0) {
					commonDao.saveScheduleJobLog(paramId, jobType, "FMS Org Started");
					fileDetailsVo = createOrgServiceV2.createOrg(fileDetailsVo,authResponse);
					commonDao.saveScheduleJobLog(paramId, jobType, "FMS Org Completed");
				}
				if(CommonUtil.nullCheck( projectInfoVO.getClientOrgId()) != 0) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Update Client Org in FMS");
					createOrgServiceV2.updateOrganization(fileDetailsVo.getClientName(), fileDetailsVo.getToken(), fileDetailsVo.getClientId(), fileDetailsVo.getClientOrganizationId(),fileDetailsVo.getInvoiceGroupId());
				}
				if(projectInfoVO.getProjectOrgId() != null && fileDetailsVo.getProjectOrganizationId() != null) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Update Project Org in FMS");
					createOrgServiceV2.updateOrganization(fileDetailsVo.getProjectName(), fileDetailsVo.getToken(), fileDetailsVo.getProjectId(), fileDetailsVo.getProjectOrganizationId(),fileDetailsVo.getInvoiceGroupId());
				}
				batchAuditEntryDto.setBatchEntryRpName(batchEntryAuditFileName);
				File batchEntryResultFile = new File(environment.getProperty("FILESERVER_OUTPATH"),
						batchAuditEntryDto.getBatchEntryRpName() + ".pdf");
				
				//If file not available in Generate reports it will go to submit reports process
				if(!batchEntryResultFile.exists()) {
					commonDao.saveScheduleJobLog(paramId, jobType, "BEA Not Exist");
					PreInvoiceAuditDto	preInvoiceAuditDto=new PreInvoiceAuditDto();
					BeanUtils.copyProperties(preInvoiceAuditDto, batchAuditEntryDto);
					this.generateBatchEntryAuditReportFromSubmitReport(preInvoiceAuditDto);
					commonDao.saveScheduleJobLog(paramId, jobType, "BEA Generated");
				 }else {
					 commonDao.saveScheduleJobLog(paramId, jobType, "BEA exist in remote server");
				 }
				fileDetailsVo.setIsInvoiceReport(true);
				fileDetailsVo=prepareBAEMetaData(batchAuditEntryDto, fileDetailsVo);
				if(responseMap == null) {
					responseMap = new HashMap<String, FMSDataVO>();
				}
				//Token timeout last for 24 hrs, hence generating single token per scheduled call
				if(authResponse==null || authResponse.getAccessToken() == null) {
					commonDao.saveScheduleJobLog(paramId, jobType, "No Token");
					authResponse = commonController.fmsAuthentication("processInvoicePacket","");
				}
				
				//Start file Upload to FMS
				commonDao.saveScheduleJobLog(paramId, jobType, "BAE Upload File Started");
				responseMap = uploadAPIService.uploadCall(fileDetailsVo, fileDetailsVo.getInvoiceAuditMetadataMap(), responseMap, authResponse);
				commonDao.saveScheduleJobLog(paramId, jobType, "BAE Upload File Completed");
				
				try {
					String status = environment.getProperty("PROD_JOB_SERVER");
//					logger.debug("Status " + status);
					if(status != null && status.equals("Y")) {
//						logger.debug("before deleting all files");
						if(batchEntryResultFile.exists()) {
							batchEntryResultFile.delete();
						}
						
					}
				} catch (Exception e) {
					commonDao.saveScheduleJobLog(paramId, jobType, "Error while delete files "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}else {
				commonDao.saveScheduleJobLog(paramId, jobType, "FMS Configuration is not available in this environment");
			}
			
		}catch(Exception e) {
			commonDao.saveScheduleJobLog(paramId, jobType, "Error while Processing"+batchAuditEntryDto.getInvoiceGroupId() +"due to"+ e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage() );
			throw new Exception("Error while processing " + batchAuditEntryDto.getInvoiceGroupId() + " Invoice group id due to "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}

		return responseMap;
	}

}
