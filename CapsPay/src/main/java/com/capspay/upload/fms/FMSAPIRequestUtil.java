package com.capspay.upload.fms;

import java.io.File;
import java.net.URISyntaxException;
import java.util.HashMap;
import java.util.Map;
import java.util.ResourceBundle;

import org.apache.http.Consts;
import org.apache.http.HttpEntity;
import org.apache.http.client.utils.URIBuilder;
import org.apache.http.entity.ContentType;
import org.apache.http.entity.mime.MultipartEntityBuilder;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.capspay.dao.common.CommonDao;
import com.capspay.quartz.schedule.vo.FMSUploadUtilVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.URLConstants;

@Service
public class FMSAPIRequestUtil {

	@Autowired
	Environment environment;

	@Autowired
	CommonDao commonDao;

	/**
	 * Thie method is used to prepare checkstub file upload process
	 * @param file
	 * @param fileDataVO
	 * @return
	 * @throws URISyntaxException
	 */
	public  FMSUploadUtilVO prepareCheckUploadRequest(File file, FileDataVO fileDataVO) throws URISyntaxException {
		Map<String, String> headers = new HashMap<String,String>();
		ContentType contentType = ContentType.create("application/pdf");

	/*	MultipartEntityBuilder builder = MultipartEntityBuilder.create();
		builder.setCharset(Consts.UTF_8);
		builder.addBinaryBody("file", file, contentType, file.getName());
		HttpEntity multipart = builder.build();		
	*/
		URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_INVOICE_URL);
		if(file.getName().contains("batch_entry_audit") || file.getName().contains("BATCHAUDIT")) {
			uriBuilder.setParameter("displayName", fileDataVO.getFileName())
			.setParameter("organizationId", fileDataVO.getProjectOrganizationId()+"")
			.setParameter("fileState",environment.getProperty("FILE_STATE") )

			.addParameter("templateId", environment.getProperty("BEA_TEMPLATE_ID"))

			.addParameter("fileMetadata", fileDataVO.getBatchEntryAuditMetadata())
			.addParameter("destinationSourceId", fileDataVO.getDestinationSourceId() == null ? null : String.valueOf(fileDataVO.getDestinationSourceId()))	
			.addParameter("filekey", fileDataVO.getBatchEntryFileRefId());
		
		headers.put("Authorization", "Bearer " + fileDataVO.getToken());
		headers.put("metadefender", "bypass");
		}else {
		uriBuilder.setParameter("displayName", fileDataVO.getFileName())
		.setParameter("organizationId", fileDataVO.getDefaultOrganizationId())
		.setParameter("fileState",environment.getProperty("FILE_STATE") )
		.addParameter("templateId", fileDataVO.getTemplateId())
		.addParameter("filekey", fileDataVO.getFileRefId())
		.addParameter("fileMetadata", fileDataVO.getMetadata())
		.addParameter("destinationSourceId", fileDataVO.getDestinationSourceId() == null? null: String.valueOf(fileDataVO.getDestinationSourceId()));
		headers.put("Authorization", "Bearer " + fileDataVO.getToken());
		headers.put("metadefender", "bypass");
		}
		FMSUploadUtilVO fMSUploadUtilVO = new FMSUploadUtilVO();
		//fMSUploadUtilVO.setBody(multipart);
		fMSUploadUtilVO.setHeaders(headers);
		fMSUploadUtilVO.setURL(uriBuilder.build());
		return fMSUploadUtilVO;
	}
	
	public FMSUploadUtilVO prepareReportUploadRequest(File file, FileDataVO fileDataVO) throws URISyntaxException {
		FMSUploadUtilVO fMSUploadUtilVO = new FMSUploadUtilVO();
		Map<String, String> headers = new HashMap<String,String>();
		ContentType contentType = ContentType.create("application/pdf");
		fileDataVO.setFileName(file.getName());
		
		if("".equals(CommonUtil.nullCheck(fileDataVO.getProjectOrganizationId()))) {
			commonDao.saveScheduleJobLog(fileDataVO.getInvoiceGroupId()+"", "invp", ApplicationConstants.ProjectORGID_Null);
			return fMSUploadUtilVO;
		}
		
		//MultipartEntityBuilder builder = MultipartEntityBuilder.create();
		//builder.setCharset(Consts.UTF_8);
		//builder.addBinaryBody("file", file, contentType, file.getName());
		//HttpEntity multipart = builder.build();
		URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_INVOICE_URL);
		if(file.getName().contains("batch_entry_audit") || file.getName().contains("BATCHAUDIT")) {
			uriBuilder.setParameter("displayName", fileDataVO.getFileName())
			.setParameter("organizationId", fileDataVO.getProjectOrganizationId()+"")
			.setParameter("fileState",environment.getProperty("FILE_STATE") )

			.addParameter("templateId", environment.getProperty("BEA_TEMPLATE_ID"))

			.addParameter("fileMetadata", fileDataVO.getBatchEntryAuditMetadata())
			.addParameter("destinationSourceId", fileDataVO.getDestinationSourceId() == null ? null : String.valueOf(fileDataVO.getDestinationSourceId()))	
			.addParameter("filekey", fileDataVO.getBatchEntryFileRefId());
		
		headers.put("Authorization", "Bearer " + fileDataVO.getToken());
		headers.put("metadefender", "bypass");
		}else {
			uriBuilder.setParameter("displayName", fileDataVO.getFileName())
			.setParameter("organizationId", fileDataVO.getProjectOrganizationId()+"")
			.setParameter("fileState",environment.getProperty("FILE_STATE") )
			.addParameter("templateId", environment.getProperty("INVOICE_TEMPLATE_ID"))
			.addParameter("fileMetadata", fileDataVO.getMetadata())
			.addParameter("destinationSourceId", fileDataVO.getDestinationSourceId() == null ? null : String.valueOf(fileDataVO.getDestinationSourceId()))	
			.addParameter("filekey", fileDataVO.getFileRefId());
		
		headers.put("Authorization", "Bearer " + fileDataVO.getToken());
		headers.put("metadefender", "bypass");
		}
		//fMSUploadUtilVO.setBody(multipart);
		fMSUploadUtilVO.setHeaders(headers);
		fMSUploadUtilVO.setURL(uriBuilder.build());
		return fMSUploadUtilVO;

	}

}
