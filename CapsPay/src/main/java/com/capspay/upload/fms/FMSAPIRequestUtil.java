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

import com.capspay.quartz.schedule.vo.FMSUploadUtilVO;
import com.capspay.quartz.schedule.vo.FileDataVO;
import com.capspay.utils.URLConstants;

@Service
public class FMSAPIRequestUtil {

	@Autowired
	Environment environment;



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

		MultipartEntityBuilder builder = MultipartEntityBuilder.create();
		builder.setCharset(Consts.UTF_8);
		builder.addBinaryBody("file", file, contentType, file.getName());
		HttpEntity multipart = builder.build();
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String serverEnvironment = resource.getString("serverEnvironment");
		String appName = "";
		switch(serverEnvironment) {
		  case "DEV":
			  appName = "capspay-dev";
		    break;
		  case "TEST":
			  appName = "capspay-test";
		    break ;
		  case "UAT":
			  appName = "capspay-uat";
		    break;
		  case "STAGE":
			  appName = "capspay-stage";
		    break;
		  case "PROD":
			  appName = "capspay-prod";
		    break;
		  default:
			  appName = " ";
		}
		URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_FILE_URL);

		uriBuilder.setParameter("displayName", fileDataVO.getFileName())
		.setParameter("organizationId", fileDataVO.getDefaultOrganizationId())
		.setParameter("fileState",environment.getProperty("FILE_STATE") )
		.addParameter("templateId", fileDataVO.getTemplateId())
		.addParameter("filekey", fileDataVO.getFileRefId())
		.addParameter("fileMetadata", fileDataVO.getMetadata())
		.addParameter("destinationSourceId", fileDataVO.getDestinationSourceId() == null? null: String.valueOf(fileDataVO.getDestinationSourceId()));
		headers.put("Authorization", "Bearer " + fileDataVO.getToken());
		headers.put("appName", appName);
		headers.put("metadefender", "bypass");
		FMSUploadUtilVO fMSUploadUtilVO = new FMSUploadUtilVO();
		fMSUploadUtilVO.setBody(multipart);
		fMSUploadUtilVO.setHeaders(headers);
		fMSUploadUtilVO.setURL(uriBuilder.build());
		return fMSUploadUtilVO;
	}
	
	public FMSUploadUtilVO prepareReportUploadRequest(File file, FileDataVO fileDataVO) throws URISyntaxException {
		FMSUploadUtilVO fMSUploadUtilVO = new FMSUploadUtilVO();
		Map<String, String> headers = new HashMap<String,String>();
		ContentType contentType = ContentType.create("application/pdf");
		fileDataVO.setFileName(file.getName());
		
		MultipartEntityBuilder builder = MultipartEntityBuilder.create();
		builder.setCharset(Consts.UTF_8);
		builder.addBinaryBody("file", file, contentType, file.getName());
		HttpEntity multipart = builder.build();
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String serverEnvironment = resource.getString("serverEnvironment");
		String appName = "";
		switch(serverEnvironment) {
		  case "DEV":
			  appName = "capspay-dev";
		    break;
		  case "TEST":
			  appName = "capspay-test";
		    break ;
		  case "UAT":
			  appName = "capspay-uat";
		    break;
		  case "STAGE":
			  appName = "capspay-stage";
		    break;
		  case "PROD":
			  appName = "capspay-prod";
		    break;
		  default:
			  appName = " ";
		}
		URIBuilder uriBuilder = new URIBuilder(environment.getProperty("FMS_BASE_URL") + URLConstants.UPLOAD_FILE_URL);
		uriBuilder.setParameter("displayName", fileDataVO.getFileName())
			.setParameter("organizationId", fileDataVO.getProjectOrganizationId() != null ? String.valueOf(fileDataVO.getProjectOrganizationId()) : environment.getProperty("INVOICE_ORGANIZATION_ID"))
			.setParameter("fileState",environment.getProperty("FILE_STATE") )
			.addParameter("templateId", environment.getProperty("INVOICE_TEMPLATE_ID"))
			.addParameter("fileMetadata", fileDataVO.getMetadata())
			.addParameter("destinationSourceId", fileDataVO.getDestinationSourceId() == null ? null : String.valueOf(fileDataVO.getDestinationSourceId()))	
			.addParameter("filekey", fileDataVO.getFileRefId());
		
		headers.put("Authorization", "Bearer " + fileDataVO.getToken());
		headers.put("appName", appName);
		headers.put("metadefender", "bypass");
		
		fMSUploadUtilVO.setBody(multipart);
		fMSUploadUtilVO.setHeaders(headers);
		fMSUploadUtilVO.setURL(uriBuilder.build());
		return fMSUploadUtilVO;

	}

}
