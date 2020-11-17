package com.capspay.service.eor.impl;

import java.io.File;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.json.simple.parser.JSONParser;
import org.json.simple.parser.ParseException;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientDao;
import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.gtn.GtnCalculationDao;
import com.capspay.dao.reports.ReportGroupDetailDao;
import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.quartz.schedule.CreateOrgService;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.service.eor.PreInvoicePacketService;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.reports.ReportUtil;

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
	CreateOrgService createOrgService;
	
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


	@Override
	public Map<String, FMSDataVO> processPreInvoicePacket(PreInvoiceAuditDto preInvoiceAuditDto,
			AuthResponse authResponse, Map<String, FMSDataVO> responseMap) throws Exception{
		try {
			String reportNameFromDB = null;
			String fileName = null;
			if(preInvoiceAuditDto.getType().equalsIgnoreCase("PreInvoice") || preInvoiceAuditDto.getType().equalsIgnoreCase("Invoice")) {
				reportNameFromDB = invoiceDao.getReportNameByInvoiceGrpId(preInvoiceAuditDto.getInvoiceGroupId(), ApplicationConstants.INVOICE);
			}else {
				reportNameFromDB = invoiceDao.getReportNameByInvoiceGrpId(preInvoiceAuditDto.getInvoiceGroupId(), ApplicationConstants.CLIENT_BATCH_ENTRY);
			}
			if(reportNameFromDB == null || reportNameFromDB.trim().isEmpty()) {
				fileName = getReportName(preInvoiceAuditDto.getProjectId(), preInvoiceAuditDto.getReportGroupId(), preInvoiceAuditDto.getInvoiceGroupId(), preInvoiceAuditDto.getClientName(), preInvoiceAuditDto.getProjectName());
			} else {
				fileName = reportNameFromDB;
			}
			FileDataVO fileDetailsVo = new FileDataVO();
			fileDetailsVo.setFileName(fileName);
			fileDetailsVo.setProjectId(preInvoiceAuditDto.getProjectId());
			String projectName = projectDao.getProjectNameByIdFromXml(preInvoiceAuditDto.getProjectId());
			fileDetailsVo.setProjectName(projectName);
			fileDetailsVo.setClientId(preInvoiceAuditDto.getClientId());
			fileDetailsVo.setClientName(preInvoiceAuditDto.getClientName());
			fileDetailsVo.setInvoiceGroupId(preInvoiceAuditDto.getInvoiceGroupId());
			fileDetailsVo.setProjectOrganizationId(preInvoiceAuditDto.getProjectOrgId());
			fileDetailsVo.setType(preInvoiceAuditDto.getType());
			if(fileDetailsVo.getProjectOrganizationId() == null) {
				fileDetailsVo = createOrgService.createOrg(fileDetailsVo,authResponse);
			}
			if(fileDetailsVo.getProjectOrganizationId() == null) {
				logger.info("Invalid Project org id");
			}
			File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"),
					fileName + ".pdf");
			// If report not found in directory generating again
			if (!resultFile.exists()) {
				PreInvoiceAuditDto preAuditDtoForReports = this.preparePreAuditDtoForReports(preInvoiceAuditDto);
				submitReportService.updateBatchInvoiceOffice(preAuditDtoForReports.getInvoiceGroupId());
				submitReportService.generateReports(preAuditDtoForReports, false);
			}
			fileDetailsVo = prepareUploadMetaData(preInvoiceAuditDto, fileDetailsVo);
			if(responseMap == null) {
				responseMap = new HashMap<String, FMSDataVO>();
			}
			responseMap = UploadAPIService.uploadPreInvoiceCall(fileDetailsVo, fileDetailsVo.getInvoiceAuditMetadataMap(), responseMap);
			return responseMap;
		} catch (Exception e) {
			e.printStackTrace();
			// TODO Need to handle failure reports
			throw new Exception("Error while PROCESS " + preInvoiceAuditDto.getInvoiceGroupId() + " Invoice group id");
		}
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
	private FileDataVO prepareUploadMetaData(PreInvoiceAuditDto preInvoiceAuditDto, FileDataVO fileDataVO) throws ParseException {
		Map<String, Object> map = new HashMap<>();
		JSONParser parser = new JSONParser();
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
				map.put(obj.get("JOB_ID").toString(), preInvoiceAuditDto.getJobId()); // job id
			}
			if(obj.get("INVOICE_DATE") != null) {
				map.put(obj.get("INVOICE_DATE").toString(), preInvoiceAuditDto.getPayDate());
			}
			if(obj.get("CHECK_DATE") != null) {
				map.put(obj.get("CHECK_DATE").toString(), preInvoiceAuditDto.getCheckDate());
			}
			if(obj.get("BATCH_ID") != null) {
				map.put(obj.get("BATCH_ID").toString(), preInvoiceAuditDto.getBatchList());
			}
			
			if(obj.get("OFC_ID") != null) {
				map.put(obj.get("OFC_ID").toString(), preInvoiceAuditDto.getOfficeId());
			}
			if(obj.get("OFC_NAME") != null) {
				map.put(obj.get("OFC_NAME").toString(), preInvoiceAuditDto.getOfficeName());
			}
			if(obj.get("INV_NUM") != null) {
				map.put(obj.get("INV_NUM").toString(), preInvoiceAuditDto.getInvoiceList());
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
		}
		fileDataVO.setInvoiceAuditMetadataMap(map);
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
	
}
