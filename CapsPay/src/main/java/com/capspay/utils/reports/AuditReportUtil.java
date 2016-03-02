package com.capspay.utils.reports;

import java.util.Date;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;

import com.capspay.model.reports.ReportAudit;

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
	public static ReportAudit buildInitialAuditRow(Map<String,String> parameters) 
	{	
		ReportAudit auditRow = new ReportAudit();
		auditRow.setFileName(parameters.get("uniqFilename"));
		auditRow.setFileExt(parameters.get("fileExt"));
		auditRow.setReportId(parseInt(parameters.get("idReport")));
		auditRow.setReportNameId(parameters.get("reportName"));
		auditRow.setReportGroupId(parseInt(parameters.get("idReportGroup")));
		auditRow.setInvoiceGroupId(parseLong(parameters.get("idInvoiceGroup")));
		auditRow.setProjectId(parseInt(parameters.get("idProject")));
		auditRow.setSecurityUserId(parseInt(parameters.get("pUserId")));
		auditRow.setEorId(parseInt(parameters.get("peor")));
		auditRow.setReportSubmitType(parameters.get("reportSubmitType"));
		auditRow.setCrystal(parameters.get("isCrystal").equals("1"));
		auditRow.setPdfOnly(parameters.get("pdfOnly").equals("1"));
		auditRow.setUserViewable(parameters.get("userViewable").equals("1"));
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
	public static ReportAudit buildParametersArryToAuditRow(Map<String,String[]> parameters) 
	{	
		Map<String,String> normalizedParameters = new HashMap<String,String>();
		for(String key : parameters.keySet()){
			normalizedParameters.put(key,parameters.get(key)[0]);
		}
		return buildParametersToAuditRow(normalizedParameters);
	}
	public static ReportAudit buildParametersToAuditRow(Map<String,String> parameters) 
	{	
		//parameters to be removed from the 'params' pipe separated field.
		Set<String> keys = new HashSet<String>();
		keys.addAll(parameters.keySet());

		ReportAudit auditRow = new ReportAudit();
		auditRow.setReportAuditId(parseInt(parameters.get("idReportAudit")));
		keys.remove("idReportAudit");
		auditRow.setFileName(parameters.get("uniqFilename"));
		keys.remove("uniqFilename");
		auditRow.setFileExt(parameters.get("fileExt"));
		keys.remove("fileExt");
		auditRow.setReportId(parseInt(parameters.get("idReport")));
		keys.remove("idReport");
		auditRow.setReportNameId(parameters.get("reportName"));
		keys.remove("reportName");
		auditRow.setReportGroupId(parseInt(parameters.get("idReportGroup")));
		keys.remove("idReportGroup");
		auditRow.setInvoiceGroupId(parseLong(parameters.get("idInvoiceGroup")));
		keys.remove("idInvoiceGroup");
		auditRow.setBatchId(parseLong(parameters.get("idBatch")));
		keys.remove("idBatch");
		auditRow.setProjectId(parseInt(parameters.get("idProject")));
		keys.remove("idProject");
		auditRow.setSecurityUserId(parseInt(parameters.get("pUserId")));
		keys.remove("pUserId");
		auditRow.setEorId(parseInt(parameters.get("peor")));
		keys.remove("peor");
		auditRow.setReportSubmitType(parameters.get("reportSubmitType"));
		keys.remove("reportSubmitType");
		auditRow.setCrystal(parameters.get("isCrystal").equals("1"));
		keys.remove("isCrystal");
		auditRow.setPdfOnly(parameters.get("pdfOnly").equals("1"));
		keys.remove("pdfOnly");
		auditRow.setUserViewable(parameters.get("userViewable").equals("1"));
		keys.remove("userViewable");
		
		keys.remove("idBatch");
		
		//All non-report params have been removed from keys
		auditRow.setReportParams(buildParametersToSV(parameters,keys));
		auditRow.setCreatedOn(new Date());
		auditRow.setViewedCount(0);
		
		return auditRow;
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
