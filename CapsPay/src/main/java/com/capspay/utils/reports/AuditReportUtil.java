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
	 * @param params
	 */
	public static ReportAudit buildInitialAuditRow(Map<String,String> params) 
	{	
		ReportAudit auditRow = new ReportAudit();
		auditRow.setFileName(params.get("uniqFilename"));
		auditRow.setFileExt(params.get("fileExt"));
		auditRow.setReportId(parseInt(params.get("idReport")));
		auditRow.setReportNameId(params.get("reportName"));
		auditRow.setReportGroupId(parseInt(params.get("idReportGroup")));
		auditRow.setInvoiceGroupId(parseLong(params.get("idInvoiceGroup")));
		auditRow.setProjectId(parseInt(params.get("idProject")));
		auditRow.setSecurityUserId(parseInt(params.get("pUserId")));
		auditRow.setEorId(parseInt(params.get("peor")));
		auditRow.setReportSubmitType(params.get("reportSubmitType"));
		auditRow.setCrystal(params.get("isCrystal").equals("1"));
		auditRow.setPdfOnly(params.get("pdfOnly").equals("1"));
		auditRow.setUserViewable(params.get("userViewable").equals("1"));
		auditRow.setCreatedOn(new Date());
		auditRow.setViewedCount(0);

		return auditRow;
	}

	/***
	 * NOTE: These params must coincide with those referenced in RpReportSub1Page requestReport()
	 * As well as any set in JasperReport and Crystal buildReport().
	 * Any changes must be correctly made in all references
	 * @param params
	 */
	public static ReportAudit buildParamsArryToAuditRow(Map<String,String[]> params) 
	{	
		Map<String,String> normalizedParams = new HashMap<String,String>();
		for(String key : params.keySet()){
			normalizedParams.put(key,params.get(key)[0]);
		}
		return buildParamsToAuditRow(normalizedParams);
	}
	public static ReportAudit buildParamsToAuditRow(Map<String,String> params) 
	{	
		//parameters to be removed from the 'params' pipe separated field.
		Set<String> keys = new HashSet<String>();
		keys.addAll(params.keySet());

		ReportAudit auditRow = new ReportAudit();
		auditRow.setReportAuditId(parseInt(params.get("idReportAudit")));
		keys.remove("idReportAudit");
		auditRow.setFileName(params.get("uniqFilename"));
		keys.remove("uniqFilename");
		auditRow.setFileExt(params.get("fileExt"));
		keys.remove("fileExt");
		auditRow.setReportId(parseInt(params.get("idReport")));
		keys.remove("idReport");
		auditRow.setReportNameId(params.get("reportName"));
		keys.remove("reportName");
		auditRow.setReportGroupId(parseInt(params.get("idReportGroup")));
		keys.remove("idReportGroup");
		auditRow.setInvoiceGroupId(parseLong(params.get("idInvoiceGroup")));
		keys.remove("idInvoiceGroup");
		auditRow.setBatchId(parseLong(params.get("idBatch")));
		keys.remove("idBatch");
		auditRow.setProjectId(parseInt(params.get("idProject")));
		keys.remove("idProject");
		auditRow.setSecurityUserId(parseInt(params.get("pUserId")));
		keys.remove("pUserId");
		auditRow.setEorId(parseInt(params.get("peor")));
		keys.remove("peor");
		auditRow.setReportSubmitType(params.get("reportSubmitType"));
		keys.remove("reportSubmitType");
		auditRow.setCrystal(params.get("isCrystal").equals("1"));
		keys.remove("isCrystal");
		auditRow.setPdfOnly(params.get("pdfOnly").equals("1"));
		keys.remove("pdfOnly");
		auditRow.setUserViewable(params.get("userViewable").equals("1"));
		keys.remove("userViewable");
		
		keys.remove("idBatch");
		
		//All non-report params have been removed from keys
		auditRow.setReportParams(buildParamsToSV(params,keys));
		auditRow.setCreatedOn(new Date());
		auditRow.setViewedCount(0);
		
		return auditRow;
	}


	static String buildParamsToSV(Map<String,String> params, Set<String> keys){
		StringBuilder sb = new StringBuilder();
		for(String key : keys){
			sb.append("|").append(key).append("=").append(params.get(key));
		}
		return sb.toString().substring(1);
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
