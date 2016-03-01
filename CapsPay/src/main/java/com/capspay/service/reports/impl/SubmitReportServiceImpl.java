package com.capspay.service.reports.impl;

import java.io.BufferedInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Time;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Date;
import java.util.Deque;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.servlet.http.HttpServletResponse;
import javax.sql.DataSource;

import net.sf.jasperreports.engine.JRException;
import net.sf.jasperreports.engine.JRExporterParameter;
import net.sf.jasperreports.engine.JRParameter;
import net.sf.jasperreports.engine.JasperExportManager;
import net.sf.jasperreports.engine.JasperFillManager;
import net.sf.jasperreports.engine.JasperPrint;
import net.sf.jasperreports.engine.JasperReport;
import net.sf.jasperreports.engine.export.JRCsvExporter;
import net.sf.jasperreports.engine.export.JRCsvExporterParameter;
import net.sf.jasperreports.engine.export.JRXlsExporter;
import net.sf.jasperreports.engine.export.JRXlsExporterParameter;
import net.sf.jasperreports.engine.fill.JRFileVirtualizer;
import net.sf.jasperreports.engine.util.JRLoader;

import org.apache.commons.io.IOUtils;
import org.apache.commons.lang.exception.ExceptionUtils;
import org.joda.time.DateTime;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.reports.ParamsComboDto;
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.model.reports.ReportAudit;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.reports.AuditReportUtil;
import com.capspay.utils.reports.ExcelColumnWidthMeasures;
import com.capspay.utils.reports.ExcelHdrFtrOptionsEnum;
import com.capspay.utils.reports.ReportEvent;
import com.capspay.utils.reports.ReportUtil;
import com.crystaldecisions.sdk.occa.report.application.DatabaseController;
import com.crystaldecisions.sdk.occa.report.application.ISubreportClientDocument;
import com.crystaldecisions.sdk.occa.report.application.OpenReportOptions;
import com.crystaldecisions.sdk.occa.report.application.ParameterFieldController;
import com.crystaldecisions.sdk.occa.report.application.ReportClientDocument;
import com.crystaldecisions.sdk.occa.report.application.SubreportController;
import com.crystaldecisions.sdk.occa.report.data.ConnectionInfoKind;
import com.crystaldecisions.sdk.occa.report.data.IConnectionInfo;
import com.crystaldecisions.sdk.occa.report.data.IParameterField;
import com.crystaldecisions.sdk.occa.report.data.IProcedure;
import com.crystaldecisions.sdk.occa.report.data.ITable;
import com.crystaldecisions.sdk.occa.report.data.Tables;
import com.crystaldecisions.sdk.occa.report.definition.AreaSectionKind;
import com.crystaldecisions.sdk.occa.report.exportoptions.CharacterSeparatedValuesExportFormatOptions;
import com.crystaldecisions.sdk.occa.report.exportoptions.ExcelExportFormatOptions;
import com.crystaldecisions.sdk.occa.report.exportoptions.ExportOptions;
import com.crystaldecisions.sdk.occa.report.exportoptions.ExportPageAreaPairKind;
import com.crystaldecisions.sdk.occa.report.exportoptions.ICharacterSeparatedValuesExportFormatOptions.ExportSectionsOption;
import com.crystaldecisions.sdk.occa.report.exportoptions.ReportExportFormat;
import com.crystaldecisions.sdk.occa.report.lib.IStrings;
import com.crystaldecisions.sdk.occa.report.lib.PropertyBag;

@Service(value = "submitReportService")
@PropertySource("file:///var/capspay/login.properties")
@Transactional
public class SubmitReportServiceImpl extends ConcurrencyControllServiceUtility implements SubmitReportService {

	public static final Logger logger = LoggerFactory.getLogger(SubmitReportServiceImpl.class);
	
	@Autowired
	SubmitReportDao submitReportDao;
	
	@Autowired
	Environment environment;

	private static String schema;
	
	@Override
	public List<ReportComboDto> getSubmitReportComboList() throws Exception {
		logger.info("SubmitReportServiceImpl -> getSubmitReportComboList");
		try {
			List<ReportComboDto> reportComboList = new ArrayList<ReportComboDto>();
			reportComboList = this.submitReportDao.getSubmitReportComboList();
			return reportComboList;
		} catch (BeansException e) {
			e.printStackTrace();
			throw e;
		}
	}

	
	@Override
	public List<ReportParamsDto> getSubmitReportParams(String reportCode) {
		logger.info("SubmitReportServiceImpl -> getSubmitReportParams");
		List<ReportParamsDto> reportParamDtoList = new ArrayList<ReportParamsDto>();
		try {
			reportParamDtoList = this.submitReportDao.getSubmitReportParams(reportCode);
		} catch (BeansException e) {
			e.printStackTrace();
			throw e;
		}
		return reportParamDtoList;
	}
	
	@Override
	public List<ParamsComboDto> populateReportParamCombo(String sourceTable, String sourceDisplayValue, String sourceReportValue, String sourceSql, String filter, String searchValue) throws Exception {
		logger.info("SubmitReportServiceImpl -> populateReportParamCombo");
		List<ParamsComboDto> paramsComboDtoList = new ArrayList<ParamsComboDto>();
		try {
			paramsComboDtoList = this.submitReportDao.populateReportParamCombo( sourceTable,  sourceDisplayValue,  sourceReportValue,  sourceSql,  filter,  searchValue);
		} catch (BeansException e) {
			e.printStackTrace();
			throw e;
		}
		return paramsComboDtoList;
	}

	
	public ReportComboDto getReportById(int reportId) {
		logger.info("SubmitReportServiceImpl -> getReportById");
		try {
			ReportComboDto reportDto = this.submitReportDao.getReportById(reportId);
			
			return reportDto;
		} catch (BeansException e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public Collection<ReportComboDto> getChildReportsRecursively(int reportId, LinkedHashMap<String, String> defaultParams) {
		Deque<ReportComboDto> reports = new ArrayDeque<ReportComboDto>();
		try {
			while(true){
				ReportComboDto rowE = null;
				ReportComboDto row = (ReportComboDto) this.submitReportDao.getChildReportById(reportId);
				if(row!=null){
					if (row.getIsGenericDiskExport() == 1) {
						String invoiceNum = defaultParams.get("pInvoice_from");
						String eorId = defaultParams.get("peor");
						if(invoiceNum != null){
							rowE = this.submitReportDao.getClientDiskReport(reportId, invoiceNum, eorId);
						}
					}
					if (rowE != null) {
						rowE.setChild(true);
						rowE.setDiskExport(true);
						rowE.setIsGenericDiskExport(0);
						reports.add(rowE);
						reportId = rowE.getReportId();
					} else {
						row.setChild(true);
						reports.add(row);
						reportId = row.getReportId();
					}
				}
				else{
					break;
				}
			}
		}
		catch (Exception ex) {
			logger.info(ex.getLocalizedMessage());
			ex.printStackTrace();
		}

		return reports;
	}
	
	public Map<String,String> buildReport(LinkedHashMap<String, String> params) {
		if( logger.isDebugEnabled() ){
			logger.debug("*********\n\t Received request for report '"+params.get("reportName")+"'");
		}
		
		Map<String,String> rslts = new HashMap<String,String>();
		
		ReportComboDto mainReport = getReportById(Integer.parseInt(params.get("idReport")));
		if(mainReport == null){
			rslts.put("ERROR", "Report not found."); 
			return rslts;
		}
		
		//EorExport directory - 
		String exportDir = params.get("eorExportDir");
		if ((exportDir == null) || (exportDir.isEmpty())) {
			exportDir = environment.getProperty("FILESERVER_OUTPATH"); //"/var/tmp";
		}
		File eorExportDir = new File(exportDir);
		params.remove("eorExportDir");

		//Default fileExt is PDF
		if(params.get("pRptFmt") == null){
			params.put("pRptFmt","PDF");
		}
		
		//Create a list of reports to run
		Deque<ReportComboDto> reports = new ArrayDeque<ReportComboDto>();
		reports.add(mainReport);
		//Add to this any child reports
		reports.addAll(getChildReportsRecursively(mainReport.getReportId(), params));

		
		
		for(ReportComboDto report : reports){
			
			//Make a copy of the params so they can be reused.
			Map<String,String> paramsCopy = copyMap(params);
			
			//Determine report format
			if(report.getReportFormats().indexOf(paramsCopy.get("pRptFmt")) == -1){
				String[] formats = report.getReportFormats().split(",");
				paramsCopy.put("pRptFmt",formats[0]);
			}
			
			/***
			 * | DIRECTORIES
			 * The default is to stream the report to the user so the report is stored in the
			 * OUTPATH directory.
			 * If the report is not to be streamed to the user or the file is
			 * a child report it will be saved to an EOR base directory and then either to
			 * the userid directory (e.g. .../selliott) or in the case rp_report.export_dir is not null/empty
			 * to the indicated export_dir.
			 */
			File baseDir;
			boolean using_outpath = false;
			if(report.isChild()){
				if(report.getExportDirectory()!=null && !report.getExportDirectory().isEmpty())
					baseDir = new File(eorExportDir,report.getExportDirectory());
				else
					baseDir = new File(eorExportDir,paramsCopy.get("userName"));
			}
			else if(report.getExportDirectory()!=null && !report.getExportDirectory().isEmpty()){
				baseDir = new File(eorExportDir,report.getExportDirectory());
			}
			else{
				baseDir = new File(environment.getProperty("FILESERVER_OUTPATH"));
				using_outpath = true;
			}
			
			//Run makeDir to be sure it is there
			try{
				if( !baseDir.exists() && ! baseDir.mkdirs()){
					rslts.put("ERROR","The directory '"+baseDir.getPath()+"' could not be created!");
					return rslts;
				}
			}
			catch(Exception e){
				logger.error(e.getLocalizedMessage(),e);
				e.printStackTrace();
				rslts.put("ERROR","An Error occurred while creating the directory '"+baseDir.getPath()+"' could not be created!"+
							"<br/><br/>"+e.toString());
				return rslts;
			}
			
			Map<String,String> rptResults;
			if(report.getIsCrystal()==1){
				rptResults = buildCrystalReport(paramsCopy, report, baseDir, using_outpath);
			}
			else if(report.getStoreProcedureName()!=null && !report.getStoreProcedureName().isEmpty()){
				rptResults = buildStoredProcedureReport(paramsCopy, report, baseDir, eorExportDir, using_outpath);
			}
			else{
				rptResults = buildJasperReport(paramsCopy, report, baseDir, using_outpath);
			}
			
			//Only the main results are returned except if there has been an error
			if(!report.isChild() && using_outpath){
				rslts.putAll(rptResults);
			}
			else if(rptResults.containsKey("ERROR")){
				if(rslts.containsKey("CHILD_REPORT_ERROR")){
					rslts.put("CHILD_REPORT_ERROR",rslts.get("ERROR")+"<br/><br/>"+rptResults.get("ERROR"));
				}
				else{
					rslts.put("CHILD_REPORT_ERROR",rptResults.get("ERROR"));
				}
			}
			
			if (!report.isChild() && !using_outpath) {  //export the primary file again, to OUTPATH

				baseDir = new File(environment.getProperty("FILESERVER_OUTPATH"));
				//Make a copy of the params so they can be reused.
				paramsCopy = copyMap(params);
				using_outpath = true;
				
				//Run makeDir to be sure it is there
				try{
					if( !baseDir.exists() && ! baseDir.mkdirs()){
						rslts.put("ERROR","The directory '"+baseDir.getPath()+"' could not be created!");
						return rslts;
					}
				}
				catch(Exception e){
					logger.error(e.getLocalizedMessage(), e);
					e.printStackTrace();
					rslts.put("ERROR","An Error occurred while creating the directory '"+baseDir.getPath()+"' could not be created!"+
								"<br/><br/>"+e.toString());
					return rslts;
				}
				
				Map<String,String> rptResults2;
				if(report.getIsCrystal()==1){
					rptResults2 = buildCrystalReport(paramsCopy, report, baseDir, using_outpath);
				}
				else if(report.getStoreProcedureName()!=null && !report.getStoreProcedureName().isEmpty()){
					rptResults2 = buildStoredProcedureReport(paramsCopy, report, baseDir, eorExportDir, using_outpath);
				}
				else{
					rptResults2 = buildJasperReport(paramsCopy, report, baseDir, using_outpath);
				}
				rslts.putAll(rptResults2);
			}
			
		}
		rslts.put("reportSubmitType",params.get("reportSubmitType"));
		return rslts;
	}
	
	private Map<String, String> buildJasperReport(
			Map<String, String> params, ReportComboDto report,
			File baseDir, boolean using_outpath) {

		Map<String,String> results = new HashMap<String,String>();

		String fileName = report.getFileName(); //file system name xxxx.yyy
		String rptName = report.getReportName().replaceAll("[^\\d|^\\w]","_"); 

		String uniqFilename = ReportUtil.getUniqFilename(rptName);
		params.put("uniqFilename",uniqFilename);
		params.put("fileExt","jprint");

		//Default fileExt is PDF
		String pRptFmt = params.remove("pRptFmt");
		if(pRptFmt == null){
			pRptFmt = "PDF";
		}
		
		params.put("reportName",rptName);//name of the report "Invoice / Tax Wage Statement"

		//Insert initial row in the database
		ReportAudit auditRow = AuditReportUtil.buildInitialAuditRow(params);
		if (using_outpath && auditRow != null) {
			auditRow = this.submitReportDao.insertReportAuditRow(auditRow);
		}
		//Update params with the newly created id
		params.put("idReportAudit",auditRow.getReportAuditId()+"");
		
		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		ReportEvent buildStart = new ReportEvent("'"+rptName+"' Build Start");
		reportEvents.add(buildStart);
		
		File sourceFile = new File(environment.getProperty("FILESERVER_RPTPATH"),fileName);
		if(!sourceFile.exists()){
			String msg = "Report "+rptName+" cannot be found on the server in '"+environment.getProperty("FILESERVER_RPTPATH")+"' "+
				"Please be sure it has been compiled and placed on the server.";
			results.put("ERROR",msg);
			return results;
		}
		
		Connection con = null;
		InputStream is = null;
		try{
			ReportEvent fileRead = new ReportEvent("'"+rptName+"' file load and build to JasperReport - JRLoader.loadObject("+fileName+")");
			reportEvents.add(fileRead);
			is = new FileInputStream(environment.getProperty("FILESERVER_RPTPATH")+fileName);
			JasperReport jasperReport = (JasperReport)JRLoader.loadObject(is);
			fileRead.setEnd();

			ReportEvent paramFill = new ReportEvent("'"+rptName+"' read and build params");
			reportEvents.add(paramFill);
			JRParameter[] inputParams = jasperReport.getParameters();
			Map<String,Object> fillParams = new HashMap<String,Object>();
			logger.debug("Jasper report: '"+rptName+"'");
			for(JRParameter param : inputParams){
				if(param.isSystemDefined()){
					continue;
				}
				String value = params.get(param.getName());
				if(value==null){
					//fillParams.put(param.getName(),null);
					logger.debug("null, -- "+param.getName());
					continue;
				}
				else if(param.getValueClass().equals(String.class)){
					fillParams.put(param.getName(),value);
					logger.debug(value+", -- "+param.getName());
				}
				else{
					fillParams.put(param.getName(),
							ReportUtil.typeParameter(param.getValueClass(),param.getName(),value));
				}
			}
			fillParams.put("SUBREPORT_DIR",environment.getProperty("FILESERVER_RPTPATH"));
			fillParams.put(JRParameter.REPORT_VIRTUALIZER, new JRFileVirtualizer(100,environment.getProperty("FILESERVER_TMPPATH")));
			
			if(pRptFmt.equalsIgnoreCase("CSV")){
				fillParams.put(JRParameter.IS_IGNORE_PAGINATION, Boolean.TRUE);
			}
			
			paramFill.setEnd();

			auditRow = AuditReportUtil.buildParamsToAuditRow(params);
			
			ReportEvent fillReport = new ReportEvent("'"+rptName+"' run SQL query and fill report to file.");
			reportEvents.add(fillReport);
			
			Context context = new InitialContext();
			
			int dbConnectorNum = report.getIsDatabaseConnection();
			Object contextConn = null;
			if (dbConnectorNum > 0) {
				try {
					contextConn = context.lookup("java:comp/env/jdbc/capspayReport"+dbConnectorNum);
				} catch(Exception e) {
					dbConnectorNum = 0;
				}
			}
			if ((dbConnectorNum == 0) || (contextConn == null)) {
				contextConn = context.lookup("java:comp/env/jdbc/capspayReport");
			}
			
			DataSource dataSource = (DataSource) contextConn; 
			con = dataSource.getConnection();
			con.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
			con.setReadOnly(true);

			String printFile = uniqFilename+".jprint";
			JasperFillManager.fillReportToFile(sourceFile.getAbsolutePath(), environment.getProperty("FILESERVER_TMPPATH")+printFile, fillParams,con);
			fillReport.setEnd();
			
			//Export to XLS
			if(pRptFmt.equalsIgnoreCase("XLS")){
				JasperPrint jPrintFile = (JasperPrint)JRLoader.loadObjectFromFile(environment.getProperty("FILESERVER_TMPPATH")+printFile);
				JRXlsExporter exporter = new JRXlsExporter();
				exporter.setParameter(JRXlsExporterParameter.IS_REMOVE_EMPTY_SPACE_BETWEEN_ROWS, Boolean.TRUE);
				exporter.setParameter(JRExporterParameter.JASPER_PRINT, jPrintFile);
				exporter.setParameter(JRExporterParameter.OUTPUT_FILE_NAME,environment.getProperty("FILESERVER_OUTPATH")+uniqFilename+".xls");
				exporter.setParameter(JRXlsExporterParameter.SHEET_NAMES, new String[]{rptName});
				exporter.setParameter(JRXlsExporterParameter.IGNORE_PAGE_MARGINS,Boolean.TRUE);
				exporter.setParameter(JRXlsExporterParameter.OFFSET_X, 0);
				exporter.setParameter(JRXlsExporterParameter.IS_IGNORE_CELL_BORDER, Boolean.FALSE);
				exporter.setParameter(JRXlsExporterParameter.IS_DETECT_CELL_TYPE, true);
				exporter.setParameter(JRXlsExporterParameter.IS_WHITE_PAGE_BACKGROUND, false);
				exporter.setParameter(JRXlsExporterParameter.IS_COLLAPSE_ROW_SPAN, true);
				exporter.setParameter(JRXlsExporterParameter.IS_REMOVE_EMPTY_SPACE_BETWEEN_COLUMNS, true);
				exporter.setParameter(JRXlsExporterParameter.IS_REMOVE_EMPTY_SPACE_BETWEEN_ROWS, true);
				 
				//new params
				exporter.setParameter(JRXlsExporterParameter.IS_ONE_PAGE_PER_SHEET,	Boolean.FALSE);
				
				//Debug				
//				Map<String,String> props = exporter.getJasperReportsContext().getProperties();
//				for(String propName : props.keySet()){
//					System.out.println(propName.toString()+" - "+props.get(propName).toString());
//				}				
				
				exporter.exportReport();

				params.put("fileExt","xls");
				if(auditRow != null){
					auditRow.setUserViewable(true);
					auditRow.setFileExt(params.get("fileExt"));
				}
			} else if(pRptFmt.equalsIgnoreCase("CSV")){
				JasperPrint jPrintFile = (JasperPrint)JRLoader.loadObjectFromFile(environment.getProperty("FILESERVER_TMPPATH")+printFile);
				JRCsvExporter exporter = new JRCsvExporter();
				exporter.setParameter(JRExporterParameter.JASPER_PRINT, jPrintFile);
				exporter.setParameter(JRExporterParameter.OUTPUT_FILE_NAME,environment.getProperty("FILESERVER_OUTPATH")+uniqFilename+".csv");
				
				exporter.setParameter(JRCsvExporterParameter.IGNORE_PAGE_MARGINS, Boolean.TRUE);
				
				
				//Debug				
//				Map<String,String> props = exporter.getJasperReportsContext().getProperties();
//				for(String propName : props.keySet()){
//					System.out.println(propName.toString()+" - "+props.get(propName).toString());
//				}				
				
				exporter.exportReport();

				params.put("fileExt","csv");
				if(auditRow != null){
					auditRow.setUserViewable(true);
					auditRow.setFileExt(params.get("fileExt"));
				}
			} else{
				//This is an intermediate file not visible to the user so override the default setting
				if(auditRow != null){
					auditRow.setUserViewable(false);
				}
			}

			buildStart.setEnd();
			if(auditRow != null){
				auditRow.setReportCompleteDatetime(reportEvents.peekFirst().getEnd().toDate());
				auditRow.setBuildElapTime(new Time(reportEvents.peekFirst().elapsedMilliSeconds()));
			
				if (using_outpath && auditRow.getReportAuditId() != null) {
					this.submitReportDao.updateReportAuditRow(auditRow);
				}
			
				//TODO: will need to handle user viewerable options.
				results.put("idReportAudit",auditRow.getReportAuditId()+"");
			}
			results.put("rptFmt",params.get("fileExt"));
		}
		catch(JRException e){
			logger.error(e.getMessage());
			logger.error(ExceptionUtils.getStackTrace(e));
			buildStart.setEnd();
			ReportEvent reportError = new ReportEvent("'"+rptName+"' BUILD ERROR",new DateTime(),new DateTime());
			reportEvents.add(reportError);
			if(auditRow != null && auditRow.getReportAuditId() != null){
//				BWAuditReport.persistAuditRowError(e.getMessage(), auditRow);
			}
			logger.error(e.toString(),e);
			results.put("ERROR",e.getMessage());
		}
		catch(Exception e){
			logger.error(e.getMessage());
			logger.error(ExceptionUtils.getStackTrace(e));
			buildStart.setEnd();
			ReportEvent reportError = new ReportEvent("'"+rptName+"' BUILD ERROR",new DateTime(),new DateTime());
			reportEvents.add(reportError);
			if(auditRow != null && auditRow.getReportAuditId() != null){
//				BWAuditReport.persistAuditRowError(e.getMessage(), auditRow);
			}
			logger.error(e.getLocalizedMessage());
			results.put("ERROR",e.getMessage());
		}
		finally{
			try{
				if(con != null && !con.isClosed() ){ con.close(); }
			}catch(Exception e){
				logger.error(e.getMessage());
				logger.error(ExceptionUtils.getStackTrace(e));
				e.printStackTrace();
			}
			IOUtils.closeQuietly(is);
			if(logger.isDebugEnabled()){
				logger.debug("******************* BWJasperReport.buildReport EVENTS");
				for(ReportEvent event : reportEvents){
					logger.debug(event.getEventDesc()+" elapsed time = "+event.elapsed());
				}
				logger.debug("******************* END BWJasperReport.buildReport EVENTS");
			}
		}
		
		return results;
	
	}

	private Map<String, String> buildStoredProcedureReport(
			Map<String, String> paramsCopy, ReportComboDto report,
			File baseDir, File eorExportDir, boolean using_outpath) {
		// TODO Auto-generated method stub
		return null;
	}

	private Map<String, String> buildCrystalReport(
			Map<String, String> params, ReportComboDto report,
			File baseDir, boolean using_outpath) {
		Map<String,String> results = new HashMap<String,String>();
		
		String fileName = report.getFileName(); //file system name xxxx.yyy
		String rptName = report.getReportName().replaceAll("[^\\d|^\\w]","_"); 
		String uniqFilename = ReportUtil.getUniqFilename(rptName);
		params.put("uniqFilename",uniqFilename);
		params.put("reportName",rptName);//name of the report "Invoice / Tax Wage Statement"
		
		String rptFmt = params.remove("pRptFmt");
		results.put("fileExt",rptFmt.toLowerCase());
		params.put("fileExt",rptFmt.toLowerCase());

		
		//Insert initial row in the database
		ReportAudit auditRow = AuditReportUtil.buildInitialAuditRow(params);
		if (using_outpath && auditRow != null) {
			this.submitReportDao.insertReportAuditRow(auditRow);
		}
		//Update params with the newly created id
		params.put("idReportAudit",auditRow.getReportAuditId()+"");


		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		ReportEvent buildStart = new ReportEvent("'"+rptName+"' Build Start");
		reportEvents.add(buildStart);

		File sourceFile = new File(environment.getProperty("FILESERVER_RPTPATH"),fileName);
		if(!sourceFile.exists()){
			String msg = "Report "+rptName+" cannot be found on the server. "+
					"Please be sure it has been compiled and placed on the server.";
			results.put("ERROR",msg);
			return results;
		}

		Connection con = null;
		ResultSet rs = null;
		ReportClientDocument reportClientDocument = null;
		BufferedInputStream bufIS = null;
		FileOutputStream fos = null;
		try{
			//Should only be called once for each application start
			if(schema==null){
				Context context = new InitialContext();
				
				int dbConnectorNum = report.getIsDatabaseConnection();
				Object contextConn = null;
				if (dbConnectorNum > 0) {
					try {
						contextConn = context.lookup("java:comp/env/jdbc/capspayReport"+dbConnectorNum);
					} catch(Exception e) {
						dbConnectorNum = 0;
					}
				}
				if ((dbConnectorNum == 0) || (contextConn == null)) {
					contextConn = context.lookup("java:comp/env/jdbc/capspayReport");
				}
				
				DataSource dataSource = (DataSource) contextConn;
				con = dataSource.getConnection();
				con.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
				con.setReadOnly(true);
				schema =  con.getMetaData().getURL();
				//This is a bit hacky using the connection url but unless a query is returned database metadata
				//can't be used.
				// schema = schema.substring(schema.lastIndexOf("/")+1,schema.indexOf("?"));
			}

			ReportEvent fileRead = new ReportEvent("'"+rptName+"' file load");
			reportEvents.add(fileRead);
			reportClientDocument = new ReportClientDocument();
			reportClientDocument.setReportAppServer(ReportClientDocument.inprocConnectionString);
			reportClientDocument.open(sourceFile.getAbsolutePath(), OpenReportOptions._openAsReadOnly);
//			reportClientDocument.getDatabaseController().logon(BWReports.CRYSTAL_DB_USERNAME, BWReports.CRYSTAL_DB_PASSWORD);
			fileRead.setEnd();

			DatabaseController databaseController = reportClientDocument.getDatabaseController();
			
			Tables tables = databaseController.getDatabase().getTables();
			/**
			 * For debugging
			 */
//				        tables = reportClientDocument.getDatabaseController().getDatabase().getTables();
//				        System.out.println("\n\n************************** CRYSTAL DATASOURCE INFO");
//				        for (int i=0; i < tables.size(); i++) {
//				        	ITable originalTable = tables.getTable(i);
//				            IConnectionInfo tInfo = originalTable.getConnectionInfo();
//				            PropertyBag pBag = tInfo.getAttributes();
//				            IStrings iStrings = pBag.getPropertyIDs();
//				            System.out.println("//// TABLE "+i);
//				            for(int j=0; j<iStrings.size(); j++){
//				            	String key = iStrings.get(j);
//				            	System.out.println("\t"+key+" = "+pBag.getStringValue(key));
//				            }
//				        }
//				        System.out.println("EOF ******************* CRYSTAL DATASOURCE INFO\n\n");
//			System.out.println("\n\n************************** CRYSTAL DATADEFINITION INFO");
//			IDataDefinition dataDefinition =
//					reportClientDocument.getDataDefController().getDataDefinition();
//			for(IField field : dataDefinition.getFormulaFields()){
//				if(field instanceof FormulaField)
//					System.out.println(((FormulaField)field).getText());
//			}
//			System.out.println("EOF ******************* CRYSTAL DATADEFINITION INFO\n\n");
//			System.out.println("\n\n************************** CRYSTAL CUSTOMFUNCTIONS INFO");
//			//				IDataDefinition dataDefinition =
//			//						reportClientDocument.getDataDefController().getDataDefinition();
//			for(ICustomFunction field : dataDefinition.getCustomFunctions()){
//				System.out.println(field.getText());
//			}
//			System.out.println("EOF ******************* CRYSTAL CUSTOMFUNCTIONS INFO\n\n");

			for (int i=0; i < tables.size(); i++) {
				ITable originalTable = tables.getTable(i);
				IConnectionInfo tInfo = originalTable.getConnectionInfo();

				PropertyBag nuBag = new PropertyBag();
				nuBag.put("JNDI Datasource Name", "capspayReport");
				nuBag.put("JNDI Initial Context", "java:/comp/env/jdbc");
				//nuBag.put("Connection String", schema);
				nuBag.put("Trusted_Connection", "b(true)");
				nuBag.put("Integrated Security", false);
				nuBag.put("URI", "net.sourceforge.jtds.jdbc.Driver");
				
				//nuBag.put("Connection URL", schema);
				nuBag.put("Database Class Name", "net.sourceforge.jtds.jdbc.Driver");
				nuBag.put("Use JDBC", "false");
				nuBag.put("Server Type", "JDBC (JNDI)");
				nuBag.put("Database DLL","crdb_jdbc.dll");				

				tInfo.setKind(ConnectionInfoKind.SQL);				 
				tInfo.setAttributes(nuBag);
				
				originalTable.setConnectionInfo(tInfo);
				
				// System.out.println(tInfo.getUserName() + "-- " + tInfo.getPassword());
								
				String qName = originalTable.getQualifiedName();
				qName = schema.substring(schema.lastIndexOf("=") + 1, schema.length()) + qName.substring(qName.indexOf("."), qName.length());
				
				System.out.println(schema);		
				originalTable.setQualifiedName(qName);
				
				System.out.println("starting setTableLocation "+(new Date()).toString());
				databaseController.setTableLocation(originalTable, tables.getTable(i));
				System.out.println("finished setTableLocation "+(new Date()).toString());

			}
			//Do the subreports
			SubreportController subReportController = reportClientDocument.getSubreportController();
			IStrings subreportNames = subReportController.getSubreportNames();
			for(int j=0; j<subreportNames.size(); j++){
				String subreportName = subreportNames.get(j);
				ISubreportClientDocument subreport = subReportController.getSubreport(subreportName);
				
				DatabaseController subdatabaseController = subreport.getDatabaseController();
				Tables subtables = subdatabaseController.getDatabase().getTables();
				for (int i=0; i < subtables.size(); i++) {
					ITable originalTable = subtables.getTable(i);
					IConnectionInfo tInfo = originalTable.getConnectionInfo();

					PropertyBag nuBag = new PropertyBag();
					nuBag.put("JNDI Datasource Name", "report-submit");
					nuBag.put("JNDI Initial Context", "java:/comp/env/jdbc");
					nuBag.put("Database Name",schema);
					nuBag.put("Database",schema);
					nuBag.put("Trusted_Connection", "b(true)");
					nuBag.put("Database Class Name", "net.sourceforge.jtds.jdbc.Driver");
					nuBag.put("Server Type", "JDBC (JNDI)");
					nuBag.put("Database DLL","crdb_jdbc.dll");

					tInfo.setAttributes(nuBag);
					originalTable.setConnectionInfo(tInfo);
									
					String qName = originalTable.getQualifiedName();
					qName = schema.substring(schema.lastIndexOf("=") + 1, schema.length()) + qName.substring(qName.indexOf("."), qName.length());
					originalTable.setQualifiedName(qName);
					
					subdatabaseController.setTableLocation(subtables.getTable(i),originalTable);
				}
			}

//			System.out.println("starting verifyDatabase "+(new Date()).toString());
//			reportClientDocument.verifyDatabase();
//			System.out.println("finished verifyDatabase "+(new Date()).toString());




			ReportEvent paramFill = new ReportEvent("'"+rptName+"' read and build params");
			reportEvents.add(paramFill);
			ITable table = reportClientDocument.getDatabase().getTables().get(0);
			ParameterFieldController parameterFieldController =
					reportClientDocument.getDataDefController().getParameterFieldController();
			for(IParameterField param : ((IProcedure)table).getParameters()){
				String pName = param.getName();
				//All params are String at the moment... no need to coerce.			log.debug("Crystal report: '"+rptName+"'");

				String val = "";
				if (pName.startsWith("@")) {
					val = params.get(pName.substring(1));
				} else {
					val = params.get(pName);
				}
				
				if(val != null ) {
					val = val.equalsIgnoreCase("true")?"1":val.equalsIgnoreCase("false")?"0":val;
					logger.debug(val+", -- "+pName);
				} else {
					logger.debug("null, -- "+pName);
				}
				/**
				 * NOTE:
				 * see xi4_rasjava_apiRef_en/index.html. If setting the value for a subreport
				 * then the first parameter is the name of the subreport.
				 */
				try {
					System.out.println(pName+" --- " + val);
					parameterFieldController.setCurrentValue("",pName,val);
				}
				catch(Exception e){
					logger.error("CRYSTAL REPORT PARAMETER ERROR:");
					logger.error("\t Report: \t"+reportClientDocument.displayName());
					logger.error("\t Param Name: \t"+pName);
					logger.error("\t Param Value: \t"+val);
					logger.error("\t Param Type: \t"+param.getType());
					throw new Exception(e);
				}
			}
			paramFill.setEnd();


			ReportEvent buildPdf = new ReportEvent("'"+rptName+"' build image to memory");
			reportEvents.add(buildPdf);
			ReportExportFormat reportExportFormat = ReportExportFormat.PDF;//Default
			
			/***
			 * | Excel Format - XLS
			 */
			ExcelExportFormatOptions excelOptions = null;
			if(rptFmt.equalsIgnoreCase("XLS")){
				reportExportFormat = ReportExportFormat.MSExcel;
				
				//Get Excel pagination options
				excelOptions = new ExcelExportFormatOptions();
				if(params.containsKey("ExportPageBreaks")){
					excelOptions.setExportPageBreaks(Boolean.valueOf(params.get("ExportPageBreaks")));
					params.remove("ExportPageBreaks");
				}
				if(params.containsKey("ConvertDatesToStrings")){
					excelOptions.setConvertDatesToStrings(Boolean.valueOf(params.get("ConvertDatesToStrings")));
					params.remove("ConvertDatesToStrings");
				}
				if(params.containsKey("ShowGridlines")){
					excelOptions.setShowGridlines(Boolean.valueOf(params.get("ShowGridlines")));
					params.remove("ShowGridlines");
				}
				
				//Sets up the column width based on the indicated object
				if(params.containsKey("BaseAreaType")){
					if(ExcelColumnWidthMeasures.WHOLE_REPORT.name().equals(params.get("BaseAreaType")))
						excelOptions.setBaseAreaType(AreaSectionKind.wholeReport);
					else if(ExcelColumnWidthMeasures.PAGE_HEADER.name().equals(params.get("BaseAreaType")))
						excelOptions.setBaseAreaType(AreaSectionKind.pageHeader);
					else if(ExcelColumnWidthMeasures.DETAILS.name().equals(params.get("BaseAreaType")))
						excelOptions.setBaseAreaType(AreaSectionKind.detail);
					else if(ExcelColumnWidthMeasures.GROUP_FOOTER.name().equals(params.get("BaseAreaType")))
						excelOptions.setBaseAreaType(AreaSectionKind.groupFooter);
					else if(ExcelColumnWidthMeasures.REPORT_FOOTER.name().equals(params.get("BaseAreaType")))
						excelOptions.setBaseAreaType(AreaSectionKind.reportFooter);
					params.remove("BaseAreaType");
				}
				else if(params.containsKey("ConstantColWidth")){
					try{
						//Set up the column width based on an points measure
						Double val = Double.valueOf(params.get("ConstantColWidth"));
						excelOptions.setConstantColWidth((int)(val*96/72)); //1 Inch = 72 Points and 1 Inch = 96 Pixels. Pixels? or x = y * (96/72)
						excelOptions.setUseConstantColWidth(true);
					}
					catch(Exception e){
						e.printStackTrace();
					}
					params.remove("ConstantColWidth");
				}
				
				//Export page header and footers
				if(params.containsKey("ExportPageAreaPairType")){
					if(ExcelHdrFtrOptionsEnum.ONCE_PER_REPORT.name().equals(params.get("ExportPageAreaPairType")))
						excelOptions.setExportPageAreaPairType(ExportPageAreaPairKind.oncePerReport);
					else if(ExcelHdrFtrOptionsEnum.NONE.name().equals(params.get("ExportPageAreaPairType")))
						excelOptions.setExportPageAreaPairType(ExportPageAreaPairKind.noPageAreaPair);
					else if(ExcelHdrFtrOptionsEnum.ON_EACH_PAGE.name().equals(params.get("ExportPageAreaPairType")))
						excelOptions.setExportPageAreaPairType(ExportPageAreaPairKind.forEachPage);
					params.remove("ExportPageAreaPairType");
				}
			}
			
			/***
			 * | CSV Format
			 */
			CharacterSeparatedValuesExportFormatOptions csvOptions = null;
			if(rptFmt.equalsIgnoreCase("CSV")){
				reportExportFormat = ReportExportFormat.characterSeparatedValues;
				csvOptions = new CharacterSeparatedValuesExportFormatOptions();
				csvOptions.setSeparator(",");
				csvOptions.setDelimiter("\"");
				//csvOptions.setExportMode(ICharacterSeparatedValuesExportFormatOptions.ExportMode.legacyMode);
				csvOptions.setReportSectionsOption(ExportSectionsOption.exportIsolated);
				csvOptions.setGroupSectionsOption(ExportSectionsOption.exportIsolated);
			}


			ExportOptions options = new ExportOptions();
			options.setExportFormatType(reportExportFormat);
			
			if(excelOptions != null)
				options.setFormatOptions(excelOptions);
			else if(csvOptions != null )
				options.setFormatOptions(csvOptions);
			
			bufIS = new BufferedInputStream(reportClientDocument.getPrintOutputController().export(options),2048);
			reportClientDocument.close();
			buildPdf.setEnd();

			ReportEvent outputPdf = new ReportEvent("'"+rptName+"' output image to file");
			reportEvents.add(outputPdf);
			String printFile = uniqFilename+"."+rptFmt.toLowerCase();
			
			/**
			 * If we have an export dir create a base directory using the eorExport directory
			 */
			fos = new FileOutputStream(new File(baseDir,printFile));
			byte[] bytes = new byte[1024];
			int bytesRead;
			while((bytesRead = bufIS.read(bytes)) != -1) {
				fos.write(bytes, 0, bytesRead);	
			}
			fos.flush();
			outputPdf.setEnd();
			buildStart.setEnd();

			if(logger.isDebugEnabled()){
				logger.debug("Saved Crystal Reports file "+printFile);
			}

			if (using_outpath) {
				auditRow = AuditReportUtil.buildParamsToAuditRow(params);
				if(auditRow != null){
					auditRow.setReportCompleteDatetime(reportEvents.peekFirst().getEnd().toDate());
					auditRow.setBuildElapTime(new Time(Long.parseLong(reportEvents.peekFirst().elapsed())));
					if(auditRow.getReportAuditId() != null){
						this.submitReportDao.updateReportAuditRow(auditRow);
					}
				auditRow = AuditReportUtil.buildParamsToAuditRow(params);
				}
			}
			//TODO: will need to handle user viewerable options.
			results.put("idReportAudit",auditRow.getReportAuditId()+"");
			results.put("rptFmt",rptFmt);
		}
		catch(Exception e){
			buildStart.setEnd();
			ReportEvent reportError = new ReportEvent("'"+rptName+"' BUILD ERROR",new DateTime(),new DateTime());
			reportEvents.add(reportError);
			String msg = e.getMessage()==null?"Error caused by "+e.toString():e.getMessage();
			if(auditRow != null && auditRow.getReportAuditId() != null){
//				BWAuditReport.persistAuditRowError(msg, auditRow);
			}
			logger.error(msg, e);
			results.put("ERROR",msg);
		}
		finally{
			if (rs != null) {
				try {
					rs.close();
				} catch (Exception e) {
					logger.error(e.getMessage());
					logger.error(ExceptionUtils.getStackTrace(e));
					//e.printStackTrace();
				}
			}
			if (con != null) {
				try {
					con.close();
				} catch (Exception e) {
					logger.error(e.getMessage());
					logger.error(ExceptionUtils.getStackTrace(e));
					e.printStackTrace();
				}
			}
			if (reportClientDocument != null) {
				try {
					reportClientDocument.close();
				} catch (Exception e) {
					logger.error(e.getMessage());
					logger.error(ExceptionUtils.getStackTrace(e));
					e.printStackTrace();
				}
			}
			IOUtils.closeQuietly(fos);
			IOUtils.closeQuietly(bufIS);
			if(logger.isDebugEnabled()){
				logger.debug("******************* BWCrystalReport.buildReport EVENTS");
				for(ReportEvent event : reportEvents){
					logger.debug(event.getEventDesc()+" elapsed time = "+event.elapsed());
				}
				logger.debug("******************* END BWCrystalReport.buildReport EVENTS");
			}
		}

		return results;
	}
	
	@Override
	public File displayReport(int auditReportId, int userId, HttpServletResponse response) {
		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		File resultFile = null;
		String inputFilename = null;
		try{
			ReportAudit auditRow = submitReportDao.getAuditRowById(auditReportId);

	 		boolean isCrystal = auditRow.isCrystal();
	 		
	 		inputFilename = auditRow.getFileName()+"."+auditRow.getFileExt();

			//Streams the export directly to the client.
			ReportEvent start = new ReportEvent("'"+inputFilename+"' Client Stream start isCrystal = "+isCrystal);
			reportEvents.add(start);
			
			//Export all .jprint files to PDF if they don't already exist
			if( auditRow.getFileExt().equals("jprint") ){
				File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"), inputFilename);
				if( jprintFile.exists() && jprintFile.canRead()  && jprintFile.length()!=0){
					/**
					 * This will create a new report in the format of PDF so it is logged
					 * as a new report and not an update to the intermediate .jprint
					 */
					auditRow.setFileExt("pdf");
					auditRow.setReportSubmitType("User Submitted");
					auditRow.setUserViewable(true);
					auditRow.setViewerId(userId); //who viewed the report
					submitReportDao.insertReportAuditRow(auditRow);
					
					resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"),auditRow.getFileName()+".pdf");
					JasperExportManager.exportReportToPdfFile(jprintFile.getAbsolutePath(),resultFile.getAbsolutePath());
					response.setContentType("application/pdf");
					response.setHeader("Content-Disposition","inline; filename=\""+auditRow.getFileName()+".pdf\"");
					start.setEnd();
					/**
					 * Update the database
					 */
					auditRow.setReportCompleteDatetime(start.getEnd().toDate());
					auditRow.setViewedDatetime(start.getEnd().toDate());
					auditRow.setBuildElapTime(new Time(start.elapsedMilliSeconds()));
					auditRow.setViewerId(userId); //who viewed the report
					auditRow.setViewedCount(1); // This is a new report so it can only have been viewed once, now.
					
					submitReportDao.updateReportAuditRow(auditRow);
				}
				else{
					//Jprint file not found
					resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
				}
			}
			else{
				String contentDisposition = "attachment";
				resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), inputFilename);
				if(resultFile.exists() && resultFile.canRead() && resultFile.length()!=0){

					//Set the ContentType
					String fileExt = auditRow.getFileExt();
					if(fileExt.equalsIgnoreCase("PDF")){
						response.setContentType("application/pdf");
						contentDisposition = "inline";
					}
					else if(fileExt.equalsIgnoreCase("CSV") || fileExt.equalsIgnoreCase("XLS")){
						response.setContentType("application/xls");
					}
					else if(fileExt.equalsIgnoreCase("TXT")){
						contentDisposition = "attachment";
						response.setContentType("text/plain");
					}
					response.setHeader("Content-Disposition",contentDisposition+"; filename=\""+auditRow.getFileName()+"."+fileExt+"\"");
					
					start.setEnd();
					auditRow.setViewedCount(auditRow.getViewedCount()+1);
					auditRow.setViewedDatetime(start.getEnd().toDate());
					auditRow.setViewerId(userId); // who viewed the report
					submitReportDao.updateReportAuditRow(auditRow);
				}
				else{
					//File not found
					response.setContentType("application/text");
					response.setHeader("Content-Disposition","inline; filename=\"error.pdf\"");
					resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
				}
			}
		}
		catch (Exception e){
			logger.debug(e.toString(),e);
			ReportEvent reportError = new ReportEvent("'"+inputFilename+"' CLIENT OUTPUT ERROR",new DateTime(),new DateTime());
			reportEvents.add(reportError);
			try{
				resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
			}
			catch(Exception ex){
				logger.error(ex.toString(),ex);
				ex.printStackTrace();
			}
		}
		finally{
			if(logger.isDebugEnabled()){
				logger.debug("******************* ReportControllerService EVENTS");
				for(ReportEvent event : reportEvents){
					logger.debug(event.getEventDesc()+" elapsed time = "+event.elapsed());
				}
				logger.debug("******************* END ReportControllerService EVENTS");
			}
		}
		return resultFile;
	}

	/************
	 * | UTILITY FUNCTIONS...
	 * @param <T>
	 */
	@SuppressWarnings("unchecked")
	<K,V> Map<K,V> copyMap(Map<K,V> map){
		try {
			Map<K,V> copy = (Map<K,V>)map.getClass().newInstance();
			for(K k : map.keySet()){
				copy.put(k,map.get(k));
			}
			return copy;
		} catch (InstantiationException e) {
			logger.error(e.getLocalizedMessage(),e);
			e.printStackTrace();
		} catch (IllegalAccessException e) {
			logger.error(e.getLocalizedMessage(),e);
			e.printStackTrace();
		}
		return null;
	}

}
