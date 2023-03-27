package com.capspay.service.eor.impl;

import com.capspay.service.eor.InvoiceUploadReportService;
import static com.capspay.utils.ApplicationConstants.STR_PERIOD;

import java.io.File;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

import org.apache.commons.lang.StringUtils;
import org.json.simple.parser.JSONParser;
import org.json.simple.parser.ParseException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dao.reports.ReportGroupDetailDao;
import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dao.reports.UploadReportDao;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.reports.UploadReportDto;
import com.capspay.model.common.UploadReportsFileReference;
import com.capspay.quartz.schedule.CreateOrgService;
import com.capspay.quartz.schedule.CreateOrgServiceV2;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.ProjectInfoVO;
import com.capspay.quartz.schedule.vo.UploadReportsFileRefDto;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.service.reports.impl.SubmitReportServiceImpl;
import com.capspay.upload.studioplus.StudioPlusOrganizationService;
import com.capspay.upload.studioplus.vo.CreateOrgResponse;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.FileUploadDestinationEnum;

import net.sf.jasperreports.engine.JasperExportManager;

/**
 * 
 * @author Khusab, This service is used to process invoice packet & other data to FMS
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
	UploadReportDao uploadReportDao;

	@Override
	public Map<String, FMSDataVO> processInvoicePacket(PreInvoiceAuditDto preInvoiceAuditDto, AuthResponse authResponse,
			Map<String, FMSDataVO> responseMap) throws Exception {
		logger.info("Process invoice packet start - :" + preInvoiceAuditDto.getInvoiceGroupId());
		List<UploadReportDto> reportsToUpload = uploadReportDao.getUploadReportList().stream().filter(e -> e.getIsUploadToFMS() == 1)
									.collect(Collectors.toList());
		String fileName = "";
		String costCodeFileName = "";
		String errorMsg = "";
		try {
			for (UploadReportDto reports : reportsToUpload) {
				FileDataVO fileDetailsVo = new FileDataVO();
				if (reports.getReportName().equalsIgnoreCase("Invoice Packet")) {
					fileDetailsVo.setFileName(preInvoiceAuditDto.getInvoiceRpName());
				}
				if (reports.getReportName().contains("Batch Entry Audit")) {
					fileDetailsVo.setBatchEntryAuditFileName(preInvoiceAuditDto.getBatchEntryRpName());
					fileDetailsVo.setFileName(preInvoiceAuditDto.getBatchEntryRpName());
				}
				if (reports.getReportName().contains("Client Batch Entry Audit")) {
					fileDetailsVo.setClientBatchEntryAuditFileName(preInvoiceAuditDto.getClientBatchEntryRpName());
					fileDetailsVo.setFileName(preInvoiceAuditDto.getClientBatchEntryRpName());
				}
				if (reports.getReportName().contains("Cost Code Export")) {
					costCodeFileName = this.getReportName(reports.getReportName(), preInvoiceAuditDto);
					fileDetailsVo.setCostCodeAuditFileName(costCodeFileName);
					fileDetailsVo.setFileName(costCodeFileName);
					fileDetailsVo.setCostCodeUpload(true);
					String costCodeExportPath = eorDao.getExportDirectoryForEor(preInvoiceAuditDto.getEorId());
					fileDetailsVo.setCostCodeExportPath(costCodeExportPath);
				}
				if(!reports.getReportName().equalsIgnoreCase("Invoice Packet") && !reports.getReportName().contains("Batch Entry Audit")
						&& !reports.getReportName().contains("Client Batch Entry Audit") && !reports.getReportName().contains("Cost Code Export")){
					fileName = this.getReportName(reports.getReportName(), preInvoiceAuditDto);
				}
				preInvoiceAuditDto.setRpName(fileName);

				fileDetailsVo.setFileName(fileName);
				fileDetailsVo.setProjectId(preInvoiceAuditDto.getProjectId());

				ProjectInfoVO projectInfoVO = projectDao.getProjectNameByIdFromXml(preInvoiceAuditDto.getProjectId());

				fileDetailsVo.setProjectName(preInvoiceAuditDto.getProjectName());
				fileDetailsVo.setClientId(preInvoiceAuditDto.getClientId());
				fileDetailsVo.setClientName(projectInfoVO.getClientName());
				fileDetailsVo.setInvoiceGroupId(preInvoiceAuditDto.getInvoiceGroupId());
				fileDetailsVo.setProjectOrganizationId(projectInfoVO.getProjectOrgId());
				fileDetailsVo.setDestinationSourceId(null);
				fileDetailsVo.setStudioPlusRequest(true);
				fileDetailsVo.setToken(authResponse.getAccessToken());

				String FmsUrl = environment.getProperty("FMS_BASE_URL");
				String userName = environment.getProperty("FMS_USER_NAME");
				String pasword = environment.getProperty("FMS_USER_PWD");

				commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp",
						"Common property setup");
				// Create Org structure on Studio+
				if (environment.getProperty("STUDIO_CLIENT") != null
						&& !(environment.getProperty("STUDIO_CLIENT").isEmpty())) {
					if (projectInfoVO.getIsStudioPlusClientFolderCreated() != null && projectInfoVO.getIsStudioPlusClientFolderCreated() > 0) {
						commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp","Studio+ Org Started");
						CreateOrgResponse createOrgResponse = studioPlusOrganizationService.createOrgProcess(fileDetailsVo);
						commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp","Studio+ Org Completed");
						if (createOrgResponse.getErrors() == null) {
							projectDao.updateStudioPlusOrgStatus(fileDetailsVo.getProjectId(), 1);
							fileDetailsVo.setDestinationSourceId(FileUploadDestinationEnum.STUDIO_PLUS.ordinal());
						} else {
							commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp","Org Response Errored");
							errorMsg = errorMsg + "Error contacting Studio+";
							logger.error(errorMsg);
							for (int i = 0; i < createOrgResponse.getErrors().length; i++) {
								logger.error(createOrgResponse.getErrors()[i].getMessage());
							}
							throw new Exception(errorMsg);
						}
					} else {
						logger.error("Client not onboarded on studio Plus. Reports upload not initiated");
						errorMsg = errorMsg + "Client not onboarded on studio Plus. Reports upload not initiated";
					}
				} else {
					logger.debug("Studio Plus Properties are not configured");
				}

				if (StringUtils.isNotEmpty(FmsUrl) && StringUtils.isNotEmpty(userName)&& StringUtils.isNotEmpty(pasword)) {
					// Create Org structure on FMS
					if (fileDetailsVo.getProjectOrganizationId() == null) {
						commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp","FMS Org Started");
						fileDetailsVo = createOrgServiceV2.createOrg(fileDetailsVo, authResponse);
						commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp","FMS Org Completed");
					}
					if (projectInfoVO.getClientOrgId() != null) {
						commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp","Update Client Org in FMS");
						createOrgServiceV2.updateOrganization(fileDetailsVo.getClientName(), fileDetailsVo.getToken(),fileDetailsVo.getClientId(), projectInfoVO.getClientOrgId());
					}
					if (projectInfoVO.getProjectOrgId() != null && fileDetailsVo.getProjectOrganizationId() != null) {
						commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp","Update Project Org in FMS");
						createOrgServiceV2.updateOrganization(fileDetailsVo.getProjectName(), fileDetailsVo.getToken(),fileDetailsVo.getProjectId(), projectInfoVO.getProjectOrgId());
					}

					File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), fileName + ".pdf");

					// If report not found in directory generating again
					if (!resultFile.exists()) {
						if (fileName.equalsIgnoreCase("Invoice Packet")) {
							commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp","File not exist");
							PreInvoiceAuditDto preAuditDtoForReports = this.preparePreAuditDtoForReports(preInvoiceAuditDto);
							submitReportService.updateBatchInvoiceOffice(preAuditDtoForReports.getInvoiceGroupId());
							submitReportService.generateReports(preAuditDtoForReports, true);
							commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp","INVP generated");
						} else {
							commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp","File not exist");
							this.generateReportFromSubmitReport(preInvoiceAuditDto, reports);
							commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp","INVP generated");
						}

					} else {
						logger.debug("File exist in remote server - " + fileName);
					}

					fileDetailsVo.setIsInvoiceReport(true);
					fileDetailsVo = prepareUploadMetaData(preInvoiceAuditDto, fileDetailsVo);
					if (responseMap == null) {
						responseMap = new HashMap<String, FMSDataVO>();
					}
					// Token timeout last for 24 hrs, hence generating single token per scheduled call
					if (authResponse == null || authResponse.getAccessToken() == null) {
						commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp", "No Token");
						authResponse = uploadAPIService.authenticate();
					}

					logger.info("upload file start - " + preInvoiceAuditDto.getInvoiceGroupId());
					// Start file Upload to FMS
					commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp","Upload File Started");
					responseMap = uploadAPIService.uploadCall(fileDetailsVo, fileDetailsVo.getInvoiceAuditMetadataMap(),responseMap, authResponse);
					commonDao.uploadReportFileReference(fileDetailsVo.getInvoiceGroupId().longValue(),responseMap.get("FileRefId").getFileRefId(),reports.getReportId(),fileName,Integer.parseInt(environment.getProperty("CAPSPAY_SCHEDULER").trim()));
					commonDao.saveScheduleJobLog(preInvoiceAuditDto.getInvoiceGroupId() + "", "invp","Upload File Completed");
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

			}
		} catch (Exception e) {
			errorMsg = errorMsg + " | " + "Error while Processing " + preInvoiceAuditDto.getInvoiceGroupId()+ " Invoice group id";
			logger.error("Error while processing " + preInvoiceAuditDto.getInvoiceGroupId() + " Invoice group id");
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : "+ e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
		}
		return responseMap;
	}

	private String getReportName(String reportName, PreInvoiceAuditDto preInvoiceAuditDto) {
		String fileName = "";
		String fileExt = preInvoiceAuditDto.getCostCodeRpFormat();
		if (!reportName.contains("Cost Code Export")) {
			fileName = reportName + "_"+preInvoiceAuditDto.getInvoiceGroupId();
		} else {
			fileName = reportName + preInvoiceAuditDto.getInvoiceGroupId() + STR_PERIOD + (fileExt != null ? fileExt : "txt");
		}
		fileName = fileName.trim().replaceAll("\\s","_");
		return fileName;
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

	// TODO : add metadata
	private FileDataVO prepareUploadMetaData(PreInvoiceAuditDto preInvoiceAuditDto, FileDataVO fileDataVO)
			throws ParseException {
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
			try {
				if (resultFile.exists()) {
					jprintFile.delete();
				}
			} catch (Exception e) {
				logger.error("File delete failed");
			}
		}
	}

	private Map<String, String> prepareRequest(PreInvoiceAuditDto preInvoiceAuditDto, UploadReportDto uploadReportDto) {
		Integer reportID = uploadReportDto.getReportId();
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
		parameterMap.put("peor", String.valueOf(preInvoiceAuditDto.getEorId()));
		parameterMap.put("reportSubmitType", "0");
		parameterMap.put("exportDirectory", "UserSubmitted");
		parameterMap.put("userName", "/var/export_dir");
		parameterMap.put("isInvoicePushToFMS", "true");
		parameterMap.put("reportName", preInvoiceAuditDto.getRpName());
		return parameterMap;
	}

}
