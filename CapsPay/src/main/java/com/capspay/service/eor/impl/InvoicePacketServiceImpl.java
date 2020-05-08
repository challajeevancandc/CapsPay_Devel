package com.capspay.service.eor.impl;

import java.io.File;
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
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.quartz.schedule.CreateOrgService;
import com.capspay.quartz.schedule.UploadAPIService;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSDataVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.service.eor.InvoicePacketService;
import com.capspay.service.reports.SubmitReportService;

/**
 * 
 * @author vyella
 * This service is used to process invoice packet data to FMS
 *
 */

@Service(value = "invoicePacketService")
public class InvoicePacketServiceImpl implements InvoicePacketService {

	private static final Logger logger = LoggerFactory.getLogger(InvoicePacketServiceImpl.class);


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


	@Override
	public Map<String, FMSDataVO> processInvoicePacket(PreInvoiceAuditDto preInvoiceAuditDto, AuthResponse authResponse) throws Exception{
		Map<String, FMSDataVO> responseMap = new HashMap<String, FMSDataVO>();
		try {
			
			String fileName = this.getCollatedNameNew(preInvoiceAuditDto.getClientName(), preInvoiceAuditDto.getProjectName(), preInvoiceAuditDto.getInvoiceList(),
					false,preInvoiceAuditDto.getBatchList(), preInvoiceAuditDto.getInvoiceGroupId());
			FileDataVO fileDetailsVo = new FileDataVO();
			fileDetailsVo.setFileName(fileName);
			
			fileDetailsVo.setProjectId(preInvoiceAuditDto.getProjectId());
			fileDetailsVo.setProjectName(preInvoiceAuditDto.getProjectName());
			fileDetailsVo.setClientId(preInvoiceAuditDto.getClientId());
			fileDetailsVo.setClientName(preInvoiceAuditDto.getClientName());
			fileDetailsVo.setInvoiceGroupId(preInvoiceAuditDto.getInvoiceGroupId());
			fileDetailsVo.setProjectOrganizationId(preInvoiceAuditDto.getProjectOrgId());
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
			
			fileDetailsVo.setIsInvoiceReport(true);
			Map<String, Object> map = prepareUploadMetaData(preInvoiceAuditDto, fileDetailsVo);
			if(fileDetailsVo.getProjectOrganizationId()  != null) {
				responseMap = UploadAPIService.uploadCall(fileDetailsVo, map, responseMap);
			}
			return responseMap;
		} catch (Exception e) {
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
	private Map<String, Object> prepareUploadMetaData(PreInvoiceAuditDto preInvoiceAuditDto, FileDataVO fileDataVO) throws ParseException {
		Map<String, Object> map = new HashMap<>();
		JSONParser parser = new JSONParser();
		if(fileDataVO.getClientParentName() == null && preInvoiceAuditDto.getClientParentId() != null) {
			List<ClientHeaderComboDto> clientDetails = clientDao.getCurrentClientDetailByClientId(preInvoiceAuditDto.getClientParentId());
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
				map.put(obj.get("INVOICE_DATE").toString(), preInvoiceAuditDto.getDate());
			}
			if(obj.get("CHECK_DATE") != null) {
				map.put(obj.get("CHECK_DATE").toString(), preInvoiceAuditDto.getPayDate());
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
		return map;
	}

	public  String getCollatedNameNew(String clNmae , String projectName,
			String invoiceNumber, boolean isConsolidate,
			String batchNumber, Long invoiceGroupId) {
		StringBuffer colName = new StringBuffer();
		projectName = projectName.toString().replaceAll("[^a-zA-Z0-9 ]", " ");
		String invoiceStatus  = "INVOICE";

		if(invoiceNumber.contains(",")) {
			invoiceNumber = invoiceNumber.split(",")[0];
		}
		clNmae = clNmae.toString().replaceAll("[^a-zA-Z0-9 ]", " ");
		if(batchNumber.contains(",")) {
			colName.append(clNmae).append("_").append(projectName).append("_").append(invoiceStatus).append("_").append(invoiceNumber).append("_").append(invoiceGroupId);
		} else {
			colName.append(clNmae).append("_").append(projectName).append("_").append(invoiceStatus).append("_").append(invoiceNumber).append("_").append(batchNumber);
		}

		String finalStr = colName.toString().replaceAll(" +", " ");
		return finalStr;
	}
}
