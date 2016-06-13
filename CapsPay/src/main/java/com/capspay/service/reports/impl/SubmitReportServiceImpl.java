package com.capspay.service.reports.impl;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.BufferedWriter;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.FileWriter;
import java.io.IOException;
import java.io.InputStream;
import java.lang.reflect.InvocationTargetException;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.Time;
import java.sql.Types;
import java.util.ArrayDeque;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Deque;
import java.util.HashMap;
import java.util.Iterator;
import java.util.LinkedHashMap;
import java.util.LinkedList;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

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

import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.apache.commons.io.FileUtils;
import org.apache.commons.io.FilenameUtils;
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
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.EorDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.dto.reports.ParamsComboDto;
import com.capspay.dto.reports.PointZeroDto;
import com.capspay.dto.reports.ReportAuditDto;
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.model.reports.ReportAudit;
import com.capspay.model.reports.SubmitReportAudit;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.InvoiceGroupStatusEnum;
import com.capspay.utils.ReportCollatedNameType;
import com.capspay.utils.reports.AuditReportUtil;
import com.capspay.utils.reports.ReportEvent;
import com.capspay.utils.reports.ReportUtil;
import com.lowagie.text.Document;
import com.lowagie.text.DocumentException;
import com.lowagie.text.pdf.PdfCopy;
import com.lowagie.text.pdf.PdfDictionary;
import com.lowagie.text.pdf.PdfName;
import com.lowagie.text.pdf.PdfNumber;
import com.lowagie.text.pdf.PdfReader;
import com.lowagie.text.pdf.PdfString;

@Service(value = "submitReportService")
@PropertySource("file:///var/capspay/login.properties")
@Transactional
public class SubmitReportServiceImpl extends ConcurrencyControllServiceUtility implements SubmitReportService {

	public static final Logger logger = LoggerFactory.getLogger(SubmitReportServiceImpl.class);

	@Autowired
	SubmitReportDao submitReportDao;

	@Autowired
	Environment environment;

	@Autowired
	InvoiceDao invoiceDao;
	
	@Autowired
	EorDao eorDao;
	
	@Autowired
	GtnCalculationService gtnCalculationService;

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
			paramsComboDtoList = this.submitReportDao.populateReportParamCombo(sourceTable, sourceDisplayValue, sourceReportValue, sourceSql, filter, searchValue);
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

	public Collection<ReportComboDto> getChildReportsRecursively(int reportId, Map<String, String> parameters) {
		Deque<ReportComboDto> reports = new ArrayDeque<ReportComboDto>();
		try {
			while (true) {
				ReportComboDto clientDiskReport = null;
				ReportComboDto childReport = (ReportComboDto) this.submitReportDao.getChildReportById(reportId);
				if (childReport != null) {
					if (childReport.getIsGenericDiskExport() == 1) {
						String invoiceNumber = parameters.get("pInvoice_from");
						String eorId = parameters.get("peor");
						if (invoiceNumber != null) {
							clientDiskReport = this.submitReportDao.getClientDiskReport(reportId, invoiceNumber, eorId);
						}
					}
					if (clientDiskReport != null) {
						clientDiskReport.setChild(true);
						clientDiskReport.setDiskExport(true);
						clientDiskReport.setIsGenericDiskExport(0);
						reports.add(clientDiskReport);
						reportId = clientDiskReport.getReportId();
					} else {
						childReport.setChild(true);
						reports.add(childReport);
						reportId = childReport.getReportId();
					}
				} else {
					break;
				}
			}
		} catch (Exception ex) {
			logger.info(ex.getLocalizedMessage());
			ex.printStackTrace();
		}

		return reports;
	}

	public Map<String, String> buildReport(Map<String, String> parameters) throws Exception {
		
		if (logger.isDebugEnabled()) {
			logger.debug("*********\n\t Received request for report '" + parameters.get("reportName") + "'");
		}

		Map<String, String> results = new HashMap<String, String>();

		ReportComboDto mainReport = getReportById(Integer.parseInt(parameters.get("reportId")));
		if (mainReport == null) {
			results.put("ERROR", "Report not found.");
			return results;
		}

		// EorExport directory -
		String exportDirectory = parameters.get("eorExportDir");
		if ((exportDirectory == null) || (exportDirectory.isEmpty())) {
			exportDirectory = environment.getProperty("FILESERVER_OUTPATH"); // "/var/tmp";
		}
		File eorExportDirectory = new File(exportDirectory);
		parameters.remove("eorExportDir");

		// Default fileExt is PDF
		if (parameters.get("rptFmt") == null) {
			parameters.put("reportFormat", "PDF");
			parameters.put("rptFmt", "PDF");
		} else {
			parameters.put("reportFormat", parameters.get("rptFmt"));
		}

		// Create a list of reports to run
		Deque<ReportComboDto> reports = new ArrayDeque<ReportComboDto>();
		reports.add(mainReport);
		// Add to this any child reports
		reports.addAll(getChildReportsRecursively(mainReport.getReportId(), parameters));

		for (ReportComboDto report : reports) {

			// Make a copy of the params so they can be reused.
			Map<String, String> parametersCopy = copyMap(parameters);

			// Determine report format
			if (report.getReportFormats().indexOf(parametersCopy.get("reportFormat")) == -1) {
				String[] formats = report.getReportFormats().split(",");
				parametersCopy.put("reportFormat", formats[0]);
			}

			/***
			 * | DIRECTORIES The default is to stream the report to the user so
			 * the report is stored in the OUTPATH directory. If the report is
			 * not to be streamed to the user or the file is a child report it
			 * will be saved to an EOR base directory and then either to the
			 * userid directory (e.g. .../selliott) or in the case
			 * rp_report.export_dir is not null/empty to the indicated
			 * export_dir.
			 */
			File baseDir;
			boolean useOutPath = false;
			if (report.isChild()) {
				if (report.getExportDirectory() != null && !report.getExportDirectory().isEmpty())
					baseDir = new File(eorExportDirectory, report.getExportDirectory());
				else
					baseDir = new File(eorExportDirectory, parametersCopy.get("userName"));
			} else if (report.getExportDirectory() != null && !report.getExportDirectory().isEmpty()) {
				baseDir = new File(eorExportDirectory, report.getExportDirectory());
			} else {
				baseDir = new File(environment.getProperty("FILESERVER_OUTPATH"));
				useOutPath = true;
			}

			// Run makeDir to be sure it is there
			try {
				if (!baseDir.exists() && !baseDir.mkdirs()) {
					results.put("ERROR", "The directory '" + baseDir.getPath() + "' could not be created!");
					return results;
				}
			} catch (Exception e) {
				logger.error(e.getLocalizedMessage(), e);
				e.printStackTrace();
				results.put("ERROR", "An Error occurred while creating the directory '" + baseDir.getPath() + "' could not be created!" + "<br/><br/>" + e.toString());
				return results;
			}

			Map<String, String> reportResults;
			if (report.getIsCrystal() == 1) {
				reportResults = buildCrystalReport(parametersCopy, report, baseDir, useOutPath);
			} else if (report.getStoreProcedureName() != null && !report.getStoreProcedureName().isEmpty()) {
				reportResults = buildStoredProcedureReport(parametersCopy, report, baseDir, exportDirectory, useOutPath);
			} else {
				reportResults = buildJasperReport(parametersCopy, report, baseDir, useOutPath);
			}

			// Only the main results are returned except if there has been an
			// error
			if (!report.isChild() && useOutPath) {
				results.putAll(reportResults);
			} else if (reportResults.containsKey("ERROR")) {
				if (results.containsKey("CHILD_REPORT_ERROR")) {
					results.put("CHILD_REPORT_ERROR", results.get("ERROR") + "<br/><br/>" + reportResults.get("ERROR"));
				} else {
					results.put("CHILD_REPORT_ERROR", reportResults.get("ERROR"));
				}
			}

			if (!report.isChild() && !useOutPath) { // export the primary file
													// again, to OUTPATH

				baseDir = new File(environment.getProperty("FILESERVER_OUTPATH"));
				// Make a copy of the params so they can be reused.
				parametersCopy = copyMap(parameters);
				useOutPath = true;

				// Run makeDir to be sure it is there
				try {
					if (!baseDir.exists() && !baseDir.mkdirs()) {
						results.put("ERROR", "The directory '" + baseDir.getPath() + "' could not be created!");
						return results;
					}
				} catch (Exception e) {
					logger.error(e.getLocalizedMessage(), e);
					e.printStackTrace();
					results.put("ERROR", "An Error occurred while creating the directory '" + baseDir.getPath() + "' could not be created!" + "<br/><br/>" + e.toString());
					return results;
				}

				Map<String, String> outPathReportResults;
				if (report.getIsCrystal() == 1) {
					outPathReportResults = buildCrystalReport(parametersCopy, report, baseDir, useOutPath);
				} else if (report.getStoreProcedureName() != null && !report.getStoreProcedureName().isEmpty()) {
					outPathReportResults = buildStoredProcedureReport(parametersCopy, report, baseDir, exportDirectory, useOutPath);
				} else {
					outPathReportResults = buildJasperReport(parametersCopy, report, baseDir, useOutPath);
				}
				results.putAll(outPathReportResults);
			}

		}
		results.put("reportSubmitType", parameters.get("reportSubmitType"));
		return results;
	}

	private Map<String, String> buildJasperReport(Map<String, String> parameters, ReportComboDto report, File baseDir, boolean useOutPath) throws Exception {

		Map<String, String> results = new HashMap<String, String>();

		String fileName = report.getFileName(); // file system name xxxx.yyy
		String reportName = report.getReportName().replaceAll("[^\\d|^\\w]", "_");

		String uniqueFilename = ReportUtil.getUniqueFilename(reportName);
		parameters.put("uniqFilename", uniqueFilename);
		parameters.put("fileExt", "jprint");
		parameters.put("pIsGtnProcess", "false");

		// Default fileExt is PDF
		String reportFormatParameter = parameters.remove("reportFormat");
		if (reportFormatParameter == null) {
			reportFormatParameter = "PDF";
		}

		parameters.put("reportName", reportName);// name of the report
													// "Invoice / Tax Wage Statement"

		// Insert initial row in the database
		ReportAuditDto auditRow = AuditReportUtil.buildInitialAuditRow(parameters);
		if (useOutPath && auditRow != null) {
			SubmitReportAudit reportAudit = new SubmitReportAudit();
			BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
			BeanUtils.copyProperties(reportAudit, auditRow);
			//auditRow = this.gtnCalculationService.saveReportAuditRow(auditRow);
			reportAudit = submitReportDao.saveSubmitReportAuditRow(reportAudit);
			auditRow.setReportAuditId(reportAudit.getReportAuditId());
		}
		// Update params with the newly created id
		parameters.put("reportAuditId", auditRow.getReportAuditId() + "");

		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		ReportEvent buildStartEvent = new ReportEvent("'" + reportName + "' Build Start");
		reportEvents.add(buildStartEvent);

		File sourceFile = new File(environment.getProperty("FILESERVER_RPTPATH"), fileName);
		if (!sourceFile.exists()) {
			String message = "Report " + reportName + " cannot be found on the server in '" + environment.getProperty("FILESERVER_RPTPATH") + "' " + "Please be sure it has been compiled and placed on the server.";
			results.put("ERROR", message);
			return results;
		}

		Connection connection = null;
		InputStream inputStream = null;
		try {
			ReportEvent fileReadEvent = new ReportEvent("'" + reportName + "' file load and build to JasperReport - JRLoader.loadObject(" + fileName + ")");
			reportEvents.add(fileReadEvent);
			inputStream = new FileInputStream(environment.getProperty("FILESERVER_RPTPATH") + fileName);
			JasperReport jasperReport = (JasperReport) JRLoader.loadObject(inputStream);
			fileReadEvent.setEndTime();

			ReportEvent parametersFillEvent = new ReportEvent("'" + reportName + "' read and build params");
			reportEvents.add(parametersFillEvent);
			JRParameter[] inputParameters = jasperReport.getParameters();
			Map<String, Object> filledParametersMap = new HashMap<String, Object>();
			logger.debug("Jasper report: '" + reportName + "'");
			for (JRParameter parameter : inputParameters) {
				if (parameter.isSystemDefined()) {
					continue;
				}
				String parameterValue = parameters.get(parameter.getName());
				if (parameterValue == null) {
					// fillParams.put(param.getName(),null);
					logger.debug("null, -- " + parameter.getName());
					continue;
				} else if (parameter.getValueClass().equals(String.class)) {
					filledParametersMap.put(parameter.getName(), parameterValue);
					logger.debug(parameterValue + ", -- " + parameter.getName());
				} else {
					filledParametersMap.put(parameter.getName(), ReportUtil.typeParameter(parameter.getValueClass(), parameter.getName(), parameterValue));
				}
			}
			filledParametersMap.put("SUBREPORT_DIR", environment.getProperty("FILESERVER_RPTPATH"));
			filledParametersMap.put(JRParameter.REPORT_VIRTUALIZER, new JRFileVirtualizer(100, environment.getProperty("FILESERVER_TMPPATH")));

			if (reportFormatParameter.equalsIgnoreCase("CSV")) {
				filledParametersMap.put(JRParameter.IS_IGNORE_PAGINATION, Boolean.TRUE);
			}

			parametersFillEvent.setEndTime();

			auditRow = AuditReportUtil.buildParametersToAuditRow(parameters);

			ReportEvent fillReportEvent = new ReportEvent("'" + reportName + "' run SQL query and fill report to file.");
			reportEvents.add(fillReportEvent);

			Context context = new InitialContext();

			int dbConnectionNumber = report.getIsDatabaseConnection();
			Object contextConnection = null;
			if (dbConnectionNumber > 0) {
				try {
					contextConnection = context.lookup("java:comp/env/jdbc/capspayReport" + dbConnectionNumber);
				} catch (Exception e) {
					dbConnectionNumber = 0;
				}
			}
			if ((dbConnectionNumber == 0) || (contextConnection == null)) {
				contextConnection = context.lookup("java:comp/env/jdbc/capspayReport");
			}

			DataSource dataSource = (DataSource) contextConnection;
			connection = dataSource.getConnection();
			connection.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
			connection.setReadOnly(true);

			String printFile = uniqueFilename + ".jprint";
			JasperFillManager.fillReportToFile(sourceFile.getAbsolutePath(), environment.getProperty("FILESERVER_TMPPATH") + printFile, filledParametersMap, connection);
			fillReportEvent.setEndTime();

			// Export to XLS
			if (reportFormatParameter.equalsIgnoreCase("XLS")) {
				JasperPrint jPrintFile = (JasperPrint) JRLoader.loadObjectFromFile(environment.getProperty("FILESERVER_TMPPATH") + printFile);
				JRXlsExporter exporter = new JRXlsExporter();
				exporter.setParameter(JRXlsExporterParameter.IS_REMOVE_EMPTY_SPACE_BETWEEN_ROWS, Boolean.TRUE);
				exporter.setParameter(JRExporterParameter.JASPER_PRINT, jPrintFile);
				exporter.setParameter(JRExporterParameter.OUTPUT_FILE_NAME, environment.getProperty("FILESERVER_OUTPATH") + uniqueFilename + ".xls");
				exporter.setParameter(JRXlsExporterParameter.SHEET_NAMES, new String[] { reportName });
				exporter.setParameter(JRXlsExporterParameter.IGNORE_PAGE_MARGINS, Boolean.TRUE);
				exporter.setParameter(JRXlsExporterParameter.OFFSET_X, 0);
				exporter.setParameter(JRXlsExporterParameter.IS_IGNORE_CELL_BORDER, Boolean.FALSE);
				exporter.setParameter(JRXlsExporterParameter.IS_DETECT_CELL_TYPE, true);
				exporter.setParameter(JRXlsExporterParameter.IS_WHITE_PAGE_BACKGROUND, false);
				exporter.setParameter(JRXlsExporterParameter.IS_COLLAPSE_ROW_SPAN, true);
				exporter.setParameter(JRXlsExporterParameter.IS_REMOVE_EMPTY_SPACE_BETWEEN_COLUMNS, true);
				exporter.setParameter(JRXlsExporterParameter.IS_REMOVE_EMPTY_SPACE_BETWEEN_ROWS, true);

				// new params
				exporter.setParameter(JRXlsExporterParameter.IS_ONE_PAGE_PER_SHEET, Boolean.FALSE);

				// Debug
				// Map<String,String> props =
				// exporter.getJasperReportsContext().getProperties();
				// for(String propName : props.keySet()){
				// System.out.println(propName.toString()+" - "+props.get(propName).toString());
				// }

				exporter.exportReport();

				parameters.put("fileExt", "xls");
				if (auditRow != null) {
					auditRow.setUserViewable(true);
					auditRow.setFileExt(parameters.get("fileExt"));
				}
			} else if (reportFormatParameter.equalsIgnoreCase("CSV")) {
				JasperPrint jPrintFile = (JasperPrint) JRLoader.loadObjectFromFile(environment.getProperty("FILESERVER_TMPPATH") + printFile);
				JRCsvExporter exporter = new JRCsvExporter();
				exporter.setParameter(JRExporterParameter.JASPER_PRINT, jPrintFile);
				exporter.setParameter(JRExporterParameter.OUTPUT_FILE_NAME, environment.getProperty("FILESERVER_OUTPATH") + uniqueFilename + ".csv");

				exporter.setParameter(JRCsvExporterParameter.IGNORE_PAGE_MARGINS, Boolean.TRUE);

				// Debug
				// Map<String,String> props =
				// exporter.getJasperReportsContext().getProperties();
				// for(String propName : props.keySet()){
				// System.out.println(propName.toString()+" - "+props.get(propName).toString());
				// }

				exporter.exportReport();

				parameters.put("fileExt", "csv");
				if (auditRow != null) {
					auditRow.setUserViewable(true);
					auditRow.setFileExt(parameters.get("fileExt"));
				}
			} else {
				// This is an intermediate file not visible to the user so
				// override the default setting
				if (auditRow != null) {
					auditRow.setUserViewable(false);
				}
			}

			buildStartEvent.setEndTime();
			SubmitReportAudit submitReportAudit= new SubmitReportAudit();
			if (auditRow != null) {
				auditRow.setReportCompleteDatetime(reportEvents.peekFirst().getEndTime().toDate());
				auditRow.setBuildElapTime(new Time(reportEvents.peekFirst().elapsedMilliSeconds()));

				if (useOutPath && auditRow.getReportAuditId() != null) {
					//this.gtnCalculationService.saveReportAuditRow(auditRow);
					BeanUtils.copyProperties(submitReportAudit, auditRow);
					submitReportDao.saveSubmitReportAuditRow(submitReportAudit);
				}

				// TODO: will need to handle user viewerable options.
				results.put("reportAuditId", auditRow.getReportAuditId() + "");
			}
			results.put("reportFormat", parameters.get("fileExt"));
		} catch (JRException e) {
			logger.error(e.getMessage());
			logger.error(ExceptionUtils.getStackTrace(e));
			buildStartEvent.setEndTime();
			ReportEvent reportError = new ReportEvent("'" + reportName + "' BUILD ERROR", new DateTime(), new DateTime());
			reportEvents.add(reportError);
			if (auditRow != null && auditRow.getReportAuditId() != null) {
				// BWAuditReport.persistAuditRowError(e.getMessage(), auditRow);
			}
			logger.error(e.toString(), e);
			results.put("ERROR", e.getMessage());
		} catch (Exception e) {
			logger.error(e.getMessage());
			logger.error(ExceptionUtils.getStackTrace(e));
			buildStartEvent.setEndTime();
			ReportEvent reportError = new ReportEvent("'" + reportName + "' BUILD ERROR", new DateTime(), new DateTime());
			reportEvents.add(reportError);
			if (auditRow != null && auditRow.getReportAuditId() != null) {
				// BWAuditReport.persistAuditRowError(e.getMessage(), auditRow);
			}
			logger.error(e.getLocalizedMessage());
			results.put("ERROR", e.getMessage());
		} finally {
			try {
				if (connection != null && !connection.isClosed()) {
					connection.close();
				}
			} catch (Exception e) {
				logger.error(e.getMessage());
				logger.error(ExceptionUtils.getStackTrace(e));
				e.printStackTrace();
			}
			IOUtils.closeQuietly(inputStream);
			if (logger.isDebugEnabled()) {
				logger.debug("******************* BWJasperReport.buildReport EVENTS");
				for (ReportEvent event : reportEvents) {
					logger.debug(event.getEventDescription() + " elapsed time = " + event.elapsed());
				}
				logger.debug("******************* END BWJasperReport.buildReport EVENTS");
			}
		}

		return results;

	}

		// TODO Auto-generated method stub

		public  Map<String,String> buildStoredProcedureReport(Map<String,String> paramsCopy, ReportComboDto report, File baseDir, String eorExportDir, boolean usingOutPath) throws IllegalAccessException, InvocationTargetException{

		Map<String, String> results = new HashMap<String, String>();

		String rptName = report.getReportName().replaceAll("[^\\d|^\\w]", "_");

		String invGrp = paramsCopy.get("pInvoiceGroup_from");
		if ("TJ_COST_CODE_EXPORT".equals(report.getReportCode()) && invGrp != null && !invGrp.isEmpty())
		rptName += "_IG" + invGrp;
		paramsCopy.put("reportName", rptName);
		String reportName = report.getReportName().replaceAll("[^\\d|^\\w]", "_");

		String uniqueFilename = ReportUtil.getUniqueFilename(reportName);

		paramsCopy.put("uniqFilename", uniqueFilename);

		String reportFormat = paramsCopy.get("reportFormat");
		if (report.isDiskExport()) {
			String expF = report.getReportFormats();
			if ((expF != null) && (expF.length() < 4)) {
				paramsCopy.remove("preportFormat");
				paramsCopy.put("preportFormat", expF);
				reportFormat = expF;
			}
		}
			
		String fileExt = reportFormat.toLowerCase();

		paramsCopy.put("fileExt", fileExt);

		// Insert initial row in the database
		ReportAuditDto auditRow = AuditReportUtil.buildInitialAuditRow(paramsCopy);
		if (usingOutPath && auditRow != null) {
			SubmitReportAudit reportAudit = new SubmitReportAudit();
			BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
			BeanUtils.copyProperties(reportAudit, auditRow);
			reportAudit = submitReportDao.saveSubmitReportAuditRow(reportAudit);
			auditRow.setReportAuditId(reportAudit.getReportAuditId());
		}
		// Update params with the newly created id
		paramsCopy.put("reportAuditId", auditRow.getReportAuditId() + "");

		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		ReportEvent buildStart = new ReportEvent("'" + rptName + "' Build Start");
		reportEvents.add(buildStart);

		/******** Build the call *****/
		String storedProcedure = report.getStoreProcedureName(); 
		ReportEvent callSproc = new ReportEvent("'" + storedProcedure + "' CALL");
		reportEvents.add(callSproc);
		StringBuffer call = new StringBuffer();
		call.append("{call ").append("CapsPay." + storedProcedure).append("(");

		List<String> paramKeys = new ArrayList<String>();
		Iterator<String> keyItr = paramsCopy.keySet().iterator();
		String comma = "";
		if (report.isDiskExport() == false) {
			paramKeys.add("pInvoice_from");
			paramKeys.add("pInvoice_to");
			paramKeys.add("preportFormat");
			paramKeys.add("pUserId");
			paramKeys.add("peor");
			call.append("?,?,?,?,?");
		} else {
			while (keyItr.hasNext()) {
				String paramKey = keyItr.next();

				// Sanity check
				if (paramKey.startsWith("p") && !paramKey.equals("pdfOnly")) {
					paramKeys.add(paramKey);
					call.append(comma).append("?");
					comma = ",";
				}
			}
		}
		call.append(")}");

		Connection con = null;
		CallableStatement cs = null;
		BufferedWriter bfw = null;
		try {
			Context context = new InitialContext();

			int dbConnectorNum = report.getIsDatabaseConnection();
			Object contextConn = null;
			if (dbConnectorNum > 0) {
				try {
					contextConn = context.lookup("java:/comp/env/jdbc/capspayReport" + dbConnectorNum);
				} catch (Exception e) {
					dbConnectorNum = 0;
				}
			}
			if ((dbConnectorNum == 0) || (contextConn == null)) {
				contextConn = context.lookup("java:/comp/env/jdbc/capspayReport");
			}

			DataSource dataSource = (DataSource) contextConn;
			con = dataSource.getConnection();
			con.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
			con.setReadOnly(true);

			cs = con.prepareCall(call.toString());
			String key, val;
			String callParms = "";
			for (int i = 0; i < paramKeys.size(); i++) {
				key = paramKeys.get(i);
				val = paramsCopy.get(key);
				callParms = callParms + key + "=" + val + " ";
				if (val == null || val.isEmpty()) {
					cs.setNull(i + 1, Types.VARCHAR);

				} else {
					cs.setString(i + 1, val);
				}
			}

			ResultSet rs = cs.executeQuery();
			callSproc.setEndTime();

			// Print results to file
			String printFile = uniqueFilename;
			if ((fileExt != null) && (!fileExt.isEmpty())) {
				printFile = uniqueFilename + "." + fileExt; // params.get("fileExt");
			}
			bfw = new BufferedWriter(new FileWriter(new File(baseDir, printFile)));
			ReportEvent fileWrite = new ReportEvent("Writing to File " + printFile);
			reportEvents.add(fileWrite);

			while (rs.next()) {
				bfw.write("CSV".equalsIgnoreCase(reportFormat) ? removeTrailingSpaces(rs.getString(1)) : rs.getString(1));
				bfw.write("\r\n");
			}
			fileWrite.setEndTime();
			buildStart.setEndTime();

			// TODO: will need to handle user viewerable options.
			results.put("reportAuditId", auditRow.getReportAuditId() + "");
			results.put("fileExt", paramsCopy.get("fileExt"));

			}
		  catch (Exception e) {
			buildStart.setEndTime();
			ReportEvent reportError = new ReportEvent("'" + rptName + "' BUILD ERROR", new DateTime(), new DateTime());
			reportEvents.add(reportError);
			String msg = e.getMessage() == null ? "Error caused by " + e.toString() : e.getMessage();
			results.put("ERROR", msg);
		} finally {
			if (cs != null) {
				try {
					cs.close();
				} catch (Exception e) {
					e.printStackTrace();
				}
			}
			if (con != null) {
				try {
					con.close();
				} catch (Exception e) {
					e.printStackTrace();
				}
			}
			IOUtils.closeQuietly(bfw);
		}

		return results;
		
	 }

	private static String buildParamsToSV(Map<String, String> params,
			Set<String> keys) {
		StringBuilder sb = new StringBuilder();
		for (String key : keys) {
			sb.append("|").append(key).append("=").append(params.get(key));
		}
		return sb.toString().substring(1);
	}

	private static Pattern trailingSpaces = Pattern.compile("\\s+,");

	private static String removeTrailingSpaces(String input) {
		Matcher matcher = trailingSpaces.matcher(input);
		String output = matcher.replaceAll(",");
		return output;
	}
	private Map<String, String> buildCrystalReport(Map<String, String> params, ReportComboDto report, File baseDir, boolean usingOutPath) {
		return null;
		/*
		 * Map<String,String> results = new HashMap<String,String>();
		 * 
		 * String fileName = report.getFileName(); //file system name xxxx.yyy
		 * String rptName =
		 * report.getReportName().replaceAll("[^\\d|^\\w]","_"); String
		 * uniqFilename = ReportUtil.getUniqFilename(rptName);
		 * params.put("uniqFilename",uniqFilename);
		 * params.put("reportName",rptName);//name of the report
		 * "Invoice / Tax Wage Statement"
		 * 
		 * String reportFormat = params.remove("reportFormat");
		 * results.put("fileExt",reportFormat.toLowerCase());
		 * params.put("fileExt",reportFormat.toLowerCase());
		 * 
		 * 
		 * //Insert initial row in the database ReportAudit auditRow =
		 * AuditReportUtil.buildInitialAuditRow(params); if (usingOutPath &&
		 * auditRow != null) {
		 * this.submitReportDao.insertReportAuditRow(auditRow); } //Update
		 * params with the newly created id
		 * params.put("reportAuditId",auditRow.getReportAuditId()+"");
		 * 
		 * 
		 * Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		 * ReportEvent buildStart = new
		 * ReportEvent("'"+rptName+"' Build Start");
		 * reportEvents.add(buildStart);
		 * 
		 * File sourceFile = new
		 * File(environment.getProperty("FILESERVER_RPTPATH"),fileName);
		 * if(!sourceFile.exists()){ String msg =
		 * "Report "+rptName+" cannot be found on the server. "+
		 * "Please be sure it has been compiled and placed on the server.";
		 * results.put("ERROR",msg); return results; }
		 * 
		 * Connection con = null; ResultSet rs = null; ReportClientDocument
		 * reportClientDocument = null; BufferedInputStream bufIS = null;
		 * FileOutputStream fos = null; try{ //Should only be called once for
		 * each application start if(schema==null){ Context context = new
		 * InitialContext();
		 * 
		 * int dbConnectorNum = report.getIsDatabaseConnection(); Object
		 * contextConn = null; if (dbConnectorNum > 0) { try { contextConn =
		 * context.lookup("java:comp/env/jdbc/capspayReport"+dbConnectorNum); }
		 * catch(Exception e) { dbConnectorNum = 0; } } if ((dbConnectorNum ==
		 * 0) || (contextConn == null)) { contextConn =
		 * context.lookup("java:comp/env/jdbc/capspayReport"); }
		 * 
		 * DataSource dataSource = (DataSource) contextConn; con =
		 * dataSource.getConnection();
		 * con.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
		 * con.setReadOnly(true); schema = con.getMetaData().getURL(); //This is
		 * a bit hacky using the connection url but unless a query is returned
		 * database metadata //can't be used. // schema =
		 * schema.substring(schema.lastIndexOf("/")+1,schema.indexOf("?")); }
		 * 
		 * ReportEvent fileRead = new ReportEvent("'"+rptName+"' file load");
		 * reportEvents.add(fileRead); reportClientDocument = new
		 * ReportClientDocument();
		 * reportClientDocument.setReportAppServer(ReportClientDocument
		 * .inprocConnectionString);
		 * reportClientDocument.open(sourceFile.getAbsolutePath(),
		 * OpenReportOptions._openAsReadOnly); //
		 * reportClientDocument.getDatabaseController
		 * ().logon(BWReports.CRYSTAL_DB_USERNAME,
		 * BWReports.CRYSTAL_DB_PASSWORD); fileRead.setEnd();
		 * 
		 * DatabaseController databaseController =
		 * reportClientDocument.getDatabaseController();
		 * 
		 * Tables tables = databaseController.getDatabase().getTables();
		 */
		/**
		 * For debugging
		 */
		/*
		 * // tables =
		 * reportClientDocument.getDatabaseController().getDatabase()
		 * .getTables(); // System.out.println(
		 * "\n\n************************** CRYSTAL DATASOURCE INFO"); // for
		 * (int i=0; i < tables.size(); i++) { // ITable originalTable =
		 * tables.getTable(i); // IConnectionInfo tInfo =
		 * originalTable.getConnectionInfo(); // PropertyBag pBag =
		 * tInfo.getAttributes(); // IStrings iStrings = pBag.getPropertyIDs();
		 * // System.out.println("//// TABLE "+i); // for(int j=0;
		 * j<iStrings.size(); j++){ // String key = iStrings.get(j); //
		 * System.out.println("\t"+key+" = "+pBag.getStringValue(key)); // } //
		 * } //
		 * System.out.println("EOF ******************* CRYSTAL DATASOURCE INFO\n\n"
		 * ); // System.out.println(
		 * "\n\n************************** CRYSTAL DATADEFINITION INFO"); //
		 * IDataDefinition dataDefinition = //
		 * reportClientDocument.getDataDefController().getDataDefinition(); //
		 * for(IField field : dataDefinition.getFormulaFields()){ // if(field
		 * instanceof FormulaField) //
		 * System.out.println(((FormulaField)field).getText()); // } //
		 * System.out
		 * .println("EOF ******************* CRYSTAL DATADEFINITION INFO\n\n");
		 * // System.out.println(
		 * "\n\n************************** CRYSTAL CUSTOMFUNCTIONS INFO"); // //
		 * IDataDefinition dataDefinition = // //
		 * reportClientDocument.getDataDefController().getDataDefinition(); //
		 * for(ICustomFunction field : dataDefinition.getCustomFunctions()){ //
		 * System.out.println(field.getText()); // } // System.out.println(
		 * "EOF ******************* CRYSTAL CUSTOMFUNCTIONS INFO\n\n");
		 * 
		 * for (int i=0; i < tables.size(); i++) { ITable originalTable =
		 * tables.getTable(i); IConnectionInfo tInfo =
		 * originalTable.getConnectionInfo();
		 * 
		 * PropertyBag nuBag = new PropertyBag();
		 * nuBag.put("JNDI Datasource Name", "capspayReport");
		 * nuBag.put("JNDI Initial Context", "java:/comp/env/jdbc");
		 * //nuBag.put("Connection String", schema);
		 * nuBag.put("Trusted_Connection", "b(true)");
		 * nuBag.put("Integrated Security", false); nuBag.put("URI",
		 * "net.sourceforge.jtds.jdbc.Driver");
		 * 
		 * //nuBag.put("Connection URL", schema);
		 * nuBag.put("Database Class Name", "net.sourceforge.jtds.jdbc.Driver");
		 * nuBag.put("Use JDBC", "false"); nuBag.put("Server Type",
		 * "JDBC (JNDI)"); nuBag.put("Database DLL","crdb_jdbc.dll");
		 * 
		 * tInfo.setKind(ConnectionInfoKind.SQL); tInfo.setAttributes(nuBag);
		 * 
		 * originalTable.setConnectionInfo(tInfo);
		 * 
		 * // System.out.println(tInfo.getUserName() + "-- " +
		 * tInfo.getPassword());
		 * 
		 * String qName = originalTable.getQualifiedName(); qName =
		 * schema.substring(schema.lastIndexOf("=") + 1, schema.length()) +
		 * qName.substring(qName.indexOf("."), qName.length());
		 * 
		 * System.out.println(schema); originalTable.setQualifiedName(qName);
		 * 
		 * System.out.println("starting setTableLocation "+(new
		 * Date()).toString());
		 * databaseController.setTableLocation(originalTable,
		 * tables.getTable(i));
		 * System.out.println("finished setTableLocation "+(new
		 * Date()).toString());
		 * 
		 * } //Do the subreports SubreportController subReportController =
		 * reportClientDocument.getSubreportController(); IStrings
		 * subreportNames = subReportController.getSubreportNames(); for(int
		 * j=0; j<subreportNames.size(); j++){ String subreportName =
		 * subreportNames.get(j); ISubreportClientDocument subreport =
		 * subReportController.getSubreport(subreportName);
		 * 
		 * DatabaseController subdatabaseController =
		 * subreport.getDatabaseController(); Tables subtables =
		 * subdatabaseController.getDatabase().getTables(); for (int i=0; i <
		 * subtables.size(); i++) { ITable originalTable =
		 * subtables.getTable(i); IConnectionInfo tInfo =
		 * originalTable.getConnectionInfo();
		 * 
		 * PropertyBag nuBag = new PropertyBag();
		 * nuBag.put("JNDI Datasource Name", "report-submit");
		 * nuBag.put("JNDI Initial Context", "java:/comp/env/jdbc");
		 * nuBag.put("Database Name",schema); nuBag.put("Database",schema);
		 * nuBag.put("Trusted_Connection", "b(true)");
		 * nuBag.put("Database Class Name", "net.sourceforge.jtds.jdbc.Driver");
		 * nuBag.put("Server Type", "JDBC (JNDI)");
		 * nuBag.put("Database DLL","crdb_jdbc.dll");
		 * 
		 * tInfo.setAttributes(nuBag); originalTable.setConnectionInfo(tInfo);
		 * 
		 * String qName = originalTable.getQualifiedName(); qName =
		 * schema.substring(schema.lastIndexOf("=") + 1, schema.length()) +
		 * qName.substring(qName.indexOf("."), qName.length());
		 * originalTable.setQualifiedName(qName);
		 * 
		 * subdatabaseController.setTableLocation(subtables.getTable(i),
		 * originalTable); } }
		 * 
		 * // System.out.println("starting verifyDatabase "+(new
		 * Date()).toString()); // reportClientDocument.verifyDatabase(); //
		 * System.out.println("finished verifyDatabase "+(new
		 * Date()).toString());
		 * 
		 * 
		 * 
		 * 
		 * ReportEvent paramFill = new
		 * ReportEvent("'"+rptName+"' read and build params");
		 * reportEvents.add(paramFill); ITable table =
		 * reportClientDocument.getDatabase().getTables().get(0);
		 * ParameterFieldController parameterFieldController =
		 * reportClientDocument
		 * .getDataDefController().getParameterFieldController();
		 * for(IParameterField param : ((IProcedure)table).getParameters()){
		 * String pName = param.getName(); //All params are String at the
		 * moment... no need to coerce.
		 * log.debug("Crystal report: '"+rptName+"'");
		 * 
		 * String val = ""; if (pName.startsWith("@")) { val =
		 * params.get(pName.substring(1)); } else { val = params.get(pName); }
		 * 
		 * if(val != null ) { val =
		 * val.equalsIgnoreCase("true")?"1":val.equalsIgnoreCase
		 * ("false")?"0":val; logger.debug(val+", -- "+pName); } else {
		 * logger.debug("null, -- "+pName); }
		 *//**
		 * NOTE: see xi4_rasjava_apiRef_en/index.html. If setting the value
		 * for a subreport then the first parameter is the name of the
		 * subreport.
		 */
		/*
		 * try { System.out.println(pName+" --- " + val);
		 * parameterFieldController.setCurrentValue("",pName,val); }
		 * catch(Exception e){ logger.error("CRYSTAL REPORT PARAMETER ERROR:");
		 * logger.error("\t Report: \t"+reportClientDocument.displayName());
		 * logger.error("\t Param Name: \t"+pName);
		 * logger.error("\t Param Value: \t"+val);
		 * logger.error("\t Param Type: \t"+param.getType()); throw new
		 * Exception(e); } } paramFill.setEnd();
		 * 
		 * 
		 * ReportEvent buildPdf = new
		 * ReportEvent("'"+rptName+"' build image to memory");
		 * reportEvents.add(buildPdf); ReportExportFormat reportExportFormat =
		 * ReportExportFormat.PDF;//Default
		 *//***
		 * | Excel Format - XLS
		 */
		/*
		 * ExcelExportFormatOptions excelOptions = null;
		 * if(reportFormat.equalsIgnoreCase("XLS")){ reportExportFormat =
		 * ReportExportFormat.MSExcel;
		 * 
		 * //Get Excel pagination options excelOptions = new
		 * ExcelExportFormatOptions();
		 * if(params.containsKey("ExportPageBreaks")){
		 * excelOptions.setExportPageBreaks
		 * (Boolean.valueOf(params.get("ExportPageBreaks")));
		 * params.remove("ExportPageBreaks"); }
		 * if(params.containsKey("ConvertDatesToStrings")){
		 * excelOptions.setConvertDatesToStrings
		 * (Boolean.valueOf(params.get("ConvertDatesToStrings")));
		 * params.remove("ConvertDatesToStrings"); }
		 * if(params.containsKey("ShowGridlines")){
		 * excelOptions.setShowGridlines
		 * (Boolean.valueOf(params.get("ShowGridlines")));
		 * params.remove("ShowGridlines"); }
		 * 
		 * //Sets up the column width based on the indicated object
		 * if(params.containsKey("BaseAreaType")){
		 * if(ExcelColumnWidthMeasures.WHOLE_REPORT
		 * .name().equals(params.get("BaseAreaType")))
		 * excelOptions.setBaseAreaType(AreaSectionKind.wholeReport); else
		 * if(ExcelColumnWidthMeasures
		 * .PAGE_HEADER.name().equals(params.get("BaseAreaType")))
		 * excelOptions.setBaseAreaType(AreaSectionKind.pageHeader); else
		 * if(ExcelColumnWidthMeasures
		 * .DETAILS.name().equals(params.get("BaseAreaType")))
		 * excelOptions.setBaseAreaType(AreaSectionKind.detail); else
		 * if(ExcelColumnWidthMeasures
		 * .GROUP_FOOTER.name().equals(params.get("BaseAreaType")))
		 * excelOptions.setBaseAreaType(AreaSectionKind.groupFooter); else
		 * if(ExcelColumnWidthMeasures
		 * .REPORT_FOOTER.name().equals(params.get("BaseAreaType")))
		 * excelOptions.setBaseAreaType(AreaSectionKind.reportFooter);
		 * params.remove("BaseAreaType"); } else
		 * if(params.containsKey("ConstantColWidth")){ try{ //Set up the column
		 * width based on an points measure Double val =
		 * Double.valueOf(params.get("ConstantColWidth"));
		 * excelOptions.setConstantColWidth((int)(val*96/72)); //1 Inch = 72
		 * Points and 1 Inch = 96 Pixels. Pixels? or x = y * (96/72)
		 * excelOptions.setUseConstantColWidth(true); } catch(Exception e){
		 * e.printStackTrace(); } params.remove("ConstantColWidth"); }
		 * 
		 * //Export page header and footers
		 * if(params.containsKey("ExportPageAreaPairType")){
		 * if(ExcelHdrFtrOptionsEnum
		 * .ONCE_PER_REPORT.name().equals(params.get("ExportPageAreaPairType")))
		 * excelOptions
		 * .setExportPageAreaPairType(ExportPageAreaPairKind.oncePerReport);
		 * else if(ExcelHdrFtrOptionsEnum.NONE.name().equals(params.get(
		 * "ExportPageAreaPairType")))
		 * excelOptions.setExportPageAreaPairType(ExportPageAreaPairKind
		 * .noPageAreaPair); else
		 * if(ExcelHdrFtrOptionsEnum.ON_EACH_PAGE.name().equals
		 * (params.get("ExportPageAreaPairType")))
		 * excelOptions.setExportPageAreaPairType
		 * (ExportPageAreaPairKind.forEachPage);
		 * params.remove("ExportPageAreaPairType"); } }
		 *//***
		 * | CSV Format
		 */
		/*
		 * CharacterSeparatedValuesExportFormatOptions csvOptions = null;
		 * if(reportFormat.equalsIgnoreCase("CSV")){ reportExportFormat =
		 * ReportExportFormat.characterSeparatedValues; csvOptions = new
		 * CharacterSeparatedValuesExportFormatOptions();
		 * csvOptions.setSeparator(","); csvOptions.setDelimiter("\"");
		 * //csvOptions
		 * .setExportMode(ICharacterSeparatedValuesExportFormatOptions
		 * .ExportMode.legacyMode);
		 * csvOptions.setReportSectionsOption(ExportSectionsOption
		 * .exportIsolated);
		 * csvOptions.setGroupSectionsOption(ExportSectionsOption
		 * .exportIsolated); }
		 * 
		 * 
		 * ExportOptions options = new ExportOptions();
		 * options.setExportFormatType(reportExportFormat);
		 * 
		 * if(excelOptions != null) options.setFormatOptions(excelOptions); else
		 * if(csvOptions != null ) options.setFormatOptions(csvOptions);
		 * 
		 * bufIS = new
		 * BufferedInputStream(reportClientDocument.getPrintOutputController
		 * ().export(options),2048); reportClientDocument.close();
		 * buildPdf.setEnd();
		 * 
		 * ReportEvent outputPdf = new
		 * ReportEvent("'"+rptName+"' output image to file");
		 * reportEvents.add(outputPdf); String printFile =
		 * uniqFilename+"."+reportFormat.toLowerCase();
		 *//**
		 * If we have an export dir create a base directory using the
		 * eorExport directory
		 */
		/*
		 * fos = new FileOutputStream(new File(baseDir,printFile)); byte[] bytes
		 * = new byte[1024]; int bytesRead; while((bytesRead =
		 * bufIS.read(bytes)) != -1) { fos.write(bytes, 0, bytesRead); }
		 * fos.flush(); outputPdf.setEnd(); buildStart.setEnd();
		 * 
		 * if(logger.isDebugEnabled()){
		 * logger.debug("Saved Crystal Reports file "+printFile); }
		 * 
		 * if (usingOutPath) { auditRow =
		 * AuditReportUtil.buildParamsToAuditRow(params); if(auditRow != null){
		 * auditRow
		 * .setReportCompleteDatetime(reportEvents.peekFirst().getEnd().toDate
		 * ()); auditRow.setBuildElapTime(new
		 * Time(Long.parseLong(reportEvents.peekFirst().elapsed())));
		 * if(auditRow.getReportAuditId() != null){
		 * this.submitReportDao.updateReportAuditRow(auditRow); } auditRow =
		 * AuditReportUtil.buildParamsToAuditRow(params); } } //TODO: will need
		 * to handle user viewerable options.
		 * results.put("reportAuditId",auditRow.getReportAuditId()+"");
		 * results.put("reportFormat",reportFormat); } catch(Exception e){
		 * buildStart.setEnd(); ReportEvent reportError = new
		 * ReportEvent("'"+rptName+"' BUILD ERROR",new DateTime(),new
		 * DateTime()); reportEvents.add(reportError); String msg =
		 * e.getMessage()==null?"Error caused by "+e.toString():e.getMessage();
		 * if(auditRow != null && auditRow.getReportAuditId() != null){ //
		 * BWAuditReport.persistAuditRowError(msg, auditRow); }
		 * logger.error(msg, e); results.put("ERROR",msg); } finally{ if (rs !=
		 * null) { try { rs.close(); } catch (Exception e) {
		 * logger.error(e.getMessage());
		 * logger.error(ExceptionUtils.getStackTrace(e)); //e.printStackTrace();
		 * } } if (con != null) { try { con.close(); } catch (Exception e) {
		 * logger.error(e.getMessage());
		 * logger.error(ExceptionUtils.getStackTrace(e)); e.printStackTrace(); }
		 * } if (reportClientDocument != null) { try {
		 * reportClientDocument.close(); } catch (Exception e) {
		 * logger.error(e.getMessage());
		 * logger.error(ExceptionUtils.getStackTrace(e)); e.printStackTrace(); }
		 * } IOUtils.closeQuietly(fos); IOUtils.closeQuietly(bufIS);
		 * if(logger.isDebugEnabled()){
		 * logger.debug("******************* BWCrystalReport.buildReport EVENTS"
		 * ); for(ReportEvent event : reportEvents){
		 * logger.debug(event.getEventDesc
		 * ()+" elapsed time = "+event.elapsed()); }
		 * logger.debug("******************* END BWCrystalReport.buildReport EVENTS"
		 * ); } }
		 * 
		 * return results;
		 */
	}

	@Override
	public File displayReport(String tcReportName, Integer auditReportId, Integer userId, HttpServletResponse response) {
		
		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		ReportAudit auditRow = new ReportAudit();
		File resultFile = null;
		String inputFilename = null;
		boolean isCrystal = false;
		boolean isTcReport = false;
		
		try {
			if (auditReportId != null) {
				auditRow = submitReportDao.getAuditRowById(auditReportId);
				isCrystal = auditRow.isCrystal();
			} else {
				// for TC report
				isTcReport = true;
				auditRow.setFileName(tcReportName.substring(0, tcReportName.indexOf(ApplicationConstants.STR_PERIOD)));
				auditRow.setFileExt("jprint");
			}
			
			inputFilename = auditRow.getFileName() + ApplicationConstants.STR_PERIOD + auditRow.getFileExt();

			// Streams the export directly to the client.
			ReportEvent startEvent = new ReportEvent("'" + inputFilename + "' Client Stream start isCrystal = " + isCrystal);
			reportEvents.add(startEvent);

			// Export all .jprint files to PDF if they don't already exist
			if (auditRow.getFileExt().equals("jprint")) {
				File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"), inputFilename);
				if (jprintFile.exists() && jprintFile.canRead() && jprintFile.length() != 0) {
					/**
					 * This will create a new report in the format of PDF so it
					 * is logged as a new report and not an update to the
					 * intermediate .jprint
					 */
					if (!isTcReport) {
						auditRow.setFileExt("pdf");
						auditRow.setReportSubmitType("User Submitted");
						auditRow.setUserViewable(true);
						auditRow.setViewerId(userId); // who viewed the report
						submitReportDao.insertReportAuditRow(auditRow);
					}
					resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), auditRow.getFileName() + ".pdf");
					JasperExportManager.exportReportToPdfFile(jprintFile.getAbsolutePath(), resultFile.getAbsolutePath());
					response.setContentType("application/pdf");
					response.setHeader("Content-Disposition", "inline; filename=\"" + auditRow.getFileName() + ".pdf\"");
					startEvent.setEndTime();
					/**
					 * Update the database
					 */
					if (!isTcReport) {
						auditRow.setReportCompleteDatetime(startEvent.getEndTime().toDate());
						auditRow.setViewedDatetime(startEvent.getEndTime().toDate());
						auditRow.setBuildElapTime(new Time(startEvent.elapsedMilliSeconds()));
						auditRow.setViewerId(userId); // who viewed the report this is a new report so it can only have been viewed once, now.
						auditRow.setViewedCount(1);

						submitReportDao.updateReportAuditRow(auditRow);
					}
				} else {
					// Jprint file not found
					resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
				}
			} else {
				String contentDisposition = "attachment";
				resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), inputFilename);
				if (resultFile.exists() && resultFile.canRead() && resultFile.length() != 0) {

					// Set the ContentType
					String fileExt = auditRow.getFileExt();
					if (fileExt.equalsIgnoreCase("PDF")) {
						response.setContentType("application/pdf");
						contentDisposition = "inline";
					} else if (fileExt.equalsIgnoreCase("CSV") || fileExt.equalsIgnoreCase("XLS")) {
						response.setContentType("application/xls");
					} else if (fileExt.equalsIgnoreCase("TXT")) {
						contentDisposition = "attachment";
						response.setContentType("text/plain");
					}
					response.setHeader("Content-Disposition", contentDisposition + "; filename=\"" + auditRow.getFileName() + ApplicationConstants.STR_PERIOD + fileExt + "\"");

					if (isTcReport) {
						startEvent.setEndTime();
						auditRow.setViewedCount(auditRow.getViewedCount() + 1);
						auditRow.setViewedDatetime(startEvent.getEndTime().toDate());
						auditRow.setViewerId(userId); // who viewed the report
						submitReportDao.updateReportAuditRow(auditRow);
					}
				} else {
					// File not found
					response.setContentType("application/text");
					response.setHeader("Content-Disposition", "inline; filename=\"error.pdf\"");
					resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
				}
			}
		} catch (Exception e) {
			logger.debug(e.toString(), e);
			ReportEvent reportError = new ReportEvent("'" + inputFilename + "' CLIENT OUTPUT ERROR", new DateTime(), new DateTime());
			reportEvents.add(reportError);
			try {
				resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
			} catch (Exception ex) {
				logger.error(ex.toString(), ex);
				ex.printStackTrace();
			}
		} finally {
			if (logger.isDebugEnabled()) {
				logger.debug("******************* ReportControllerService EVENTS");
				for (ReportEvent event : reportEvents) {
					logger.debug(event.getEventDescription() + " elapsed time = " + event.elapsed());
				}
				logger.debug("******************* END ReportControllerService EVENTS");
			}
		}
		return resultFile;
	}

	@Override
	public File displaySubmitReport(String tcReportName, Integer auditReportId, Integer userId, HttpServletResponse response) {
		
		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		SubmitReportAudit auditRow = new SubmitReportAudit();
		File resultFile = null;
		String inputFilename = null;
		boolean isCrystal = false;
		boolean isTcReport = false;
		
		try {
			if (auditReportId != null) {
				auditRow = submitReportDao.getAuditRowByIdForSubmitReports(auditReportId);
				isCrystal = auditRow.isCrystal();
			} else {
				// for TC report
				isTcReport = true;
				auditRow.setFileName(tcReportName.substring(0, tcReportName.indexOf(ApplicationConstants.STR_PERIOD)));
				auditRow.setFileExt("jprint");
			}
			
			inputFilename = auditRow.getFileName() + ApplicationConstants.STR_PERIOD + auditRow.getFileExt();

			// Streams the export directly to the client.
			ReportEvent startEvent = new ReportEvent("'" + inputFilename + "' Client Stream start isCrystal = " + isCrystal);
			reportEvents.add(startEvent);

			// Export all .jprint files to PDF if they don't already exist
			if (auditRow.getFileExt().equals("jprint")) {
				File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"), inputFilename);
				if (jprintFile.exists() && jprintFile.canRead() && jprintFile.length() != 0) {
					/**
					 * This will create a new report in the format of PDF so it
					 * is logged as a new report and not an update to the
					 * intermediate .jprint
					 */
					if (!isTcReport) {
						auditRow.setFileExt("pdf");
						auditRow.setReportSubmitType("User Submitted");
						auditRow.setUserViewable(true);
						auditRow.setViewerId(userId); // who viewed the report
						submitReportDao.insertSubmitReportAuditRow(auditRow);
					}
					resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), auditRow.getFileName() + ".pdf");
					JasperExportManager.exportReportToPdfFile(jprintFile.getAbsolutePath(), resultFile.getAbsolutePath());
					response.setContentType("application/pdf");
					response.setHeader("Content-Disposition", "inline; filename=\"" + auditRow.getFileName() + ".pdf\"");
					startEvent.setEndTime();
					/**
					 * Update the database
					 */
					if (!isTcReport) {
						auditRow.setReportCompleteDatetime(startEvent.getEndTime().toDate());
						auditRow.setViewedDatetime(startEvent.getEndTime().toDate());
						auditRow.setBuildElapTime(new Time(startEvent.elapsedMilliSeconds()));
						auditRow.setViewerId(userId); // who viewed the report this is a new report so it can only have been viewed once, now.
						auditRow.setViewedCount(1);

						submitReportDao.saveSubmitReportAuditRow(auditRow);
					}
				} else {
					// Jprint file not found
					resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
				}
			} else {
				String contentDisposition = "attachment";
				resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), inputFilename);
				if (resultFile.exists() && resultFile.canRead() && resultFile.length() != 0) {

					// Set the ContentType
					String fileExt = auditRow.getFileExt();
					if (fileExt.equalsIgnoreCase("PDF")) {
						response.setContentType("application/pdf");
						contentDisposition = "inline";
					} else if (fileExt.equalsIgnoreCase("CSV") || fileExt.equalsIgnoreCase("XLS")) {
						response.setContentType("application/xls");
					} else if (fileExt.equalsIgnoreCase("TXT")) {
						contentDisposition = "attachment";
						response.setContentType("text/plain");
					}
					response.setHeader("Content-Disposition", contentDisposition + "; filename=\"" + auditRow.getFileName() + ApplicationConstants.STR_PERIOD + fileExt + "\"");

					if (isTcReport) {
						startEvent.setEndTime();
						auditRow.setViewedCount(auditRow.getViewedCount() + 1);
						auditRow.setViewedDatetime(startEvent.getEndTime().toDate());
						auditRow.setViewerId(userId); // who viewed the report
						submitReportDao.saveSubmitReportAuditRow(auditRow);
					}
				} else {
					// File not found
					response.setContentType("application/text");
					response.setHeader("Content-Disposition", "inline; filename=\"error.pdf\"");
					resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
				}
			}
		} catch (Exception e) {
			logger.debug(e.toString(), e);
			ReportEvent reportError = new ReportEvent("'" + inputFilename + "' CLIENT OUTPUT ERROR", new DateTime(), new DateTime());
			reportEvents.add(reportError);
			try {
				resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
			} catch (Exception ex) {
				logger.error(ex.toString(), ex);
				ex.printStackTrace();
			}
		} finally {
			if (logger.isDebugEnabled()) {
				logger.debug("******************* ReportControllerService EVENTS");
				for (ReportEvent event : reportEvents) {
					logger.debug(event.getEventDescription() + " elapsed time = " + event.elapsed());
				}
				logger.debug("******************* END ReportControllerService EVENTS");
			}
		}
		return resultFile;
	}
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public PreInvoiceAuditDto generateReports(PreInvoiceAuditDto preInvoiceAudit, boolean isAutomated) throws Exception {
		boolean isEdit = false;//(preInvoiceAudit.getIsConsolidate() == 1); 
		Long invoiceGroupId = preInvoiceAudit.getInvoiceGroupId();
		InvoiceGroupDto invoiceGroup = gtnCalculationService.getInvoiceGroupById(invoiceGroupId);
		Integer eorId = preInvoiceAudit.getEorId();
		
		// update invoice group status if it is generate report from the application
		
		if (!isAutomated) {
			gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, "Running");
		}
	
		eorId = eorId != null && eorId != 0 ? eorId : invoiceGroup.getEorId();
		String invoiceGroupStatus = invoiceGroup.getStatus();
		invoiceGroupStatus = isAutomated ? InvoiceGroupStatusEnum.Processed.name() : invoiceGroupStatus;
		Integer projectId = preInvoiceAudit.getProjectId();
		projectId = projectId != null ?  projectId : invoiceGroup.getProjectId();
		Integer reportGroupId = null;
		Map<String, String> parameters;
		ArrayDeque<ReportEvent> reportEvents;
		ReportAuditDto collatedAuditRow;
		String collatedName;
		boolean splitReportsByCPJN = false;
		List<String> cpjnList = null;
		if (invoiceGroupStatus != null && !invoiceGroupStatus.isEmpty() && (InvoiceGroupStatusEnum.Running.name().equals(invoiceGroupStatus))) {
			preInvoiceAudit.setErrorMessage("ERROR: Invoice group " + invoiceGroupId + " is " + invoiceGroupStatus + " and cannot be re-run.");
			preInvoiceAudit.setInvoiceGroupStatus(invoiceGroupStatus);
		} else {
			preInvoiceAudit.setInvoiceGroupStatus(InvoiceGroupStatusEnum.Running.name());
			if (projectId != null) {
				// Fetch report group
				if (preInvoiceAudit.getReportGroupId() == null || preInvoiceAudit.getReportGroupId() == 0) {
					reportGroupId = gtnCalculationService.getReportGroupByProjectId(projectId);
				} else {
					reportGroupId = preInvoiceAudit.getReportGroupId();
				}
				
				if (reportGroupId == null) {
					// No report group
					preInvoiceAudit.setErrorMessage("Print reports on invoice group " + invoiceGroupId + " has failed.  No Report Group found!");
				} else {
					// Invoice has report group set up. Execute reports based on order.
					
					List<ReportGroupAutomationDetailDto> automationDetail = gtnCalculationService.getReportGroupAutomationDetailList(projectId, reportGroupId);
					
					if (automationDetail.size() == 0) {
						// If not reports set up under report group
						String errorMessage = "No reports are configured for idProject " + projectId + " - idReportGroup " + reportGroupId;
						preInvoiceAudit.setErrorMessage(errorMessage);
						logger.error(errorMessage);
					} else {
						
						parameters = new HashMap<String, String>();
						parameters.put("reportGroupId", reportGroupId + "");
						parameters.put("idProject", projectId + "");
						parameters.put("idInvoiceGroup", invoiceGroupId + "");
						parameters.put("pInvoiceGroup_to", invoiceGroupId + "");
						parameters.put("pInvoiceGroup_from", invoiceGroupId + "");
						parameters.put("peor", invoiceGroup.getEorId() + "");
						parameters.put("pUserId", preInvoiceAudit.getUserId() + "");
						parameters.put("pPrintParams", "false");
						parameters.put("pdfOnly", "1");
						parameters.put("userViewable", "0"); // default for the reports to be built to collated
						parameters.put("reportSubmitType", "Automatic");

						String exportDirectory = preInvoiceAudit.getExportDirectory();
						exportDirectory = exportDirectory != null ? exportDirectory : eorDao.getExportDirectoryForEor(eorId);
						parameters.put("eorExportDir", exportDirectory);

						collatedName = ReportUtil.getCollatedName(automationDetail.get(0).getProjectName(), invoiceGroupId, true);

						// The unique name for Collated Automatic report type is the collated name
						parameters.put("uniqFilename", collatedName);
						parameters.put("fileExt", "pdf");
						parameters.put("reportName", collatedName);
						parameters.put("idProject", projectId + "");
						parameters.put("isCrystal", "0");

						// use the first report to build collate filename to begin the ReportEvents
						reportEvents = new ArrayDeque<ReportEvent>();
						ReportEvent buildStartEvent = new ReportEvent("'" + collatedName + "' Build Start");
						reportEvents.add(buildStartEvent);

						collatedAuditRow = AuditReportUtil.buildParametersToAuditRow(parameters);
						collatedAuditRow.setCreatedOn(buildStartEvent.getStartTime().toDate());
						collatedAuditRow.setUserViewable(true); // default for the collated report

						for (ReportGroupAutomationDetailDto report : automationDetail) {
							if (report.getIsRunByCPJN() == 1) {
								splitReportsByCPJN = true;
								break;
							}
						}
						
						// Get CPJN list
						if (splitReportsByCPJN) {
							cpjnList = gtnCalculationService.fetchCpjnRowsForInvoiceGroup(invoiceGroupId);
						}
						
						List<ReportGroupAutomationDetailDto> invoiceGroupReports = new LinkedList<ReportGroupAutomationDetailDto>();
						List<ReportGroupAutomationDetailDto> batchEntryAuditReports  = new LinkedList<ReportGroupAutomationDetailDto>();
						
						int groupCopies = 1;

						// Iterate through all reports
						for (ReportGroupAutomationDetailDto report : automationDetail) {

							System.out.println(report.getReportName());
							// If the invoice group is_check_reissue and the report is not a check - continue;
							/*if ((isEdit ? report.isEditCopies() : report.getInvoiceCopies() == 0) !report.isEditCopies() || (!report.isCheck() && preInvoiceAudit.getIsCheckReissue() == 1)) {
								continue;
							}*/
							
							// If report is not for EDIT & IG status is pre-invoiced
							// IF report is not for INVOICE & IT status is INVOICE 
							// IF report is for CHECK PRINTING and checks are not assigned
							if ((invoiceGroup.getIsFinalized() == 0 && report.getIsEditCopies() == 0) 
									|| (invoiceGroup.getIsFinalized() == 1 && report.getIsInvoiceCopies() == 0)
									|| (invoiceGroup.getIsFinalized() == 1 && report.getIsInvoiceCopies() == 1 && report.getIsCheck() == 1 && invoiceGroup.getIsCheckNumbersAssigned() == 0)) {
								continue;
							}

							// IsRunByInvoice reports
							invoiceGroupReports.add(report);
							
							if (report.getReportName().contains("Batch Entry")) {
								batchEntryAuditReports.add(report);
							}
						}
						
						if (batchEntryAuditReports.size() > 0) {
							ReportGroupAutomationDetailDto report = batchEntryAuditReports.get(0);
							String clientBatchEntryAuditName = "Client Batch Entry Audit";
							
							if (report.getReportName().contains("Features")) {
								clientBatchEntryAuditName = "Client Batch Entry Audit Features";
							}
							
							ReportGroupAutomationDetailDto clientBatchEntryAuditReport = gtnCalculationService.getAutomatedReportByName(clientBatchEntryAuditName);
							clientBatchEntryAuditReport.setIsBatchCopies(report.getIsBatchCopies());
							clientBatchEntryAuditReport.setIsEditCopies(report.getIsEditCopies());
							clientBatchEntryAuditReport.setIsGroupEditCopies(report.getIsGroupEditCopies());
							clientBatchEntryAuditReport.setIsGroupInvoiceCopies(report.getIsGroupInvoiceCopies());
							clientBatchEntryAuditReport.setIsInvoiceCopies(report.getIsInvoiceCopies());
							clientBatchEntryAuditReport.setProjectId(report.getProjectId());
							clientBatchEntryAuditReport.setProjectName(report.getProjectName());
							clientBatchEntryAuditReport.setIsRunByCPJN(report.getIsRunByCPJN());
							clientBatchEntryAuditReport.setIsRunByInvoice(report.getIsRunByInvoice());
							clientBatchEntryAuditReport.setReportOrder(report.getReportOrder());
							batchEntryAuditReports.add(clientBatchEntryAuditReport);
						}
						
						// Sanity check
						if (invoiceGroupReports.size() == 0) {
							String msg = "No Edit copies are configured for idProject " + projectId + " - reportGroupId " + reportGroupId;
							throw new RuntimeException(msg);
						}
						ReportEvent buildReportsEvent = new ReportEvent("'" + collatedName + "' Building Individual Reports");
						reportEvents.add(buildReportsEvent);
						Map<String, ReportGroupAutomationDetailDto> finalReports = new LinkedHashMap<String, ReportGroupAutomationDetailDto>();
						int reportOrder = 5000;

						// Used to track and try/catch report problems only
						ReportGroupAutomationDetailDto report = new ReportGroupAutomationDetailDto();

						try {

							/***
							 * 
							 * Then do InvoiceGrp reports, but if group is
							 * run-by-cpjn, skip the run-by-cpjn reports
							 * 
							 */
							for (ReportGroupAutomationDetailDto invoiceGroupReport : invoiceGroupReports) {
								String fileName = "";

								if ((invoiceGroupReport.getIsCheck() == 0) && (!splitReportsByCPJN || (invoiceGroupReport.getIsRunByCPJN() == 0))) {

									// if(report.getIsCrystal()==1){
									// fileName =
									// buildCrystalPDF(report,params,null,null);
									// }
									try	{
										fileName = buildJasperPDF(invoiceGroupReport, parameters, null, isAutomated);
										finalReports.put(reportOrder + fileName, invoiceGroupReport);
									} catch (Exception e) {
										e.printStackTrace();
										logger.info(e.getLocalizedMessage());
										continue;
									}
									
									reportOrder++;

								}
							}
							
							for (ReportGroupAutomationDetailDto batchEntryAuditReport : batchEntryAuditReports) {
								try {
									buildJasperPDF(batchEntryAuditReport, parameters, null, isAutomated);
								} catch (Exception e) {
									e.printStackTrace();
									logger.info(e.getLocalizedMessage());
									continue;
								}
							}

							/***
							 * If the report group is run-by-CPJN, and there is
							 * a list of CPJNs from the gross, then do the
							 * run-by-CPJN reports. Copy params for same reason
							 * as by-invoice.
							 * 
							 */
							Map<String, String> cpjnParams = ReportUtil.cloneParams(parameters);
							if (splitReportsByCPJN && cpjnList != null && cpjnList.size() > 0) {
								for (String cpjn : cpjnList) {

									for (ReportGroupAutomationDetailDto invoiceGroupReport : invoiceGroupReports) {
										report = invoiceGroupReport;
										String fileName = "";

										//
										// for run-by-cpjn, loop around the
										// reports, setting the cpjn param for
										// each.
										if (report.getIsCheck() == 0 && report.getIsRunByCPJN() == 1) {
											try {
												fileName = buildJasperPDF(report, cpjnParams, cpjn, isAutomated);

												finalReports.put(reportOrder + fileName, invoiceGroupReport);
											} catch (Exception e) {
												e.printStackTrace();
												logger.info(e.getLocalizedMessage());
												continue;
											}
											reportOrder++;

										}
									}

								}
							}

							/***
							 * Do disk export for reports with child reports -
							 * first make another clone of the params If the
							 * group is run-by-cpjn, the run-by-invoice flag
							 * will be zero on all reports
							 */
							/*
							 * for(String invoiceNum :
							 * gtnData.getInvoiceList()){ invoiceParams =
							 * BWReportUtil.cloneParams(params);
							 * invoiceParams.put("pInvoice_from",invoiceNum);
							 * invoiceParams.put("pInvoice_to", invoiceNum);
							 * 
							 * for(RpReportAutomatedRow _report : exportRpts){
							 * report = _report; String fileName = ""; if
							 * (report.getIsCheck() != 1) {
							 * 
							 * if ((report.getChildReportCode() != null) &&
							 * (!report.getChildReportCode().isEmpty()) &&
							 * (invoiceNum != null)) { //handle child reports
							 * for disk export String idEor =
							 * invoiceParams.get("peor"); if ((idEor != null)) {
							 * 
							 * SqlMapClient sqlMapper =
							 * IbatisConfig.getSqlMapInstance(); Long idReport =
							 * new Long(report.getIdReport()); RpReportRow row =
							 * (RpReportRow) sqlMapper.queryForObject(
							 * "RpReportSqlMap.getChildReport", idReport); if
							 * ((row!=null) && (row.isGenericDiskExport())) {
							 * RpReportRow rowE =
							 * RpReportSqlServiceImpl.getClientDiskReport
							 * (idReport, invoiceNum, sqlMapper, idEor);
							 * 
							 * if ((rowE != null) && (rowE.getExportDir() !=
							 * null) && (!rowE.getExportDir().isEmpty())) {
							 * rowE.setChild(true); rowE.setDiskExport(true);
							 * rowE.setIsGenericDiskExport(0); boolean
							 * usingOutPath = true; String exportDir =
							 * invoiceParams.get("eorExportDir"); if ((exportDir
							 * == null) || (exportDir.isEmpty())) { exportDir =
							 * ServerProperties.fileServerOutPath; //"/var/tmp";
							 * } File eorExportDir = new File(exportDir); File
							 * baseDir; baseDir = new
							 * File(eorExportDir,rowE.getExportDir());
							 * if(rowE.getSproc()!=null &&
							 * !rowE.getSproc().isEmpty()){ //ignore returned
							 * map, since it will write file
							 * BWStoredProcedureReport
							 * .buildReport(invoiceParams, rowE, baseDir,
							 * eorExportDir, usingOutPath); } } } } }
							 * 
							 * } } }
							 */

							/***
							 * 
							 * Do check reports last
							 * 
							 */
							for (ReportGroupAutomationDetailDto invoiceGroupReport : invoiceGroupReports) {
								report = invoiceGroupReport;
								String fileName = "";

								if (report.getIsCheck() == 1) {
									try {
										fileName = buildJasperPDF(report, parameters, null, isAutomated);
										finalReports.put(reportOrder + fileName, invoiceGroupReport);
									} catch (Exception e) {
										e.printStackTrace();
										logger.info(e.getLocalizedMessage());
										continue;
									}
									reportOrder++;

								}
							}

						/*} catch (FileNotFoundException fnfe) {
							String msg = "File " + report.getFileName() + " could not be found on the file system " + environment.getProperty("FILESERVER_RPTPATH");
							preInvoiceAudit.setErrorMessage(msg);
							return preInvoiceAudit;
						} catch (JRException e) {
							String msg = e.getMessage().isEmpty() ? e.toString() : e.getMessage();
							// All or nothing successful completion of all
							// reports

							logger.error(e.toString());

							preInvoiceAudit.setErrorMessage(msg);
							return preInvoiceAudit;
*/						} catch (Exception e) {
							String msg = e.getMessage().isEmpty() ? e.toString() : e.getMessage();
							// All or nothing successful completion of all
							// reports

							logger.error(msg, e);

							throw new RuntimeException(msg);
						} finally {
							buildReportsEvent.setEndTime();
						}

						// Build the collated PDF document.
						ReportEvent buildCollated = new ReportEvent("'" + collatedName + "' Building Collated Report");
						reportEvents.add(buildCollated);
						File collatedFile = new File(environment.getProperty("FILESERVER_OUTPATH"), collatedName + ".pdf");
						FileOutputStream fos = null;
						FileInputStream fis = null;
						try {
							fos = new FileOutputStream(collatedFile);
							BufferedOutputStream bos = new BufferedOutputStream(fos);
							Document collatedPDF = new Document();
							PdfCopy pdfCopy = new PdfCopy(collatedPDF, bos);
							collatedPDF.open();
							for (int gc = 1; gc <= groupCopies; gc++) {
								for (String keyName : finalReports.keySet()) {
									ReportGroupAutomationDetailDto autoRpt = finalReports.get(keyName);
									String rptFileName = keyName.substring(4);
									fis = new FileInputStream(environment.getProperty("FILESERVER_TMPPATH") + rptFileName);
									PdfReader pdfReader = new PdfReader(new BufferedInputStream(fis));
									int copies = (isEdit ? (autoRpt.getIsEditCopies()) : autoRpt.getIsInvoiceCopies());
									boolean isCheck = autoRpt.getIsCheck() == 1;
									for (int copy = 0; copy < copies; copy++) {
										int numPages = pdfReader.getNumberOfPages();
										for (int page = 0; page < numPages;) {
											if (isCheck && page == 0) {
												PdfDictionary dict = pdfReader.getPageN(page + 1);
												dict.put(PdfName.NAME, new PdfString("ISCHECK"));
												PdfNumber pdfPages = new PdfNumber(numPages);
												dict.put(PdfName.PAGES, pdfPages);
											}
											pdfCopy.addPage(pdfCopy.getImportedPage(pdfReader, ++page));
										}
									}
								}
							}
							collatedPDF.close();
						} catch (IOException ioe) {
							preInvoiceAudit.setErrorMessage(ioe.getLocalizedMessage());
							logger.error(ioe.toString(), ioe);
							return preInvoiceAudit;
						} catch (DocumentException e) {
							preInvoiceAudit.setErrorMessage(e.getLocalizedMessage());
							logger.error(e.toString(), e);
							return preInvoiceAudit;
						} catch (Exception e) {
							preInvoiceAudit.setErrorMessage(e.getLocalizedMessage());
							logger.error(e.toString(), e);
							return preInvoiceAudit;
						} finally {
							IOUtils.closeQuietly(fos);
							IOUtils.closeQuietly(fis);
							buildCollated.setEndTime();
							reportEvents.peekFirst().setEndTime();
						}

						
						// Fillin the params
						collatedAuditRow.setReportAuditId(null);
						collatedAuditRow.setReportCompleteDatetime(reportEvents.peekFirst().getEndTime().toDate());
						collatedAuditRow.setBuildElapTime(new Time(reportEvents.peekFirst().elapsedMilliSeconds()));
						collatedAuditRow.setRemoveDatetime(null);
						// gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, "RUNNING");
						
						logger.info("invoiceGroupId : " + invoiceGroupId);
						collatedAuditRow = gtnCalculationService.saveReportAuditRow(collatedAuditRow);
						
						//submitReportDao.setInvoiceStatus(invoiceGroupId, preInvoiceAudit.getStatus());
						preInvoiceAudit.setReportAuditId(collatedAuditRow.getReportAuditId());
						
						if (!isAutomated) {
							gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, "Processed");
						}
					

						if (logger.isDebugEnabled()) {
							logger.debug("******************* BWReportAutomatedService.buildReportGroupProject EVENTS");
							for (ReportEvent event : reportEvents) {
								logger.debug(event.getEventDescription() + " elapsed time = " + event.elapsed());
							}
							logger.debug("******************* END BWReportAutomatedService.buildReportGroupProject EVENTS");
						}

					}
				}
			}
		}
		return preInvoiceAudit;
	}

	private String buildJasperPDF(ReportGroupAutomationDetailDto report, Map<String, String> parameters, String cpjNum, boolean isAutomated) throws Exception {
		String fileName = report.getFileName(); // file system name xxxx.yyy
		String uniqFilename = getGroupFilename(fileName, parameters.get("idInvoiceGroup"), cpjNum);
		parameters.put("uniqFilename", uniqFilename);
		String reportName = report.getReportName(); // name of the report
													// "Invoice / Tax Wage Statement"

		Deque<ReportEvent> jasperEvents = new ArrayDeque<ReportEvent>();
		ReportEvent buildStart = new ReportEvent("'" + reportName + "' Build Start");
		jasperEvents.add(buildStart);

		if (cpjNum != null) {
			parameters.put("pCPJob_from", cpjNum);
			parameters.put("pCPJob_to", cpjNum);
		}

		parameters.put("reportName", reportName);
		parameters.put("reportId", report.getReportId() + "");
		parameters.put("pIsGtnProcess", "true");
		parameters.put("idCrystal", "0");
		parameters.put("fileExt", "jprint");
		ReportAuditDto auditRowDto = AuditReportUtil.buildInitialAuditRow(parameters);
		// This is an intermediate file not visible to the user so override the
		// default setting
		boolean userViewable = auditRowDto.isUserViewable();
		auditRowDto.setUserViewable(false);
		auditRowDto = gtnCalculationService.saveReportAuditRow(auditRowDto);
		parameters.put("reportAuditId", auditRowDto.getReportAuditId() + "");

		File sourceFile = new File(environment.getProperty("FILESERVER_RPTPATH"), fileName);
		if (!sourceFile.exists()) {
			String msg = "Report " + reportName + " cannot be found on the server. " + "Please be sure it has been compiled and placed on the server.";
			throw new FileNotFoundException(msg);
		}

		logger.info("Report Generation started for " + reportName);
		Connection con = null;
		InputStream is = null;
		try {
			ReportEvent fileRead = new ReportEvent("'" + reportName + "' file load and build to JasperReport - JRLoader.loadObject(" + fileName + ")");
			jasperEvents.add(fileRead);
			is = new FileInputStream(environment.getProperty("FILESERVER_RPTPATH") + fileName);
			JasperReport jasperReport = (JasperReport) JRLoader.loadObject(is);
			fileRead.setEndTime();

			ReportEvent paramFill = new ReportEvent("'" + reportName + "' read and build params");
			jasperEvents.add(paramFill);
			JRParameter[] inputParams = jasperReport.getParameters();
			Map<String, Object> fillParams = new HashMap<String, Object>();
			
			logger.info("inputParams : " + inputParams.length);
			for (JRParameter param : inputParams) {
				if (param.isSystemDefined()) {
					continue;
				}
				String value = parameters.get(param.getName());
				if (value == null) {
					fillParams.put(param.getName(), null);
					continue;
				} else if (param.getValueClass().equals(String.class)) {
					fillParams.put(param.getName(), value);
				} else {
					fillParams.put(param.getName(), ReportUtil.typeParameter(param.getValueClass(), param.getName(), value));
				}
			}

			logger.info("Jasper started for " + reportName);
			
			fillParams.put("SUBREPORT_DIR", environment.getProperty("FILESERVER_RPTPATH"));
			
			fillParams.put(JRParameter.REPORT_VIRTUALIZER, new JRFileVirtualizer(100, environment.getProperty("FILESERVER_TMPPATH")));
			paramFill.setEndTime();

			ReportEvent fillReport = new ReportEvent("'" + reportName + "' run SQL query and fill report to file.");
			jasperEvents.add(fillReport);

			Context context = new InitialContext();
			DataSource dataSource = null;
			if (isAutomated) {
				dataSource = (DataSource) context.lookup("java:comp/env/jdbc/capspayAdmin");
			} else {
				dataSource = (DataSource) context.lookup("java:comp/env/jdbc/capspayReport");
			}
			con = dataSource.getConnection();

			String printFile = uniqFilename + ".jprint";
			try {
				JasperFillManager.fillReportToFile(sourceFile.getAbsolutePath(), environment.getProperty("FILESERVER_TMPPATH") + printFile, fillParams, con);
			} catch (Exception e) {
				String msg = e.toString() + " during JasperFillManager.fillReportToFile() for report " + report.getReportName() + " in idReportGroup " + report.getReportGroupId();
				logger.error("************************* JASPER FILL MANAGER ERROR !!! ****************************");
				logger.error(msg);
				e.printStackTrace();
				throw new RuntimeException(msg);
			}

			fillReport.setEndTime();
			
			logger.info("Jasper completed for " + reportName);

			Map<String, String> buildParams = new HashMap<String, String>();
			buildParams.putAll(parameters);
			auditRowDto = AuditReportUtil.buildParametersToAuditRow(buildParams);

			// Parameters used to update the database when the jprint
			// intermediate is deleted
			Map<String, String> deleteParams = new HashMap<String, String>();
			deleteParams.put("userId", parameters.get("pUserId"));
			deleteParams.put("reportAuditId", auditRowDto.getReportAuditId() + "");

			// ****Do the PDF
			// Log the new PDF file
			auditRowDto.setFileExt("pdf");
			auditRowDto.setUserViewable(userViewable);
			auditRowDto.setReportAuditId(null);
			// auditRowDto = gtnCalculationService.saveReportAuditRow(auditRowDto);

			ReportEvent startPdf = new ReportEvent("'" + reportName + "' Build JasperPDF Start");
			jasperEvents.add(startPdf);
			String inputFilename = auditRowDto.getFileName() + ".jprint";
			File pdfFile = new File(environment.getProperty("FILESERVER_OUTPATH"), auditRowDto.getFileName() + ".pdf");
			File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"), inputFilename);
			JasperExportManager.exportReportToPdfFile(jprintFile.getAbsolutePath(), pdfFile.getAbsolutePath());
			startPdf.setEndTime();

			// Delete the intermediate .jprint
			FileUtils.deleteQuietly(jprintFile);
			submitReportDao.removeAuditRowById(deleteParams);

			// Log the new PDF file
			auditRowDto.setCreatedOn(startPdf.getEndTime().toDate());
			auditRowDto.setBuildElapTime(new Time(startPdf.elapsedMilliSeconds()));

			logger.info("Report Generation completed for " + reportName);
			// auditRowDto = gtnCalculationService.saveReportAuditRow(auditRowDto);
		} catch (Exception e) {
			throw new RuntimeException(e);
		} finally {

			try {
				if (con != null && !con.isClosed()) {
					con.close();
				}
			} catch (Exception e) {
				logger.error(e.getMessage());
				logger.error(ExceptionUtils.getStackTrace(e));
				e.printStackTrace();
			}

			buildStart.setEndTime();
			auditRowDto.setReportCompleteDatetime(jasperEvents.peekFirst().getEndTime().toDate());
			auditRowDto.setBuildElapTime(new Time(jasperEvents.peekFirst().elapsedMilliSeconds()));
			auditRowDto = gtnCalculationService.saveReportAuditRow(auditRowDto);

			IOUtils.closeQuietly(is);
			if (logger.isDebugEnabled()) {
				logger.debug("******************* BWReportAutomatedService.buildJasperPDF EVENTS");
				for (ReportEvent event : jasperEvents) {
					logger.debug(event.getEventDescription() + " elapsed time = " + event.elapsed());
				}
				logger.debug("******************* END BWReportAutomatedService.buildJasperPDF EVENTS");
			}
		}

		return uniqFilename + ".pdf";
	}
	
	@Override
	@Transactional(readOnly = true)
	public File pointZeroReport(int batchId, HttpServletResponse response) {
		logger.info("SubmitReportServiceImpl -> pointZeroReport");
		File pointZeroFile = null;
		try {
			String fileName = "pointzero_batch_" + batchId + ".csv";
			String filePath = environment.getProperty("FILESERVER_TMPPATH");
			pointZeroFile = new File(filePath, fileName);
			List<PointZeroDto> pointZeroDtoList = submitReportDao.getPointZeroData(batchId);
			if (pointZeroDtoList != null) {
				FileOutputStream outputStream = new FileOutputStream(pointZeroFile);
				for (PointZeroDto pointZeroDto : pointZeroDtoList) {
					String line = "\"" + pointZeroDto.getAicpCode() + "\",\"" + pointZeroDto.getEmployeeName() + "\",\"" + pointZeroDto.getPo() + "\",\"" + pointZeroDto.getPAndW() + "\"," + pointZeroDto.getOtBasedOnHrs() + "," + pointZeroDto.getNumDays() + "," + pointZeroDto.getDailyRate() + "," + pointZeroDto.getOt150Hrs() + "," + pointZeroDto.getOt200Hrs() + "," + pointZeroDto.getOt300Hrs() + "," + pointZeroDto.getMiscTax() + "," + pointZeroDto.getMiscNonTax() + "\n";
					outputStream.write(line.getBytes());
				}
				outputStream.close();
			}
		} catch (Exception e) {
			e.printStackTrace();
			logger.error(e.getLocalizedMessage());
		}
		return pointZeroFile;
	}

	private String getGroupFilename(String fileName, String invoiceGroupId, String cpjNum) {
		String grpFilename = FilenameUtils.getBaseName(fileName);
		grpFilename += "_" + ("edit_" + invoiceGroupId);
		if (cpjNum != null)
			grpFilename += "_cpjn_" + cpjNum;
		return grpFilename;
	}

	/************
	 * | UTILITY FUNCTIONS...
	 * 
	 * @param <T>
	 */
	@SuppressWarnings("unchecked")
	<K, V> Map<K, V> copyMap(Map<K, V> map) {
		try {
			Map<K, V> copy = (Map<K, V>) map.getClass().newInstance();
			for (K k : map.keySet()) {
				copy.put(k, map.get(k));
			}
			return copy;
		} catch (InstantiationException e) {
			logger.error(e.getLocalizedMessage(), e);
			e.printStackTrace();
		} catch (IllegalAccessException e) {
			logger.error(e.getLocalizedMessage(), e);
			e.printStackTrace();
		}
		return null;
	}

	public Integer getReportAuditIdByFuzzyName(Integer invoiceGroupId) {
		logger.info("SubmitReportServiceImpl -> getSubmitReportParams");
		String reportName =  ReportCollatedNameType.EDIT.name()+"_"+invoiceGroupId;
		String fuzzyName = "%"+reportName;
		return submitReportDao.getReportAuditIdByFuzzyName(fuzzyName);
		
	}

	@Override
	public Integer getBatchEntryAuditIdByFuzzyName(Long invoiceGroupId, String reportName) {
		logger.info("SubmitReportServiceImpl -> displayBatchEntryAuditReport");
		String fuzzyName =  reportName.contains("Client") ? "client_batch_entry_audit%" : "batch_entry_audit%";
		fuzzyName = fuzzyName +"_edit_"+invoiceGroupId;
		return submitReportDao.getBatchEntryAuditRowByFuzzyName(fuzzyName);
	}

	public Integer getCheckStubReportId (String reportCode) {
		logger.info("SubmitReportServiceImpl -> getCheckStubReportId");
		return submitReportDao.getCheckStubReportId(reportCode);
	}
	public GtnCalculationService getGtnCalculationService() {
		return gtnCalculationService;
	}

	public void setGtnCalculationService(GtnCalculationService gtnCalculationService) {
		this.gtnCalculationService = gtnCalculationService;
	}
}
