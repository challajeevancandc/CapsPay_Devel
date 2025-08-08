package com.capspay.utils.reports;

import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;

import com.capspay.dto.reports.ReportAuditDto;
import com.capspay.utils.CommonUtil;

public class AuditReportUtil {
	/***
	 * This build is used to create an initial auditrow that can be used to create
	 * a database row with an initial createDate and parameters that are immutable
	 * from create to update.
	 * 
	 * The principal purpose is to indicate a moment when the report was begun as opposed
	 * to the other builds which are used to update information once the report is actually
	 * built.
	 * 
	 * NOTE: These params must coincide with those referenced in RpReportSub1Page requestReport()
	 * As well as any set in JasperReport and Crystal buildReport().
	 * Any changes must be correctly made in all references
	 * @param parameters
	 */
	public static ReportAuditDto buildInitialAuditRow(Map<String,String> parameters) 
	{
		ReportAuditDto auditRow = new ReportAuditDto();
		if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("uniqFilename")))) {
			auditRow.setFileName(parameters.get("uniqFilename"));
		}
		if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("fileExt")))){
			auditRow.setFileExt(parameters.get("fileExt"));
		}
		if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("reportId")))){
			auditRow.setReportId(parseInt(parameters.get("reportId")));
		}
		if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("reportName")))) {
			auditRow.setReportNameId(parameters.get("reportName"));
		}
		if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("reportGroupId")))){
			auditRow.setReportGroupId(parseInt(parameters.get("reportGroupId")));
		}
		if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("idInvoiceGroup")))) {
			auditRow.setInvoiceGroupId(parseLong(parameters.get("idInvoiceGroup")));
		}
		if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("idProject")))){
			auditRow.setProjectId(parseInt(parameters.get("idProject")));
		}
		if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("pUserId")))){
			auditRow.setSecurityUserId(parseInt(parameters.get("pUserId")));
		}
		if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("peor")))) {
			auditRow.setEorId(parseInt(parameters.get("peor")));
		}
		if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("reportSubmitType")))){
			auditRow.setReportSubmitType(parameters.get("reportSubmitType"));
		}
		if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("isCrystal")))){
			auditRow.setCrystal(parameters.get("isCrystal").equals("1"));
		}
		if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("pdfOnly")))){
			auditRow.setPdfOnly(parameters.get("pdfOnly").equals("1"));
		}
		if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("userViewable")))){
			auditRow.setUserViewable(parameters.get("userViewable").equals("1"));
		}
		auditRow.setError(false);
		auditRow.setReportParams(buildParametersToSV(parameters, parameters.keySet()));
		auditRow.setCreatedOn(new Date());
		auditRow.setViewedCount(0);

		return auditRow;
	}

	/***
	 * NOTE: These params must coincide with those referenced in RpReportSub1Page requestReport()
	 * As well as any set in JasperReport and Crystal buildReport().
	 * Any changes must be correctly made in all references
	 * @param parameters
	 */
	public static ReportAuditDto buildParametersArryToAuditRow(Map<String,String[]> parameters) 
	{	
		Map<String,String> normalizedParameters = new HashMap<String,String>();
		for(String key : parameters.keySet()){
			normalizedParameters.put(key,parameters.get(key)[0]);
		}
		return buildParametersToAuditRow(normalizedParameters);
	}
	public static ReportAuditDto buildParametersToAuditRow(Map<String,String> parameters)
	{
		//parameters to be removed from the 'params' pipe separated field.
		Set<String> keys = new HashSet<String>();
		keys.addAll(parameters.keySet());

			ReportAuditDto auditRowDto = new ReportAuditDto();
			if (!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("reportAuditId")))) {
				auditRowDto.setReportAuditId(parseInt(parameters.get("reportAuditId")));
			}
			keys.remove("reportAuditId");
			if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("uniqFilename")))){
				auditRowDto.setFileName(parameters.get("uniqFilename"));
			}
			keys.remove("uniqFilename");
			if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("fileExt")))){
				auditRowDto.setFileExt(parameters.get("fileExt"));
			}
			keys.remove("fileExt");
			if (!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("reportId")))) {
				auditRowDto.setReportId(parseInt(parameters.get("reportId")));
			}
			keys.remove("reportId");
			if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("reportName")))){
				auditRowDto.setReportNameId(parameters.get("reportName"));
			}
			keys.remove("reportName");
			if (!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("reportGroupId")))) {
				auditRowDto.setReportGroupId(parseInt(parameters.get("reportGroupId")));
			}
			keys.remove("reportGroupId");
			if (!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("idInvoiceGroup")))) {
				auditRowDto.setInvoiceGroupId(parseLong(parameters.get("idInvoiceGroup")));
			}
			keys.remove("idInvoiceGroup");
			if (!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("idBatch")))) {
				auditRowDto.setBatchId(parseLong(parameters.get("idBatch")));
			}
			keys.remove("idBatch");
			if (!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("idProject")))) {
				auditRowDto.setProjectId(parseInt(parameters.get("idProject")));
			}
			keys.remove("idProject");
			if (!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("pUserId")))) {
				auditRowDto.setSecurityUserId(parseInt(parameters.get("pUserId")));
			}
			keys.remove("pUserId");
			if (!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("peor")))) {
				auditRowDto.setEorId(parseInt(parameters.get("peor")));
			}
			keys.remove("peor");
			if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("reportSubmitType")))) {
				auditRowDto.setReportSubmitType(parameters.get("reportSubmitType"));
			}
			keys.remove("reportSubmitType");
			if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("isCrystal")))) {
				auditRowDto.setCrystal(parameters.get("isCrystal").equals("1"));
			}
			keys.remove("isCrystal");
			if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("pdfOnly")))) {
				auditRowDto.setPdfOnly(parameters.get("pdfOnly").equals("1"));
			}
			keys.remove("pdfOnly");
			if(!"".equalsIgnoreCase(CommonUtil.emptyIfNullOrLiteralNull(parameters.get("userViewable")))) {
				auditRowDto.setUserViewable(parameters.get("userViewable").equals("1"));
			}
			keys.remove("userViewable");
			keys.remove("idBatch");

			//All non-report params have been removed from keys
			auditRowDto.setReportParams(buildParametersToSV(parameters, keys));
			auditRowDto.setCreatedOn(new Date());
			auditRowDto.setViewedCount(0);

		return auditRowDto;
	}


	static String buildParametersToSV(Map<String,String> parameters, Set<String> keys){
		StringBuilder builder = new StringBuilder();
		for(String key : keys){
			builder.append("|").append(key).append("=").append(parameters.get(key));
		}
		return builder.toString().substring(1);
	}
	
	static Integer parseInt(String value){
		if(value == null){
			return null;
		}else{
			return Integer.parseInt(value);
		}
	}
	
	static Long parseLong(String value){
		if(value == null){
			return null;
		}else{
			return Long.parseLong(value);
		}
	}
}
