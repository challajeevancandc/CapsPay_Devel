package com.capspay.service.batch.Impl;

import java.io.File;
import java.io.IOException;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;

import javax.naming.Context;
import javax.naming.InitialContext;
import javax.servlet.ServletOutputStream;
import javax.sql.DataSource;

import com.capspay.dao.common.CommonDao;
import com.capspay.utils.CommonUtil;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.capspay.dto.combo.ReportComboDto;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.utils.reports.ReportUtil;

import net.sf.jasperreports.engine.JRException;
import net.sf.jasperreports.engine.JasperExportManager;
import net.sf.jasperreports.engine.JasperFillManager;
import net.sf.jasperreports.engine.JasperPrint;

@PropertySource("file:///var/capspay/login.properties")
public class TimecardReportServiceImpl extends ConcurrencyControllServiceUtility {
	
	private static final Logger logger = LoggerFactory.getLogger(TimecardReportServiceImpl.class);
	
	@Autowired
	Environment environment;

	@Autowired
	CommonDao commonDao;

	protected Map<String, String> buildJasperReport(ReportComboDto report, Map<String, String> params) throws JRException {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName,"generateTcReport", "TimecardReportServiceImpl -> buildJasperReport STARTS",null);
		String reportName = report.getReportName() + ".jasper";
		String reportDir = environment.getProperty("FILESERVER_RPTPATH");
		String reportFileName = reportDir + reportName;
		String uniqueFilename = ReportUtil.getUniqueFilename(reportName) + "_" + new SecureRandom().nextInt(1000);
		String printFile = uniqueFilename + ".jprint";
		String destinationFile = environment.getProperty("FILESERVER_TMPPATH") + printFile;
		
		Connection connection = null;
		Map<String, String> results = new HashMap<String, String>();
		//int dbConnectionNumber = 0;// report.getIsDatabaseConnection(); CHANGE
		int dbConnectionNumber = report!=null ? CommonUtil.nullCheck(report.getIsDatabaseConnection()):0;
		Object contextConnection = null;

		try {
			Context context = new InitialContext();
			if (dbConnectionNumber > 0) {
				try {
					if(report!=null && "caps_tc_batch".equalsIgnoreCase(report.getReportName())){
						contextConnection = context.lookup("java:comp/env/jdbc/capspayReport" + dbConnectionNumber);
					}else{
						contextConnection = context.lookup("java:comp/env/jdbc/capspaySubmitReport" + dbConnectionNumber);
					}
				} catch (Exception e) {
					dbConnectionNumber = 0;
				}
			}
			if ((dbConnectionNumber == 0) || (contextConnection == null)) {
				if(report!=null && "caps_tc_batch".equalsIgnoreCase(report.getReportName())){
					contextConnection = context.lookup("java:comp/env/jdbc/capspayReport");
				}else{
					contextConnection = context.lookup("java:comp/env/jdbc/capspaySubmitReport");
				}
			}

			File reportFile = new File(reportFileName);
			if (!reportFile.exists()) {
				String message = "File " + reportFileName + " not found. The report design must be compiled first.";
				results.put("ERROR", message);
				return results;
			}
			results.put("reportName", printFile);
			commonDao.saveAPILog(methodName,"generateTcReport", "Setting parameters for "+printFile ,null);
			Map<String, Object> parameters = new HashMap<String, Object>();
			parameters.put("SUBREPORT_DIR", reportDir);
			// parameters.put("", reportFileName);
			String headerKey = params.get("header_key");
			String batchKey = params.get("batch_key");
			String tcJson = params.get("tcJson");
			String onlyFlagged = params.get("only_flagged");
			String onlyHavingNotes = params.get("only_having_notes");

			commonDao.saveAPILog(methodName,"generateTcReport", "Setting Header_key for : "+printFile ,null);
			if(params.containsKey("header_key")){
				parameters.put("header_key", headerKey != null ? headerKey : null);
			}

			if(params.containsKey("batch_key")) {
				parameters.put("batch_key", Long.valueOf(batchKey).longValue());
			}
			commonDao.saveAPILog(methodName,"generateTcReport", "Setting tcJson for : "+printFile ,null);
			if(params.containsKey("tcJson")){
				parameters.put("PJson", tcJson != null ? tcJson : null);
			}
			if(params.containsKey("only_flagged")) {
				parameters.put("only_flagged", Integer.parseInt(onlyFlagged));
			}
			
			if(params.containsKey("only_having_notes")){
				parameters.put("only_having_notes", onlyHavingNotes != null ? Integer.parseInt(onlyHavingNotes) : 0);
			}
			
			if(params.containsKey("hide_gross") && params.get("hide_gross") != null) {
				parameters.put("hide_gross", Integer.parseInt(params.get("hide_gross")));
			}
			commonDao.saveAPILog(methodName,"generateTcReport", "Parameters for "+printFile +"\n "+ CommonUtil.convertObjectToStr(parameters),null);

			DataSource dataSource = (DataSource) contextConnection;
			connection = dataSource.getConnection();
			connection.setReadOnly(true);
			connection.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
			commonDao.saveAPILog(methodName,"generateTcReport", "Fill jasper report STARTED",null);
			JasperFillManager.fillReportToFile(reportFileName, destinationFile, parameters, connection);
			commonDao.saveAPILog(methodName,"generateTcReport", "Fill jasper report END",null);
		} catch (Exception e) {
			commonDao.saveAPILog(methodName,"generateTcReport", "Generating report failed due to : "+e.getMessage(),null);
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		} finally {
			if (connection != null) {
				try {
					connection.close();
				} catch (SQLException e) {
					commonDao.saveAPILog(methodName,"generateTcReport", "Exceotion while closing Connection : "+e.getMessage(),null);
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}
		}
		commonDao.saveAPILog(methodName,"generateTcReport", "TimecardReportServiceImpl -> buildJasperReport ENDS",null);
		return results;
	}
	
	
	protected Map<String, String> buildBatchEntryAuditReport(ReportComboDto report, Map<String, Object> params) throws JRException {

		String reportName = report.getReportName();
		String reportDir = environment.getProperty("FILESERVER_RPTPATH");
		logger.info(" Report Directory : " + reportDir);
		Path p = Paths.get(reportName);
		reportName = p.getFileName().toString();
		String reportFileName = reportDir + reportName;
		logger.info(" Report File Name : " + reportFileName);
		String uniqueFilename = ReportUtil.getUniqueFilename(reportName) + "_" + new SecureRandom().nextInt(1000);
		String printFile = uniqueFilename + ".jprint";
		logger.info(" Print File : " + printFile);
		String destinationFile = environment.getProperty("FILESERVER_TMPPATH") + printFile;
		logger.info(" Destination File : " + destinationFile);

		Connection connection = null;
		Map<String, String> results = new HashMap<String, String>();
		//int dbConnectionNumber = 0;// report.getIsDatabaseConnection(); CHANGE
		int dbConnectionNumber = report!=null ? CommonUtil.nullCheck(report.getIsDatabaseConnection()) : 0;
		Object contextConnection = null;

		try {
			Context context = new InitialContext();
			if ((dbConnectionNumber == 0) || (contextConnection == null)) {
				contextConnection = context.lookup("java:comp/env/jdbc/capspaySubmitReport");
			}
			File reportFile = new File(reportFileName);
			if (!reportFile.exists()) {
				String message = "File " + reportFileName + " not found. The report design must be compiled first.";
				results.put("ERROR", message);
				logger.info(" Results : " + results);
				return results;
			}
			results.put("reportName", printFile);
			params.put("SUBREPORT_DIR", reportDir);
			DataSource dataSource = (DataSource) contextConnection;
			connection = dataSource.getConnection();
			connection.setReadOnly(true);
			connection.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
			JasperFillManager.fillReportToFile(reportFileName, destinationFile, params, connection);

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		} finally {
			if (connection != null) {
				try {
					connection.close();
				} catch (SQLException e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}
		}
		return results;
	}
	protected byte[] buildJasperReportForEtc(ReportComboDto report, Map<String, String> params) throws JRException {

		String reportName = report.getReportName() + ".jasper";
		String reportDir = environment.getProperty("FILESERVER_RPTPATH");
		String reportFileName = reportDir + reportName;
		String uniqueFilename = ReportUtil.getUniqueFilename(reportName);
		String printFile = uniqueFilename + ".jprint";
		
		Connection connection = null;
		Map<String, String> results = new HashMap<String, String>();
		//int dbConnectionNumber = 0;// report.getIsDatabaseConnection(); CHANGE
		int dbConnectionNumber = report!=null ? CommonUtil.nullCheck(report.getIsDatabaseConnection()) : 0;
									// IT
		Object contextConnection = null;
		
		JasperPrint jasperPrint = null;

		try {
			Context context = new InitialContext();
			if (dbConnectionNumber > 0) {
				try {
					contextConnection = context.lookup("java:comp/env/jdbc/capspaySubmitReport" + dbConnectionNumber);
				} catch (Exception e) {
					dbConnectionNumber = 0;
				}
			}
			if ((dbConnectionNumber == 0) || (contextConnection == null)) {
				contextConnection = context.lookup("java:comp/env/jdbc/capspaySubmitReport");
			}

			File reportFile = new File(reportFileName);
			logger.info("Report File : " + reportFile);
			if (!reportFile.exists()) {
				String message = "File " + reportFileName + " not found. The report design must be compiled first.";
				return message.getBytes();
			}
			results.put("reportName", printFile);

			Map<String, Object> parameters = new HashMap<String, Object>();
			parameters.put("SUBREPORT_DIR", reportDir);
			// parameters.put("", reportFileName);
			String headerKey = params.get("header_key");
			String batchKey = params.get("batch_key");
			String onlyFlagged = params.get("only_flagged");
			String onlyHavingNotes = params.get("only_having_notes");
			
			if(params.containsKey("header_key")){
				parameters.put("header_key", headerKey != null ? Long.valueOf(headerKey).longValue() : null);
			}
			
			parameters.put("batch_key", Long.valueOf(batchKey).longValue());
			
			parameters.put("only_flagged", Integer.parseInt(onlyFlagged));
			
			if(params.containsKey("only_having_notes")){
				parameters.put("only_having_notes", onlyHavingNotes != null ? Integer.parseInt(onlyHavingNotes) : 0);
			}
			
			if(params.containsKey("hide_gross") && params.get("hide_gross") != null) {
				parameters.put("hide_gross", Integer.parseInt(params.get("hide_gross")));
			}

			DataSource dataSource = (DataSource) contextConnection;
			connection = dataSource.getConnection();
			connection.setReadOnly(true);
			connection.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
			
			jasperPrint = JasperFillManager.fillReport(reportFileName, parameters, connection);

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		} finally {
			if (connection != null) {
				try {
					connection.close();
				} catch (SQLException e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}
		}
		
		if (jasperPrint == null) {
			logger.debug("Jasper report is null");
			return "Error: the filled report was null.".getBytes();
		}

		ServletOutputStream ouputStream = null;
		try {
			// export report to pdf and stream back to browser
			byte[] pdfasbytes = JasperExportManager.exportReportToPdf(jasperPrint);
			logger.debug("Exported jasper report to Pdf");
			return pdfasbytes;
		} catch (JRException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return e.getMessage().getBytes();
		} finally {
			if (ouputStream != null) {
				try {
					ouputStream.close();
				} catch (IOException ex) {
					logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
				}
			}
		}
	}
}
