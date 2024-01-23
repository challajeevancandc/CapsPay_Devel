package com.capspay.service.eor.impl;

import java.io.File;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.io.FilenameUtils;
import org.apache.commons.lang.StringUtils;
import org.json.simple.parser.JSONParser;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dao.reports.ReportGroupDetailDao;
import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.projects.BatchDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.quartz.schedule.CreateOrgServiceV2;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.ProjectInfoVO;
import com.capspay.quartz.schedule.vo.StudioPlusFileUploadVO;
import com.capspay.service.batch.TimecardService;
import com.capspay.service.client.ClientService;
import com.capspay.service.eor.PreInvoicePacketService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.upload.studioplus.StudioPlusUserService;
import com.capspay.upload.studioplus.vo.CreateOrgResponse;
import com.capspay.upload.studioplus.vo.FileUploadFinishResponseDto;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.FileUploadDestinationEnum;
import com.capspay.utils.UploadTypeEnum;
import com.capspay.utils.reports.ReportUtil;

import net.sf.jasperreports.engine.JasperExportManager;

/**
 * 
 * @author ktonduru
 * This service is used to process Client BEA packet data to FMS
 *
 */

@Service(value = "preInvoicePacketService")
public class PreInvoicePacketServiceImpl implements PreInvoicePacketService {

	private static final Logger logger = LoggerFactory.getLogger(PreInvoicePacketServiceImpl.class);


	@Autowired
	Environment environment;

	@Autowired
	UploadAPIService UploadAPIService;

	@Autowired
	SubmitReportService submitReportService;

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
	StudioPlusOrganizationService studioPlusOrganizationService;
	
	@Autowired
	StudioPlusUserService studioPlusUserService;

	@Autowired
	private ClientService clientService;
	
	@Autowired
	TimecardService timecardService;
	
	@Autowired
	CommonDao commonDao;

	@Override
	public Map<String, FMSDataVO> processInvoicePacket(PreInvoiceAuditDto preInvoiceAuditDto,
			AuthResponse authResponse, Map<String, FMSDataVO> responseMap, StudioPlusFileUploadVO uploadVO) throws Exception{
		logger.info("PreInvoicePacketServiceImpl -> processInvoicePacket");
		String errorMsg="";
		boolean status=false;
		try {
			String reportNameFromDB = null;
			String fileName = null;
			Map<String, String> reportFilesMap = new HashMap<String, String>();
			String FmsUrl = environment.getProperty("FMS_BASE_URL");
			String userName = environment.getProperty("FMS_USER_NAME");
			String pasword = environment.getProperty("FMS_USER_PWD");
			
			
			if (preInvoiceAuditDto.getType() == UploadTypeEnum.PREINVOICE || preInvoiceAuditDto.getType() == UploadTypeEnum.INVOICE) {
				reportNameFromDB = invoiceDao.getReportNameByInvoiceGrpId(preInvoiceAuditDto.getInvoiceGroupId(), ApplicationConstants.INVOICE);
			} else if (preInvoiceAuditDto.getType()==UploadTypeEnum.CLIENTBEA) {
				reportNameFromDB = invoiceDao.getReportNameByInvoiceGrpId(preInvoiceAuditDto.getInvoiceGroupId(), ApplicationConstants.CLIENT_BATCH_ENTRY);
			}
			
			if(reportNameFromDB == null || reportNameFromDB.trim().isEmpty()) {
				fileName = getReportName(preInvoiceAuditDto.getProjectId(), preInvoiceAuditDto.getReportGroupId(), preInvoiceAuditDto.getInvoiceGroupId(), preInvoiceAuditDto.getClientName(), preInvoiceAuditDto.getProjectName());
				if(preInvoiceAuditDto.getType() == UploadTypeEnum.CLIENTBEA) {
					fileName = this.getClientBatchEntryAuditFileName(fileName, preInvoiceAuditDto.getBatchList());
					reportFilesMap.put(uploadVO.getBatches(), fileName);
				} else if(preInvoiceAuditDto.getType() == UploadTypeEnum.PREINVOICE) {
					fileName = this.getPreInvoiceFileName(fileName, preInvoiceAuditDto.getBatchList());
					reportFilesMap.put(uploadVO.getBatches(), fileName);
				}else if(preInvoiceAuditDto.getType() == UploadTypeEnum.TCRPT) {
					if(!uploadVO.getBatches().contains("-")) {
						String batch = uploadVO.getBatches().contains("*") ? uploadVO.getBatches().replaceAll("\\*", "") : uploadVO.getBatches();
						fileName = this.getTcRptName(preInvoiceAuditDto.getClientName(), preInvoiceAuditDto.getProjectName(), batch);
						reportFilesMap.put(batch, fileName);
					}else {
						String [] batches = uploadVO.getBatches().split("-");
						for(String batch : batches) {
							batch=batch.contains("*") ? batch.replaceAll("\\*", "") : batch;
							reportNameFromDB = this.getTcRptName(preInvoiceAuditDto.getClientName(), preInvoiceAuditDto.getProjectName(), batch);
							reportFilesMap.put(batch, reportNameFromDB);
							reportNameFromDB=null;
						}
					}
				}
			} else {
				fileName = reportNameFromDB;
				reportFilesMap.put(uploadVO.getBatches(), fileName);
			}
			
			
			logger.debug(preInvoiceAuditDto.getInvoiceGroupId()+"->"+fileName);
			ProjectInfoVO projectInfoVO = projectDao.getProjectNameByIdFromXml(preInvoiceAuditDto.getProjectId());
			FileDataVO fileDetailsVo = new FileDataVO();
			
			fileDetailsVo.setFileName(fileName!=null ? fileName : "");
			fileDetailsVo.setProjectId(preInvoiceAuditDto.getProjectId());
			fileDetailsVo.setProjectName(projectInfoVO.getProjectName());
			fileDetailsVo.setProjectOrganizationId(projectInfoVO.getProjectOrgId());
			fileDetailsVo.setClientId(preInvoiceAuditDto.getClientId());
			fileDetailsVo.setClientName(projectInfoVO.getClientName());
			fileDetailsVo.setClientOrganizationId(projectInfoVO.getClientOrgId());
			fileDetailsVo.setInvoiceGroupId(preInvoiceAuditDto.getInvoiceGroupId());
			fileDetailsVo.setType(preInvoiceAuditDto.getType());
			fileDetailsVo.setStudioPlusRequest(true);
			fileDetailsVo.setStudioPlusUserRequest(true);
			
			
			// Start of reports upload
			if(environment.getProperty("STUDIO_CLIENT")!= null && !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
				if(projectInfoVO.getIsStudioPlusClientFolderCreated() != null && projectInfoVO.getIsStudioPlusClientFolderCreated() > 0) {
					logger.debug(preInvoiceAuditDto.getClientId()+" - > Client onboarded");
					//Create Org structure on Studio+
					if(projectInfoVO.getIsStudioPlusFolderCreated() == null || projectInfoVO.getIsStudioPlusFolderCreated() == 0) {
						logger.debug(preInvoiceAuditDto.getInvoiceGroupId()+" -> org creation"+preInvoiceAuditDto.getClientId()+"|"+preInvoiceAuditDto.getProjectId());
						CreateOrgResponse createOrgResponse = studioPlusOrganizationService.createOrgProcess(fileDetailsVo);
						if(createOrgResponse.getErrors() == null) {
							projectDao.updateStudioPlusOrgStatus(fileDetailsVo.getProjectId(), 1);
							logger.debug("Folder creation done");
							List<StudioPlusClientCoordinatorDto> coordinatorList = clientService.getclientCoordinatorList(fileDetailsVo.getClientId());
							for(StudioPlusClientCoordinatorDto coordinator : coordinatorList ) {
								studioPlusUserService.addUserToOrgProcess(fileDetailsVo, coordinator);
							}
						}else {
							errorMsg = errorMsg+"Error contacting Studio+ for Invoice group ID "+preInvoiceAuditDto.getInvoiceGroupId();
							logger.error(errorMsg);
							for(int i=0;i<createOrgResponse.getErrors().length;i++) {
								logger.error(createOrgResponse.getErrors()[i].getMessage());
							}
							throw new Exception(errorMsg);
						}
					}

					fileDetailsVo.setDestinationSourceId(FileUploadDestinationEnum.STUDIO_PLUS.ordinal()); 
					
					if(StringUtils.isNotEmpty(FmsUrl) && StringUtils.isNotEmpty(userName) && StringUtils.isNotEmpty(pasword)) {

						fileDetailsVo =	createOrgServiceV2.createOrg(fileDetailsVo,authResponse);
						/*
					//Create Org structure on FMS
					if(fileDetailsVo.getProjectOrganizationId() == null) {
		//				logger.info("Creating Org structure on FMS");
						fileDetailsVo = createOrgServiceV2.createOrg(fileDetailsVo,authResponse);
					}
					if(projectInfoVO.getClientOrgId() != null) {
		//				logger.info("Update FMS client org - "+preInvoiceAuditDto.getClientId());
						createOrgServiceV2.createOrg(fileDetailsVo,authResponse);
		//				createOrgServiceV2.updateOrganization(fileDetailsVo.getClientName(), fileDetailsVo.getToken(), fileDetailsVo.getClientId(), projectInfoVO.getClientOrgId(),fileDetailsVo.getInvoiceGroupId());
					}
					if(projectInfoVO.getProjectOrgId() != null && fileDetailsVo.getProjectOrganizationId() != null) {
		//				logger.info("Update FMS project org - "+preInvoiceAuditDto.getProjectId());
						createOrgServiceV2.createOrg(fileDetailsVo,authResponse);
		//				createOrgServiceV2.updateOrganization(fileDetailsVo.getProjectName(), fileDetailsVo.getToken(), fileDetailsVo.getProjectId(), projectInfoVO.getProjectOrgId(),fileDetailsVo.getInvoiceGroupId());
					}
					*/

					//If files not available on Capspay-directory then below process will re-generate them
					if(reportFilesMap.keySet()!=null) {
						for(String batchFile : reportFilesMap.keySet()) {

							File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), reportFilesMap.get(batchFile) + ".pdf");
							if (!resultFile.exists()) {
								if(preInvoiceAuditDto.getType() == UploadTypeEnum.CLIENTBEA) {
									preInvoiceAuditDto.setClientBatchEntryRpName(reportFilesMap.get(batchFile));
									this.generateClientBatchEntryAuditReportFromSubmitReport(preInvoiceAuditDto);
								}else if(preInvoiceAuditDto.getType() == UploadTypeEnum.TCRPT) {
									generateTcReport(reportFilesMap.get(batchFile), preInvoiceAuditDto.getInvoiceGroupId(), batchFile, uploadVO.getReportName());
								}else{
									PreInvoiceAuditDto preAuditDtoForReports = this.preparePreAuditDtoForReports(preInvoiceAuditDto);
									submitReportService.updateBatchInvoiceOffice(preAuditDtoForReports.getInvoiceGroupId());
									submitReportService.generateReports(preAuditDtoForReports, true);
								}

							}
							//Start file Upload to Studio+ 
							fileDetailsVo.setFileName(reportFilesMap.get(batchFile));
							fileName=fileName;
							fileDetailsVo = prepareUploadMetaData(preInvoiceAuditDto, fileDetailsVo);
							if(responseMap == null) {
								responseMap = new HashMap<String, FMSDataVO>();
							}
							//responseMap = UploadAPIService.uploadPreInvoiceCall(fileDetailsVo, fileDetailsVo.getInvoiceAuditMetadataMap(), responseMap);

							FileUploadFinishResponseDto response = studioPlusOrganizationService.uploadFileToStudioPlus(fileDetailsVo);
							System.out.println(response.toString());
							logger.debug("file uoload status - "+response.getStatus());
							status = "ok".equalsIgnoreCase(response.getStatus()) ? true : false;
							fileDetailsVo.setFileUploadedtoStudioPlus(status);

							if(preInvoiceAuditDto.getType() == UploadTypeEnum.PREINVOICE || preInvoiceAuditDto.getType() == UploadTypeEnum.INVOICE) {
								invoiceDao.updateStudioPlusInvoiceUploadRefId(preInvoiceAuditDto.getInvoiceGroupId(), response.getFileReferenceId());
							}else if(preInvoiceAuditDto.getType() == UploadTypeEnum.CLIENTBEA){
								invoiceDao.updateStudioPlusClientBEAUploadRefId(preInvoiceAuditDto.getInvoiceGroupId(), response.getFileReferenceId());
							}

						}
					}


					FMSDataVO fmsDataVO = new FMSDataVO();
					fmsDataVO.setUploadedtoFMS(status);

					if(fileDetailsVo.isFileUploadedtoStudioPlus()) {
						responseMap.put("FMS-DATA", fmsDataVO);
						return responseMap;
					}else {
						throw new Exception("");
					}

				}else {
					errorMsg = errorMsg.isEmpty() ? errorMsg+"Client not onboarded on studio Plus. Reports upload did not initiate for Invoice group ID "+ preInvoiceAuditDto.getInvoiceGroupId(): errorMsg;
					logger.error(errorMsg);
					throw new Exception(errorMsg);
				}
			}else {
				logger.debug("Studio Plus Properties are not configured");
			}
		  }
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			errorMsg = errorMsg.isEmpty() ? "Error Processing Invoice group id " + preInvoiceAuditDto.getInvoiceGroupId() +"\n" : errorMsg;
			throw new Exception(errorMsg);
		}
		return responseMap;
	}

	
	private String getPreInvoiceFileName(String fileName, String batchList) {
		if(fileName != null && fileName.contains("INVOICE")) {
			fileName = fileName.replace("_INVOICE_", "_PREINVOICE_");
		}
		return fileName;
	}


	private String getClientBatchEntryAuditFileName(String fileName, String batchId) {
		String clBatchEntryFileName = "client_batch_entry_audit_edit_"+batchId;
		if(fileName != null && fileName.contains("_INVOICE_")) {
			clBatchEntryFileName = fileName.replace("_INVOICE_", "_CLIENTAUDIT_");
		} else if (fileName != null && fileName.contains("_PREINVOICE_")) {
			clBatchEntryFileName = fileName.replace("_PREINVOICE_", "_CLIENTAUDIT_");
		}
		return clBatchEntryFileName;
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


	//TODO : add metadata 
	private FileDataVO prepareUploadMetaData(PreInvoiceAuditDto preInvoiceAuditDto, FileDataVO fileDataVO) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		Map<String, Object> map = new HashMap<>();
		JSONParser parser = new JSONParser();
		Calendar cal = Calendar.getInstance();
		SimpleDateFormat ft = new SimpleDateFormat("yyyy-MM-dd");
		String weekEnding = null;
		String day = null;
		String month = null;
		Map<String, String> studioPlusMap = new HashMap<>();
		String metaAttributes = "{\"batchId\" : \"" + preInvoiceAuditDto.getBatchList()+""+ "\"}";
		commonDao.saveAPILog(methodName, "MetaData", "metaAttributes"+metaAttributes  ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
		
		
		if(fileDataVO.getClientParentName() == null && preInvoiceAuditDto.getClientParentId() != null) {
			List<ClientHeaderComboDto> clientDetails = clientDao.getClientDetailByClientId(preInvoiceAuditDto.getClientParentId()); //filedatavo do not have it ?
			if(clientDetails != null && !clientDetails.isEmpty()) {
				fileDataVO.setClientParentName(clientDetails.get(0).getClientName());
			}
		}
		org.json.simple.JSONArray json = (org.json.simple.JSONArray) parser.parse(environment.getProperty("INVOICE_META_DATA"));
		for (int i = 0; i < json.size(); i++) {
			org.json.simple.JSONObject obj = (org.json.simple.JSONObject) json.get(i);
			if(obj.get("InvoiceGroupId") != null) {
				map.put(obj.get("InvoiceGroupId").toString(), preInvoiceAuditDto.getInvoiceGroupId());
			}
			if(obj.get("ClientName") != null) {
				map.put(obj.get("ClientName").toString(), preInvoiceAuditDto.getClientName());
			}
			if(obj.get("AmCustomerNumber") != null) {
				map.put(obj.get("AmCustomerNumber").toString(), preInvoiceAuditDto.getAmcustomerNumber());	
			}
			if(obj.get("ParentClientName") != null) {
				map.put(obj.get("ParentClientName").toString(), fileDataVO.getClientParentName()); //parent clName
			}
			if(obj.get("ParentClientId") != null) {
				map.put(obj.get("ParentClientId").toString(), preInvoiceAuditDto.getClientParentId()); //parent clId
			}
			if(obj.get("JOB_ID") != null) {
				map.put(obj.get("JOB_ID").toString(), preInvoiceAuditDto.getJobId()); // job id
			}
			if(obj.get("InvoiceDate") != null) {
				map.put(obj.get("InvoiceDate").toString(), preInvoiceAuditDto.getPayDate());
			}
			if(obj.get("CheckDate") != null) {
				map.put(obj.get("CheckDate").toString(), preInvoiceAuditDto.getCheckDate());
			}
			if(obj.get("Batch") != null) {
				map.put(obj.get("Batch").toString(), preInvoiceAuditDto.getBatchList());
				studioPlusMap.put("MetaAttributes", metaAttributes);
			}
			if(obj.get("BatchId") != null) {
				map.put(obj.get("BatchId").toString(), preInvoiceAuditDto.getBatchId());
				studioPlusMap.put("MetaAttributes", metaAttributes);
			}

			if(obj.get("OfficeId") != null) {
				map.put(obj.get("OfficeId").toString(), preInvoiceAuditDto.getOfficeId());
			}
			if(obj.get("Office") != null) {
				map.put(obj.get("Office").toString(), preInvoiceAuditDto.getOfficeName());
			}
			if(obj.get("InvoiceNo") != null) {
				map.put(obj.get("InvoiceNo").toString(), preInvoiceAuditDto.getInvoiceList());
			}
			if(obj.get("ClientId") != null) {
				map.put(obj.get("ClientId").toString(), preInvoiceAuditDto.getClientId());
			}
			if(obj.get("ProjectName") != null) {
				map.put(obj.get("ProjectName").toString(), preInvoiceAuditDto.getProjectName());
			}
			if(obj.get("ProjectId") != null) {
				map.put(obj.get("ProjectId").toString(), preInvoiceAuditDto.getProjectId());
			}
			if(obj.get("CategoryName") != null) {
				map.put(obj.get("CategoryName").toString(), ApplicationConstants.STUDIO_PLUS_CATEGORY);
				studioPlusMap.put("CategoryName", ApplicationConstants.STUDIO_PLUS_CATEGORY);
			}
			if(obj.get("InvoiceFileType")!=null) {
				map.put(obj.get("InvoiceFileType").toString(), 
						preInvoiceAuditDto.getType() == UploadTypeEnum.INVOICE ? ApplicationConstants.STUDIO_PLUS_INVOICE_TYPE_NORMAL : ApplicationConstants.STUDIO_PLUS_INVOICE_TYPE_AUDIT);
				studioPlusMap.put("InvoiceType", 
						preInvoiceAuditDto.getType() == UploadTypeEnum.INVOICE ? ApplicationConstants.STUDIO_PLUS_INVOICE_TYPE_NORMAL : ApplicationConstants.STUDIO_PLUS_INVOICE_TYPE_AUDIT);
			}
			if(obj.get("Weekending")!=null) {
				try {
					cal.setTime(ft.parse(preInvoiceAuditDto.getPayDate()));
				} catch (java.text.ParseException e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
				//Calculate weekending date, cal.add(current date, No of days till weekend)
				cal.add(Calendar.DATE, cal.get(Calendar.DAY_OF_WEEK) != Calendar.SATURDAY  ?  Calendar.FRIDAY - cal.get(Calendar.DAY_OF_WEEK) : 6 );
				//extracting day & Month of date, 
				day = cal.get(Calendar.DAY_OF_MONTH) < 10 ? "0"+cal.get(Calendar.DAY_OF_MONTH) : cal.get(Calendar.DAY_OF_MONTH)+"";
				month = (cal.get(Calendar.MONTH)+1 < 10 ? "0"+(cal.get(Calendar.MONTH)+1) : (cal.get(Calendar.MONTH)+1)+""); //Month starts from 0
				//building weekending date, in desired format mm-dd-yyyy
				weekEnding = month +"-"+ day +"-"+  cal.get(cal.YEAR);
				map.put(obj.get("Weekending").toString(), weekEnding);
				studioPlusMap.put("WeekEnding", month+day);
			}
		}
		fileDataVO.setInvoiceAuditMetadataMap(map);
		fileDataVO.setStudioPlusMetadataMap(studioPlusMap);
		commonDao.saveAPILog(methodName, "MetaData", "studioPlusMap"+studioPlusMap.toString()  ,CommonUtil.nullCheck(fileDataVO.getCreatedBy()+""));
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
			logger.error(errorMessage);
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

	
	private Map<String, String> prepareClientBatchEntryAuditRequest(PreInvoiceAuditDto preInvoiceAuditDto) {
		Integer reportID = reportGroupDetailDao.getReportIdByName("Client Batch Entry Audit");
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
		parameterMap.put("batchEntryFileName", preInvoiceAuditDto.getClientBatchEntryRpName());
		return parameterMap;
	}
	
	private String getGroupFilename(String fileName, long invoiceGroupId) {
		String grpFilename = FilenameUtils.getBaseName(fileName);
		grpFilename += "_" + ("edit_" + invoiceGroupId);
		return grpFilename;
	}

	private void generateClientBatchEntryAuditReportFromSubmitReport(PreInvoiceAuditDto preInvoiceAuditDto) throws Exception {
		Map<String, String> parameterMap = this.prepareClientBatchEntryAuditRequest(preInvoiceAuditDto);
		File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"),
				preInvoiceAuditDto.getClientBatchEntryRpName() + ".pdf");
		if(!resultFile.exists()) {
			submitReportService.buildReport(parameterMap);
			resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"),
					preInvoiceAuditDto.getClientBatchEntryRpName() + ".pdf");
			File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"),
					preInvoiceAuditDto.getClientBatchEntryRpName() + ".jprint");
			JasperExportManager.exportReportToPdfFile(jprintFile.getAbsolutePath(),
					resultFile.getAbsolutePath());
			try {
				if(resultFile.exists()) {
					jprintFile.delete();
				}
			} catch (Exception e) {
				logger.error("File delete failed");
			}
		}
	}
	
	public String getTcRptName(String clientName, String projName, String batch) {
		clientName = clientName.toString().replaceAll("[^a-zA-Z0-9 ]", "");
		projName = projName.toString().replaceAll("[^a-zA-Z0-9 ]", "");
		StringBuffer reportName = new StringBuffer();
		reportName.append(clientName).append("_").append(projName).append("_").append("TCR").append("_").append(batch);
		return reportName.toString();
	}
	
	public void generateTcReport(String fileName, Long invoiceGroupId, String batch, String reportName) throws Exception {
		Map<String, String> parameter = new HashMap<String, String>();
		Map<String, String> results;
		
		
		parameter.put("reportName", reportName);
		parameter.put("batch_key", batch);
		parameter.put("header_key", null);
		parameter.put("only_flagged", "0");
		parameter.put("only_having_notes", "0");
		
		try {
			results = timecardService.generateTcReport(parameter);
			File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"), results.get("reportName"));
			File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"),  fileName+".pdf");
			JasperExportManager.exportReportToPdfFile(jprintFile.getAbsolutePath(), resultFile.getAbsolutePath());
		
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		
		
	}

}
