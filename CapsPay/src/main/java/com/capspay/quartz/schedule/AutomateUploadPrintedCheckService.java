package com.capspay.quartz.schedule;

import java.io.File;
import java.io.FilenameFilter;
import java.net.URLEncoder;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.lang.StringEscapeUtils;
import org.apache.http.HttpResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;

import com.capspay.controller.common.CommonController;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dto.eor.OriginalCheckFMSDto;
import com.capspay.quartz.schedule.vo.AuthResponse;
import com.capspay.quartz.schedule.vo.FMSUploadUtilVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.quartz.schedule.vo.GeneratePreSignedURLResponseVO;
import com.capspay.quartz.schedule.vo.MetadataResponseVO;
import com.capspay.quartz.schedule.vo.ResponseVO;
import com.capspay.service.common.CommonService;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.HttpClientUtil;
import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;
import java.text.SimpleDateFormat;
import java.util.Calendar;
import java.util.Date;
import com.capspay.model.system.ScheduleErrorLog;
@Component("automateUploadPrintedCheckService")
public class AutomateUploadPrintedCheckService {

	private static final Logger logger = LoggerFactory.getLogger(AutomateUploadPrintedCheckService.class);
	@Autowired
	CommonService commonService;

	@Autowired
	CommonController commonController;

	@Autowired
	CommonDao commonDao;

	@Autowired
	Environment environment;

	@Autowired
	EorDao eorDao;

	@Autowired
	CreateOrgServiceV2 createOrgServiceV2;

	public void uploadOriginalChecksToFMS() {

		logger.info("AutomatePrintedCheckService -> uploadPrintedChecks");
		try {
			int isCheckIntervalEnabled = 0;
			String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
			String scheduleJob = ScheduleErrorLog.FMS_PRINTED_CHECKS_UPLOAD;

				AuthResponse ar=commonController.fmsAuthentication("PCHK");
			 isCheckIntervalEnabled = eorDao.fetchScheduleJobIntervalDetails(interval,scheduleJob);
			 				if (CommonUtil.nullCheck(isCheckIntervalEnabled) == 0) {
			 					commonDao.saveScheduleJobLog("", "PCHK", "Job not triggered for the interval- "+interval);	
			 					//logger.debug("Upload Printed Checks FMS Job Schedule is not enabled for the Interval : " + interval);
			 				}
			 			if(CommonUtil.nullCheck(isCheckIntervalEnabled) == 1){
			 				commonDao.saveScheduleJobLog("", "PCHK", "Job triggered for the interval- "+interval);
		 	List<OriginalCheckFMSDto> invoiceDetails = commonService.getInvoiceGroupList();
		 	//logger.info("invoice list size "+invoiceDetails.size());
		 	
			for(OriginalCheckFMSDto invcDtls :invoiceDetails) {
				String params=StringEscapeUtils.escapeHtml(invcDtls.getInvoiceGroupId()+"");
				commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId()+"", "PCHK", "Job triggered for - "+invcDtls.getInvoiceGroupId());			 	
		 	String orgnlPrntChkPath= environment.getProperty("FILESERVER_PRNTDCHK_OUTPATH");
		    String fileName = StringEscapeUtils.escapeHtml(invcDtls.getInvoiceGroupId()+"_Checks.pdf");
		 	File checkFile = new File(orgnlPrntChkPath, fileName);
			
			commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId()+"", "PCHK", "File - "+checkFile.getAbsolutePath()+" exists? : "+checkFile.exists());
			
			if(checkFile.exists()) {
			String token=URLEncoder.encode(ar.getAccessToken());
			FileDataVO fileDataVO = new FileDataVO();
			MetadataResponseVO getTenantMetadata=null;
				getTenantMetadata=commonController.getTenantMetadata(token,environment.getProperty("PCHK_TEMPLATE_ID"),"PCHK",params);
			Map<String,Object> md=new HashMap<String, Object>();
				md=commonController.prepareMetaDataForOriginalCheckUpload(invcDtls,"PCHK",params);
				String metadataStr = commonController.prepareMetadata(getTenantMetadata, md,"PCHK",params);
				fileDataVO.setMetadata(metadataStr);
			
			FMSUploadUtilVO fMSUploadUtilVO;
			ResponseVO responseVO = null;
			fileDataVO.setTemplateId(environment.getProperty("PCHK_TEMPLATE_ID"));
			fileDataVO.setFileName(fileName);
			fileDataVO.setInvoiceGroupId(invcDtls.getInvoiceGroupId());
			fileDataVO.setDestinationSourceId(0);
			fileDataVO.setProjectName(invcDtls.getProjectName());
			fileDataVO.setProjectId(invcDtls.getProjectId());
			fileDataVO.setProjectOrganizationId(invcDtls.getProjectOrgId());
			fileDataVO.setDefaultOrganizationId(String.valueOf(invcDtls.getProjectOrgId()));
			fileDataVO.setClientName(invcDtls.getClientName());
			fileDataVO.setClientId(invcDtls.getClientId());
			fileDataVO.setClientOrganizationId(invcDtls.getClientOrgId());
			fileDataVO.setClientParentId(invcDtls.getParentClientId());
			fileDataVO.setClientParentOrgId(invcDtls.getParentClientOrgId());
			fileDataVO.setClientParentName(invcDtls.getParentClientName());			

			fileDataVO.setToken(token);
			
			//Create Org structure on FMS for project
			//fileDataVO=createOrgServiceV2.createOrg(fileDataVO,ar);
			fileDataVO.setDefaultOrganizationId(fileDataVO.getProjectOrganizationId()+"");
			
			GeneratePreSignedURLResponseVO getPreSignedURLResponseVO = commonController.uploadStep1API(token, StringEscapeUtils.escapeHtml("printedCheckUpload"),StringEscapeUtils.escapeHtml("PCHK"),params);
			
			fileDataVO.setFileRefId(getPreSignedURLResponseVO.getFileKey());
			ObjectMapper objectMapper = new ObjectMapper(); 
			objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
			boolean status = commonController.uploadFileToS3(getPreSignedURLResponseVO, checkFile, fileDataVO,StringEscapeUtils.escapeHtml("PCHK"),params);
			if(!status) {
			commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId()+"", "PCHK", "Job running - "+"error in uploading "+invcDtls.getInvoiceGroupId()+" file to S3");

			}
			if (CommonUtil.nullCheck(isCheckIntervalEnabled) == 1) {
				commonDao.saveScheduleJobLog("", "PCHK", "Job triggered for the interval- " + interval);
				List<OriginalCheckFMSDto> invoiceDetails = commonService.getInvoiceGroupList();
				//logger.info("invoice list size "+invoiceDetails.size());

				for (OriginalCheckFMSDto invcDtls : invoiceDetails) {
					String params = StringEscapeUtils.escapeHtml(invcDtls.getInvoiceGroupId() + "");
					commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId() + "", "PCHK", "Job triggered for - " + invcDtls.getInvoiceGroupId());
					String orgnlPrntChkPath = environment.getProperty("FILESERVER_PRNTDCHK_OUTPATH");
					String fileName = StringEscapeUtils.escapeHtml(invcDtls.getInvoiceGroupId() + "_Checks.pdf");
					File checkFile = new File(orgnlPrntChkPath, fileName);

					commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId() + "", "PCHK", "File - " + checkFile.getAbsolutePath() + " exists? : " + checkFile.exists());

					if (checkFile.exists()) {
						String token = URLEncoder.encode(ar.getAccessToken());
						FileDataVO fileDataVO = new FileDataVO();
						MetadataResponseVO getTenantMetadata = null;
						getTenantMetadata = commonController.getTenantMetadata(token, environment.getProperty("PCHK_TEMPLATE_ID"), "PCHK", params);
						Map<String, Object> md = new HashMap<String, Object>();
						md = commonController.prepareMetaDataForOriginalCheckUpload(invcDtls, "PCHK", params);
						String metadataStr = commonController.prepareMetadata(getTenantMetadata, md, "PCHK", params);
						fileDataVO.setMetadata(metadataStr);

						FMSUploadUtilVO fMSUploadUtilVO;
						ResponseVO responseVO = null;
						fileDataVO.setTemplateId(environment.getProperty("PCHK_TEMPLATE_ID"));
						fileDataVO.setFileName(fileName);
						fileDataVO.setInvoiceGroupId(invcDtls.getInvoiceGroupId());
						fileDataVO.setDestinationSourceId(0);
						fileDataVO.setProjectName(invcDtls.getProjectName());
						fileDataVO.setProjectId(invcDtls.getProjectId());
						fileDataVO.setProjectOrganizationId(invcDtls.getProjectOrgId());
						fileDataVO.setDefaultOrganizationId(String.valueOf(invcDtls.getProjectOrgId()));
						fileDataVO.setClientName(invcDtls.getClientName());
						fileDataVO.setClientId(invcDtls.getClientId());
						fileDataVO.setClientOrganizationId(invcDtls.getClientOrgId());
						fileDataVO.setClientParentId(invcDtls.getParentClientId());
						fileDataVO.setClientParentOrgId(invcDtls.getParentClientOrgId());
						fileDataVO.setClientParentName(invcDtls.getParentClientName());

						fileDataVO.setToken(token);

						//Create Org structure on FMS for project
						//fileDataVO=createOrgServiceV2.createOrg(fileDataVO,ar);
						fileDataVO.setDefaultOrganizationId(fileDataVO.getProjectOrganizationId() + "");

						GeneratePreSignedURLResponseVO getPreSignedURLResponseVO = commonController.uploadStep1API(token, StringEscapeUtils.escapeHtml("printedCheckUpload"), StringEscapeUtils.escapeHtml("PCHK"), params);

						fileDataVO.setFileRefId(getPreSignedURLResponseVO.getFileKey());
						ObjectMapper objectMapper = new ObjectMapper();
						objectMapper.disable(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES);
						boolean status = commonController.uploadFileToS3(getPreSignedURLResponseVO, checkFile, fileDataVO, StringEscapeUtils.escapeHtml("PCHK"), params);
						if (!status) {
							commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId() + "", "PCHK", "Job running - " + "error in uploading " + invcDtls.getInvoiceGroupId() + " file to S3");
						} else if (status) {
							commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId() + "", "PCHK", "Job running - " + "file " + invcDtls.getInvoiceGroupId() + " uploaded to S3 ");
							fMSUploadUtilVO = commonController.saveFileDetailsToFMS(fileDataVO, "PCHK", params);
							HttpResponse httpResponse = HttpClientUtil.postAPI(fMSUploadUtilVO.getURL(), fMSUploadUtilVO.getBody(), fMSUploadUtilVO.getHeaders());
							if (httpResponse != null && httpResponse.getStatusLine().getStatusCode() == 200) {
								commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId() + "", "PCHK", "Job running - " + fileDataVO.getInvoiceGroupId() + "file updated to FMS");
								//	logger.info("Successfully file details updated to FMS - "+fileDataVO.getInvoiceGroupId());
								responseVO = objectMapper.readValue(httpResponse.getEntity().getContent(), ResponseVO.class);
								String refId = String.valueOf(responseVO.getResult());
								commonService.updateFileReference(invcDtls.getInvoiceGroupId(), refId);
								//	logger.info(invcDtls.getInvoiceGroupId()+" check uploaded to S3 and details updated to FMS successfully with the reference Id: " + refId);
								if (checkFile.delete()) {
									commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId() + "", "PCHK", invcDtls.getInvoiceGroupId() + " file has been deleted successfully-");
								}
								try {
									File fxsPrintedCheck = new File(environment.getProperty("MOUNT_PATH") + "printedChecks/", fileName);
									File tempChecks = new File(environment.getProperty("FILESERVER_CHK_OUTPATH"), fileName);
									File tempJPrints = new File(environment.getProperty("FILESERVER_TMPPATH"), invcDtls.getInvoiceGroupId() + "_Checks.jprint");
									if (fxsPrintedCheck.exists()) {
										fxsPrintedCheck.delete();
										commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId() + "", "PCHK", "Checks deleted from path : " + environment.getProperty("MOUNT_PATH") + "printedChecks/");
									}
									if (tempChecks.exists()) {
										tempChecks.delete();
										commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId() + "", "PCHK", "Checks deleted from path : " + environment.getProperty("FILESERVER_CHK_OUTPATH"));
									}
									if (tempJPrints.exists()) {
										tempJPrints.delete();
										commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId() + "", "PCHK", "Jprint flie deleted from path : " + environment.getProperty("FILESERVER_TMPPATH"));
									}
								} catch (Exception ex) {
									commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId() + "", "PCHK", "Error occured while deleting chekcs from paths : " + environment.getProperty("FILESERVER_CHK_OUTPATH") + " & " + environment.getProperty("MOUNT_PATH") + "printedChecks/" + " reason : " + ex.getMessage());
								}
							} else {
								commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId() + "", "PCHK", "Job running - " + fileDataVO.getInvoiceGroupId() + "file upload to FMS failed & status: " + httpResponse.getStatusLine().getStatusCode());
							}
						}
					} else {
						commonDao.saveScheduleJobLog(invcDtls.getInvoiceGroupId() + "", "PCHK", "Job running - " + "File " + invcDtls.getInvoiceGroupId() + " either already uploaded or not found");
						//logger.info("File either already uploaded or not found");
					}
				}
			}
		} catch (Exception e) {
			commonDao.saveScheduleJobLog("", "PCHK", "Exception occured-" + e.getMessage());
			// logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			//throw e;
		}
	}
}
