package com.capspay.service.reports.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.BufferedReader;
import java.io.BufferedWriter;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.FileWriter;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.io.StringReader;
import java.io.StringWriter;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.sql.CallableStatement;
import java.sql.Connection;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.Time;
import java.sql.Types;
import java.text.SimpleDateFormat;
import java.util.*;
import java.util.concurrent.Callable;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

import javax.mail.BodyPart;
import javax.mail.Multipart;
import javax.mail.internet.MimeBodyPart;
import javax.mail.internet.MimeMultipart;
import javax.naming.Context;
import javax.naming.InitialContext;
import javax.servlet.http.HttpServletResponse;
import javax.sql.DataSource;

import com.capspay.dto.reports.HotBudgetDto;
import com.capspay.model.client.Client;
import com.capspay.model.client.Project;
import com.capspay.model.reports.SubmitReportAudit;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.commons.beanutils.BeanUtils;
import org.apache.commons.beanutils.BeanUtilsBean;
import org.apache.commons.io.FileUtils;
import org.apache.commons.io.FilenameUtils;
import org.apache.commons.io.IOUtils;
import org.apache.commons.lang3.StringEscapeUtils;
import org.apache.commons.lang3.StringUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.apache.ibatis.mapping.ParameterMap;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.CellStyle;
import org.apache.poi.ss.usermodel.DataFormat;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFSheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.joda.time.DateTime;
import org.joda.time.LocalDate;
import org.joda.time.LocalDateTime;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dao.eor.PreInvoiceAuditDao;
import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dao.system.ScheduleErrorLogDao;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.eor.InvoiceGroupDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.FileAttachmentDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.dto.projects.ReportGroupAutomationDetailDto;
import com.capspay.dto.reports.ParamsComboDto;
import com.capspay.dto.reports.PointZeroDto;
import com.capspay.dto.reports.ReportAuditDto;
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.dto.reports.SubmitReportAuditDto;
import com.capspay.model.gtn.Invoice;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.gtn.GtnCalculationService;
import com.capspay.service.reports.SagEcFileService;
import com.capspay.service.reports.SubmitReportService;
import com.capspay.service.eor.InvoiceService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;
import com.capspay.utils.EmailService;
import com.capspay.utils.GtnConstants;
import com.capspay.utils.InvoiceGroupStatusEnum;
import com.capspay.utils.ProcessTypeEnum;
import com.capspay.utils.ReportCollatedNameType;
import com.capspay.utils.reports.AuditReportUtil;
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
import com.lowagie.text.Document;
import com.lowagie.text.DocumentException;
import com.lowagie.text.pdf.PdfCopy;
import com.lowagie.text.pdf.PdfDictionary;
import com.lowagie.text.pdf.PdfName;
import com.lowagie.text.pdf.PdfNumber;
import com.lowagie.text.pdf.PdfReader;
import com.lowagie.text.pdf.PdfString;

import net.sf.jasperreports.engine.JRException;
import net.sf.jasperreports.engine.JRParameter;
import net.sf.jasperreports.engine.JasperExportManager;
import net.sf.jasperreports.engine.JasperFillManager;
import net.sf.jasperreports.engine.JasperPrint;
import net.sf.jasperreports.engine.JasperReport;
import net.sf.jasperreports.engine.export.JRCsvExporter;
import net.sf.jasperreports.engine.export.JRPdfExporter;
import net.sf.jasperreports.engine.export.JRXlsExporter;
import net.sf.jasperreports.engine.export.ooxml.JRDocxExporter;
import net.sf.jasperreports.engine.fill.JRFileVirtualizer;
import net.sf.jasperreports.engine.util.JRLoader;
import net.sf.jasperreports.export.SimpleCsvReportConfiguration;
import net.sf.jasperreports.export.SimpleExporterInput;
import net.sf.jasperreports.export.SimpleOutputStreamExporterOutput;
import net.sf.jasperreports.export.SimpleWriterExporterOutput;
import net.sf.jasperreports.export.SimpleXlsReportConfiguration;
import net.sf.jasperreports.export.WriterExporterOutput;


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
	InvoiceService invoiceService;
	
	@Autowired
	EorDao eorDao;
	
	@Autowired
	GtnCalculationService gtnCalculationService;
	
	@Autowired
	SagEcFileService sagEcFileService;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	PreInvoiceAuditDao preInvoiceAuditDao;
	
	@Autowired
	ProjectDao projectDao;
	
	@Autowired
	ScheduleErrorLogDao scheduleErrorLogDao;
	
	@Autowired
	CommonDao commonDao;

	@Autowired
	@Qualifier("reportExecutor")
	private ExecutorService executorService;

	private static Pattern trailingSpaces = Pattern.compile("\\s+,");
	private  static String crystalSchema;
	@Override
	public List<ReportComboDto> getSubmitReportComboList() throws Exception {
		logger.info("SubmitReportServiceImpl -> getSubmitReportComboList");
		try {
			List<ReportComboDto> reportComboList = new ArrayList<ReportComboDto>();
			reportComboList = this.submitReportDao.getSubmitReportComboList();
			return reportComboList;
		} catch (BeansException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return reportParamDtoList;
	}

	@Override
	public List<ParamsComboDto> populateReportParamCombo(String sourceTable, String sourceDisplayValue, String sourceReportValue, String reportCode, String filter, String searchValue, String parameterId, Integer eorId) throws Exception {
		logger.info("SubmitReportServiceImpl -> populateReportParamCombo");
		List<ParamsComboDto> paramsComboDtoList = new ArrayList<ParamsComboDto>();
		try {
			paramsComboDtoList = this.submitReportDao.populateReportParamCombo(sourceTable, sourceDisplayValue, sourceReportValue, reportCode, filter, searchValue, parameterId, eorId);
		} catch (BeansException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public List<ParamsComboDto> populateReportParam(Integer reportId, String searchValue, Integer parameterId, Integer eorId) throws Exception {
		List<ParamsComboDto> paramsComboDtoList = new ArrayList<ParamsComboDto>();
		try {
			paramsComboDtoList = this.submitReportDao.populateReportParam(reportId, searchValue, parameterId, eorId);
		} catch (BeansException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return paramsComboDtoList;
	}

	public Collection<ReportComboDto> getChildReportsRecursively(int reportId, Map<String, String> parameters) {
		Deque<ReportComboDto> reports = new ArrayDeque<ReportComboDto>();
		try {
			while (true) {
				ReportComboDto clientDiskReport = null;
				ReportComboDto childReport = (ReportComboDto) this.submitReportDao.getChildReportById(reportId);
				String invoiceNumber = parameters.get("pInvoice_from");
				if (childReport != null) {
					if (childReport.getIsGenericDiskExport() == 1) {
						String eorId = parameters.get("peor");
						if (invoiceNumber != null) {
							clientDiskReport = this.submitReportDao.getClientDiskReport(invoiceNumber, eorId);
						}
					}
					if (clientDiskReport != null) {
						clientDiskReport.setChild(true);
						clientDiskReport.setDiskExport(true);
						clientDiskReport.setIsGenericDiskExport(0);
						reports.add(clientDiskReport);
						reportId = clientDiskReport.getReportId();
					} else {
						if(!"Cost code Export Luancher".equalsIgnoreCase(childReport.getReportName()) && !"".equalsIgnoreCase(CommonUtil.nullCheck(invoiceNumber)) && !"TJ_COST_CODE_EXPORT_LAUNCHER".equalsIgnoreCase(childReport.getReportCode())) {
							childReport.setChild(true);
							reports.add(childReport);

						}
						reportId = childReport.getReportId();
					}
				} else {
					break;
				}
			}
		} catch (Exception ex) {
			logger.info(ex.getLocalizedMessage());
			logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
		}

		return reports;
	}

	@Override
	public <T> T executorWithTimeout(Callable<T> task, String method) {

		Future<T> future = executorService.submit(task);
		Map<String, String> results = new HashMap<String, String>();
		try {
			return future.get(25, TimeUnit.MINUTES);

		} catch (TimeoutException e) {
			future.cancel(true);
			commonDao.saveAPILog("executorWithTimeout", "TimeoutException" ,"TimeoutException : " +ExceptionUtils.getStackTrace(e), null );
			logger.error("Report timeout after 25 mins: {}", method, e);
			results.put("ERROR", "Report timeout after 25 mins");
			return (T) results;

		} catch (ExecutionException e) {
			Throwable cause = e.getCause();
			commonDao.saveAPILog("executorWithTimeout", "ExecutionException" ,"ExecutionException : " +ExceptionUtils.getStackTrace(cause), null );
			logger.error("Report execution failed", method, cause);
			results.put("ERROR", "Report execution failed");
			return (T) results;

		} catch (InterruptedException e) {
			Thread.currentThread().interrupt();

			String errorMessage = String.format(
					"InterruptedException | method=%s | thread=%s | message=%s",
					method,
					Thread.currentThread().getName(),
					e.getMessage()
			);

			commonDao.saveAPILog(
					"executorWithTimeout",
					"InterruptedException",
					errorMessage + " | stackTrace=" + ExceptionUtils.getStackTrace(e),
					null);

			logger.error("Thread interrupted: method={} thread={}",
					method,
					Thread.currentThread().getName(), e);
			results.put("ERROR", "Thread interrupted");
			return (T) results;
		}
	}

	private void checkInterrupted(String method, Map<String, String> params) throws InterruptedException {
		if (Thread.currentThread().isInterrupted()) {

			String reportName = params != null ? params.get("reportName") : null;
			String reportId = params != null ? params.get("reportId") : null;

			String message = String.format(
					"Thread interrupted | method=%s | thread=%s | reportId=%s | reportName=%s",
					method,
					Thread.currentThread().getName(),
					reportId,
					reportName
			);

			throw new InterruptedException(message);
		}
	}
	 	@Override
		@Transactional (propagation = Propagation.NOT_SUPPORTED)
		public Map<String, String> buildReport(Map<String, String> parameters) throws Exception {
		boolean isAutomated = false;
		if(parameters.get("isAutomated")!=null && "true".equalsIgnoreCase(parameters.get("isAutomated"))) {
			isAutomated = true;
		}
		checkInterrupted("buildReport-start", parameters);
		logger.debug("*********\n\t Received request for report '" + parameters.get("reportName") + "'");

		Map<String, String> results = new HashMap<String, String>();

		ReportComboDto mainReport = getReportById(Integer.parseInt(parameters.get("reportId")));
		if (mainReport == null) {
			results.put("ERROR", "Report not found.");
			return results;
		} else if (mainReport.getReportCode().equals("TJ_INVPACKET")) {
			//#9586 Invoice Packet report generation for submit report
			PreInvoiceAuditDto auditDto = new PreInvoiceAuditDto();
			auditDto.setIsSubmitReport(1);
            auditDto.setReportId(mainReport.getReportId().longValue());
			if (parameters.get("pInvoice_Group") != null) {
				auditDto.setInvoiceGroupId(Long.parseLong(parameters.get("pInvoice_Group").trim()));
			}
			if (parameters.get("pInvoice_from") != null) {
				auditDto.setInvoiceNumber(Long.parseLong(parameters.get("pInvoice_from").trim()));
			}
			if (parameters.get("pReport_Group") != null) {
				auditDto.setReportGroupId(Integer.parseInt(parameters.get("pReport_Group")));
			}
			auditDto.setUserId(parameters.get("pUserId"));
			auditDto = this.generateReports(auditDto, isAutomated);
			if (auditDto.getErrorMessage() != null && !auditDto.getErrorMessage().isEmpty()) {
				results.put("ERROR", auditDto.getErrorMessage());
				return results;
			}
			results.put("reportAuditId", auditDto.getReportAuditId().toString());
			results.put("userId", auditDto.getUserId());
			results.put("reportSubmitType", parameters.get("reportSubmitType"));
			return results;
		}
		if(parameters.get("p_Batch")!=null) {
			parameters.put("Batch_Id",parameters.get("p_Batch"));
		}
		// EorExport directory -
		String exportDirectory = parameters.get("eorExportDir");
		if (exportDirectory == null || exportDirectory.isEmpty()) {
			exportDirectory = environment.getProperty("FILESERVER_OUTPATH"); // "/var/tmp";
		}
		//Removed in #11512 ticket
		/*Path p = Paths.get(exportDirectory);
		exportDirectory =  p.getFileName().toString();*/
		File eorExportDirectory = new File(exportDirectory);
		parameters.remove("eorExportDir");

		// Default fileExt is PDF
		if (parameters.get("pRptFmt") == null ) {
			parameters.put("reportFormat", "PDF");
			parameters.put("pRptFmt", "PDF");
		} else {
			parameters.put("reportFormat", parameters.get("pRptFmt"));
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

			File baseDir = null;
			boolean useOutPath = false;
			String exportDir = report.getExportDirectory();
			String userName = parametersCopy.get("userName");

			// Validate the directory inputs to avoid unwanted paths
			if (StringUtils.isNotBlank(exportDir) && !CommonUtil.isValidDirectory(exportDir)) {
				results.put("ERROR", "Invalid directory name detected in exportDirectory. Possible path traversal attempt.");
				return results;
			}
			if (StringUtils.isNotBlank(userName) && !CommonUtil.isValidDirectory(userName)) {
				results.put("ERROR", "Invalid directory name detected in userName. Possible path traversal attempt.");
				return results;
			}

			if (report.isChild()) {
				if (StringUtils.isNotBlank(exportDir)) {
					baseDir = new File(eorExportDirectory.getCanonicalPath(), exportDir);
				}
				else {
					baseDir = new File(eorExportDirectory.getCanonicalPath(), userName);
				}
			} else if (StringUtils.isNotBlank(exportDir)) {
				baseDir = new File(eorExportDirectory.getCanonicalPath(), exportDir);
			} else {
				baseDir = new File(environment.getProperty("FILESERVER_OUTPATH"));
				useOutPath = true;
			}

			// Normalize path and ensure it’s within the allowed directory
			String canonicalBaseDirPath = baseDir.getCanonicalPath();
			String canonicalEorExportDirectory = new File(String.valueOf(eorExportDirectory)).getCanonicalPath();

			// Path traversal check: Ensure the directory is inside the allowed base path
			if (!canonicalBaseDirPath.startsWith(canonicalEorExportDirectory)) {
				results.put("ERROR", "Path traversal attempt detected. The requested Export directory is outside the allowed base directory.");
				return results;
			}

			// Run makeDir to be sure it is there
			try {
				if (!baseDir.exists() && !baseDir.mkdirs()) {
					results.put("ERROR", "The directory '" + baseDir.getPath() + "' could not be created!");
					return results;
				}
			} catch (Exception e) {
				logger.error(e.getLocalizedMessage(), e);
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				results.put("ERROR", "An Error occurred while creating the directory '" + baseDir.getPath() + "' could not be created!" + "<br/><br/>" + e.toString());
				return results;
			}

			Map<String, String> reportResults;
			
			if (report.getReportName().equals("Union Report - DGA") && !parameters.get("pRptFmt").equals("CSV")) {	
			   report.setStoreProcedureName(null);
			}
			
			if (report.getReportName().equals("SAG PPHP Report - XML") &&  parameters.get("pRptFmt").equals("XML")) { // TODO : change it
				reportResults = buildSagXmlFile(parametersCopy, report, baseDir, exportDirectory, true);
			} 
			else if (report.getReportName().equals("SAG PPHP Report - XML") && parameters.get("pRptFmt").equals("CSV") && StringUtils.isNotBlank(report.getStoreProcedureName())) {
				reportResults = buildStoredProcedureReport(parametersCopy, report, baseDir, exportDirectory, useOutPath);
			}else if (report.getReportName().equals("Union Report - DGA") && parameters.get("pRptFmt").equals("CSV") && StringUtils.isNotBlank(report.getStoreProcedureName())) {
				reportResults = buildStoredProcedureReport(parametersCopy, report, baseDir, exportDirectory, useOutPath);
			}else if (report.getReportName().equals("Hot Budget Export Report") && parameters.get("pRptFmt").equalsIgnoreCase("CSV") && StringUtils.isNotBlank(report.getStoreProcedureName())) {
				reportResults = buildStoredProcedureReport(parametersCopy, report, baseDir, exportDirectory, useOutPath);
				parameters.put("reportName",reportResults.get("reportName"));
			}else if (StringUtils.isNotBlank(report.getStoreProcedureName())) {
				reportResults = buildStoredProcedureReport(parametersCopy, report, baseDir, exportDirectory, useOutPath);
			} else if (report.getIsCrystal()  == 1) {
				reportResults = buildCrystalReport(parametersCopy, report, baseDir, useOutPath);
			} else {
				reportResults = buildJasperReport(parametersCopy, report, baseDir, useOutPath, false);
			}

            if (reportResults != null && reportResults.containsKey("DUPLICATE")) {
                return reportResults;
            }
			// Only the main results are returned except if there has been an error
			if (!report.isChild() && useOutPath) {
				results.putAll(reportResults);
			} else if (reportResults.containsKey("ERROR")) {
				if (results.containsKey("CHILD_REPORT_ERROR")) {
					results.put("CHILD_REPORT_ERROR", results.get("ERROR") + "<br/><br/>" + reportResults.get("ERROR"));
				} else {
					results.put("CHILD_REPORT_ERROR", reportResults.get("ERROR"));
				}
			}

			if (!report.isChild() && !useOutPath) { 
				// export the primary file again, to OUTPATH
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
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
					results.put("ERROR", "An Error occurred while creating the directory '" + baseDir.getPath() + "' could not be created!" + "<br/><br/>" + e.toString());
					return results;
				}

				Map<String, String> outPathReportResults;
				
				if (report.getReportName().equals("SAG PPHP Report - XML")) { // TODO : change it
					outPathReportResults = buildSagXmlFile(parametersCopy, report, baseDir, exportDirectory, useOutPath);
				} else if (StringUtils.isNotBlank(report.getStoreProcedureName())) {
					outPathReportResults = buildStoredProcedureReport(parametersCopy, report, baseDir, exportDirectory, useOutPath);
				} else if (report.getIsCrystal() == 1) {
					outPathReportResults = buildCrystalReport(parametersCopy, report, baseDir, useOutPath);
				} else {
					outPathReportResults = buildJasperReport(parametersCopy, report, baseDir, useOutPath, false);
				}
				results.putAll(outPathReportResults);
			}

		}
		results.put("reportSubmitType", parameters.get("reportSubmitType"));
		results.put("reportName", parameters.get("reportName"));
		checkInterrupted("buildReport-end", parameters);
		return results;
	}

	@Override
	@Transactional (propagation = Propagation.NOT_SUPPORTED)
	public Map<String, String> buildReportForFMS(Map<String, String> parameters) throws Exception {
		logger.debug("*********buildReportForFMS '" + parameters.get("reportName") + "'");

		Map<String, String> results = new HashMap<String, String>();

		ReportComboDto mainReport = getReportById(Integer.parseInt(parameters.get("reportId")));
		if (mainReport == null) {
			results.put("ERROR", "Report not found.");
			return results;
		}

		// EorExport directory -
		String exportDirectory = parameters.get("eorExportDir");
		if (exportDirectory == null || exportDirectory.isEmpty()) {
			exportDirectory = environment.getProperty("FILESERVER_OUTPATH"); // "/var/tmp";
		}
		File eorExportDirectory = new File(exportDirectory);
		parameters.remove("eorExportDir");

		// Default fileExt is PDF
		if (parameters.get("pRptFmt") == null ) {
			parameters.put("reportFormat", "PDF");
			parameters.put("pRptFmt", "PDF");
		} else {
			parameters.put("reportFormat", parameters.get("pRptFmt"));
		}

		// Create a list of reports to run
		Deque<ReportComboDto> reports = new ArrayDeque<ReportComboDto>();
		reports.add(mainReport);
		// Add to this any child reports
		reports.addAll(getChildReportsRecursively(mainReport.getReportId(), parameters));

		for (ReportComboDto report : reports) {
			
			report.setResultFileName(parameters.get("pCheckNumber_from"));
			// Make a copy of the params so they can be reused.
			Map<String, String> parametersCopy = copyMap(parameters);

			// Determine report format
			if (report.getReportFormats().indexOf(parametersCopy.get("reportFormat")) == -1) {
				String[] formats = report.getReportFormats().split(",");
				parametersCopy.put("reportFormat", formats[0]);
			}

			File baseDir = null;
			boolean useOutPath = false;

			String exportDir = report.getExportDirectory();
			String userName = parametersCopy.get("userName");

			// Validate the directory inputs to avoid unwanted paths
			if (StringUtils.isNotBlank(exportDir) && !CommonUtil.isValidDirectory(exportDir)) {
				results.put("ERROR", "Invalid directory name detected in exportDirectory. Possible path traversal attempt.");
				return results;
			}
			if (StringUtils.isNotBlank(userName) && !CommonUtil.isValidDirectory(userName)) {
				results.put("ERROR", "Invalid directory name detected in userName. Possible path traversal attempt.");
				return results;
			}

			if (report.isChild()) {
				if (StringUtils.isNotBlank(exportDir)) {
					baseDir = new File(eorExportDirectory, exportDir);
				}
				else {
					baseDir = new File(eorExportDirectory, userName);
				}
			} else if (StringUtils.isNotBlank(exportDir)) {
				baseDir = new File(eorExportDirectory, exportDir);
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
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				results.put("ERROR", "An Error occurred while creating the directory '" + baseDir.getPath() + "' could not be created!" + "<br/><br/>" + e.toString());
				return results;
			}

			Map<String, String> reportResults;
			
			if (report.getReportName().equals("SAG PPHP Report - XML") &&  parameters.get("pRptFmt").equals("XML")) { // TODO : change it
				reportResults = buildSagXmlFile(parametersCopy, report, baseDir, exportDirectory, true);
			} 
			else if (report.getReportName().equals("SAG PPHP Report - XML") && parameters.get("pRptFmt").equals("CSV") && StringUtils.isNotBlank(report.getStoreProcedureName())) {
				reportResults = buildStoredProcedureReport(parametersCopy, report, baseDir, exportDirectory, useOutPath);
			} else if (StringUtils.isNotBlank(report.getStoreProcedureName())) {
				reportResults = buildStoredProcedureReport(parametersCopy, report, baseDir, exportDirectory, useOutPath);
			} else if (report.getIsCrystal()  == 1) {
				reportResults = buildCrystalReport(parametersCopy, report, baseDir, useOutPath);
			} else {
				reportResults = buildJasperReport(parametersCopy, report, baseDir, useOutPath, true);
			}

			// Only the main results are returned except if there has been an error
			if (!report.isChild() && useOutPath) {
				results.putAll(reportResults);
			} else if (reportResults.containsKey("ERROR")) {
				if (results.containsKey("CHILD_REPORT_ERROR")) {
					results.put("CHILD_REPORT_ERROR", results.get("ERROR") + "<br/><br/>" + reportResults.get("ERROR"));
				} else {
					results.put("CHILD_REPORT_ERROR", reportResults.get("ERROR"));
				}
			}

			if (!report.isChild() && !useOutPath) { 
				// export the primary file again, to OUTPATH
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
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
					results.put("ERROR", "An Error occurred while creating the directory '" + baseDir.getPath() + "' could not be created!" + "<br/><br/>" + e.toString());
					return results;
				}

				Map<String, String> outPathReportResults;
				
				if (report.getReportName().equals("SAG PPHP Report - XML")) { // TODO : change it
					outPathReportResults = buildSagXmlFile(parametersCopy, report, baseDir, exportDirectory, useOutPath);
				} else if (StringUtils.isNotBlank(report.getStoreProcedureName())) {
					outPathReportResults = buildStoredProcedureReport(parametersCopy, report, baseDir, exportDirectory, useOutPath);
				} else if (report.getIsCrystal() == 1) {
					outPathReportResults = buildCrystalReport(parametersCopy, report, baseDir, useOutPath);
				} else {
					outPathReportResults = buildJasperReport(parametersCopy, report, baseDir, useOutPath, true);
				}
				results.putAll(outPathReportResults);
			}

		}
		results.put("reportSubmitType", parameters.get("reportSubmitType"));
		return results;
	}

	// Validate directory name (sanitization)


	private Map<String, String> buildJasperReport(Map<String, String> parameters, ReportComboDto report, File baseDir, boolean useOutPath, boolean isScheduleFMS) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();

		String params="InvoiceGroupId: "+CommonUtil.nullCheck(parameters.get("pInvoiceGroup_from"))+" - CheckNumber: "+CommonUtil.nullCheck(parameters.get("pCheckNumber_from"));

		Map<String, String> results = new HashMap<String, String>();
		checkInterrupted("buildJasperReport-start", parameters);
		String fileName = report.getFileName(); // file system name xxxx.yyy
		String reportName = report.getReportName().replaceAll("[^\\d|^\\w]", "_");
		String uniqueFilename = ReportUtil.getUniqueFilename(reportName);
	
		if(parameters.containsKey("outputFileName")){
			uniqueFilename= parameters.get("outputFileName");			
		}
		if(isScheduleFMS) {
			uniqueFilename = report.getResultFileName().replaceAll("[^\\d|^\\w]", "_");
		}
		if(parameters.containsKey("isInvoicePushToFMS") && parameters.get("isInvoicePushToFMS").equals("true") ) {
			uniqueFilename = parameters.get("batchEntryFileName")== null? uniqueFilename: parameters.get("batchEntryFileName");
		}
		parameters.put("uniqFilename", uniqueFilename);
		parameters.put("fileExt", "jprint");
		parameters.put("pIsGtnProcess", "false");
		parameters.put("pIsGTN", "false");
		if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Static Pay Period")) {
			parameters.put("pReportId", "1");
		} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic -Semi-monthly")) {
			parameters.put("pReportId","2");
		} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly")) {
			parameters.put("pReportId","3");
		} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Mon-Sun)")) {
			parameters.put("pReportId","4");
		} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly2")) {
			parameters.put("pReportId","5");
		} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly (Sat-Fri)")) {
			parameters.put("pReportId","6");
		} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly (Thurs-Wed)")) {
			parameters.put("pReportId","7");
		} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly (Mon-Sun)")) {
			parameters.put("pReportId","8");
		} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Thurs-Wed)")) {
			parameters.put("pReportId","9");
		} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly2 (Mon-Sun)")) {
			parameters.put("pReportId","10");
		} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Sat-Fri)")) {
			parameters.put("pReportId","11");

		} else if (report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Tues-Mon)")) {
			parameters.put("pReportId","13");
		}
		commonDao.saveAPILog(methodName, "BuildReport","Generating the report for ID: "+parameters.get("pReportId") ,parameters.get("pUserId"));
		if(parameters.get("pCheckNumber_from")!=null) {
			commonDao.saveAPILog(methodName, "BuildReport","Generating the report for: "+parameters.get("pCheckNumber_from") ,parameters.get("pUserId"));
		}
		
		// Default fileExt is PDF
		String reportFormatParameter = parameters.remove("reportFormat");
		if (reportFormatParameter == null) {
			reportFormatParameter = "PDF";
		}
		parameters.put("reportName", reportName);// name of the report
													// "Invoice / Tax Wage Statement"
		commonDao.saveAPILog(methodName, "BuildReport","Generating the report for report name: "+parameters.get("reportName") ,parameters.get("pUserId"));
		
		// Insert initial row in the database
		SubmitReportAuditDto reportAudit = new SubmitReportAuditDto();
		ReportAuditDto auditRow = AuditReportUtil.buildInitialAuditRow(parameters);
        String existResult = submitReportDao.inprogressSubmitReportRequest(auditRow.getSecurityUserId(), auditRow.getReportId(), auditRow.getReportParams());
        if (existResult != null) {
            results.put("DUPLICATE", existResult);
            return results;
        }
		if (useOutPath && auditRow != null) {
			BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
			BeanUtils.copyProperties(reportAudit, auditRow);

			commonDao.saveAPILog(methodName,"SubmitReportServiceImpl -> buildJasperReport", ""+reportAudit , "");

			reportAudit = gtnCalculationService.saveSubmitReportAuditRow(reportAudit);
			logger.info("Report Audit Mergerd Sucessfully");
			try {
				auditRow.setReportAuditId(reportAudit.getReportAuditId());
			}catch(Exception e) {
				logger.info("Report Audit Id setting failed");
				if (auditRow != null && auditRow.getReportAuditId() != null) {
					auditRow.setException(ExceptionUtils.getStackTrace(e));
					auditRow.setError(true);
				}
				commonDao.saveAPILog(methodName,params, ""+"Report Audit Id setting failed" , "");
			}
			
		}
		logger.info("report get audit id"+auditRow.getReportAuditId());
		// Update params with the newly created id
		parameters.put("reportAuditId", auditRow.getReportAuditId() + EMPTY_STRING);

		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		ReportEvent buildStartEvent = new ReportEvent("'" + reportName + "' Build Start");
		reportEvents.add(buildStartEvent);
		fileName = fileName == null ? "" : fileName;
		File sourceFile = new File(environment.getProperty("FILESERVER_RPTPATH"), fileName);
		if (!sourceFile.exists()) {
			String message = "Report " + reportName + " cannot be found on the server in '" + environment.getProperty("FILESERVER_RPTPATH") + "' " + "Please be sure it has been compiled and placed on the server.";
			results.put("ERROR", message);
			return results;
		}
		logger.info("get report id by file name");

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
			logger.info("Jasper report: '" + reportName + "'");
			
			String paramValue1 = null;
			String paramName1 = null;
			
			for (JRParameter parameter : inputParameters) {
				
				if (parameter.isSystemDefined()) {
					continue;
				}
				String parameterValue = parameters.get(parameter.getName());
				if ((paramName1 == null || paramValue1 == null) && (parameter.getName().endsWith("_from") || parameter.getName().endsWith("_to")) && parameterValue != null && !parameter.getValueClass().equals(Date.class) 
						&& !parameter.getName().contains("Client") && !parameter.getName().contains("Project") && !parameter.getName().contains("CPJob")) {
					paramName1 = parameter.getName();
					paramValue1 = parameterValue;
				} 
				if (paramName1!= null && paramValue1 != null && (parameter.getName().endsWith("_from") || parameter.getName().endsWith("_to")) && StringUtils.isBlank(parameterValue) && !parameter.getValueClass().equals(Date.class)) {
					if (parameter.getName().endsWith("_from") && paramName1.substring(0, paramName1.length() - 3).equals(parameter.getName().substring(0, parameter.getName().length() - 5))
							|| paramName1!= null && paramValue1 != null && parameter.getName().endsWith("_to") && paramName1.substring(0, paramName1.length() - 5).equals(parameter.getName().substring(0, parameter.getName().length() - 3))) {
						parameterValue = paramValue1;
						paramValue1 = null;
						paramName1 = null;
					} 
				}
				if (parameterValue == null) {
					// fillParams.put(param.getName(),null);
					continue;
				} else if (parameter.getValueClass().equals(String.class)) {
					
					filledParametersMap.put(parameter.getName(), parameterValue);
					} else { 
					if (parameter.getValueClass().toString().contains("java.util.Date") && parameter.getValueClass().toString().length() < 23) {
						parameterValue = parameterValue + " 00:00:00.000";
					}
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
					if(report!=null && "Auto_Timecard_Review_Report".equalsIgnoreCase(report.getReportName())) {
						contextConnection = context.lookup("java:comp/env/jdbc/capspayReport" + dbConnectionNumber);
					} else if (report != null && "Wire Transaction Report".equalsIgnoreCase(report.getReportName())) {
						contextConnection = context.lookup("java:comp/env/jdbc/capspayReport" + dbConnectionNumber);
					} else {
						contextConnection = context.lookup("java:comp/env/jdbc/capspaySubmitReport" + dbConnectionNumber);
					}
				} catch (Exception e) {
					dbConnectionNumber = 0;
				}
			}
			if ((dbConnectionNumber == 0) || (contextConnection == null)) {
				if(report!=null && "Auto_Timecard_Review_Report".equalsIgnoreCase(report.getReportName())) {
					contextConnection = context.lookup("java:comp/env/jdbc/capspayReport");
				} else if (report != null && "Wire Transaction Report".equalsIgnoreCase(report.getReportName())) {
					contextConnection = context.lookup("java:comp/env/jdbc/capspayReport");
				} else {
					contextConnection = context.lookup("java:comp/env/jdbc/capspaySubmitReport");
				}				
			}

			DataSource dataSource = (DataSource) contextConnection;
			connection = dataSource.getConnection();
			connection.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
			connection.setReadOnly(true);
			//connection.setNetworkTimeout(executorService, ApplicationConstants.REPORT_TIMEOUT_MILLISECONDS); // JTDS driver won't support this

			String printFile = uniqueFilename + ".jprint";
			JasperFillManager.fillReportToFile(sourceFile.getAbsolutePath(), environment.getProperty("FILESERVER_TMPPATH") + printFile, filledParametersMap, connection);
			fillReportEvent.setEndTime();
			checkInterrupted("buildJasperReport-fillReport", parameters);
			// Export to XLS
			if (reportFormatParameter.equalsIgnoreCase("XLS")) {
				JasperPrint jPrintFile = (JasperPrint) JRLoader.loadObjectFromFile(environment.getProperty("FILESERVER_TMPPATH") + printFile);
				JRXlsExporter exporter = new JRXlsExporter();
				File fl = new File(environment.getProperty("FILESERVER_OUTPATH") + uniqueFilename + ".xls");
				exporter.setExporterInput(new SimpleExporterInput(jPrintFile));
				exporter.setExporterOutput(new SimpleOutputStreamExporterOutput(fl));
				SimpleXlsReportConfiguration  XlsReportConfiguration =  new SimpleXlsReportConfiguration();
				
//				XlsReportConfiguration.setOnePagePerSheet(false);
				XlsReportConfiguration.setDetectCellType(true);
				XlsReportConfiguration.setCollapseRowSpan(false);
				XlsReportConfiguration.setSheetNames( new String[] { reportName });
//				XlsReportConfiguration.setRemoveEmptySpaceBetweenColumns(true);
//				XlsReportConfiguration.setRemoveEmptySpaceBetweenRows(true);
				XlsReportConfiguration.setWhitePageBackground(false);
				XlsReportConfiguration.setDetectCellType(true);
				XlsReportConfiguration.setIgnoreCellBorder(false);
//				XlsReportConfiguration.setOffsetX(0);
				XlsReportConfiguration.setIgnorePageMargins(true);
				exporter.getJasperReportsContext().setProperty("net.sf.jasperreports.export.xls.ignore.graphics", "true");
				exporter.getJasperReportsContext().setProperty("net.sf.jasperreports.export.xls.remove.empty.space.between.columns", "true");
				exporter.getJasperReportsContext().setProperty("net.sf.jasperreports.export.xls.remove.empty.space.between.rows", "true");
				exporter.getJasperReportsContext().setProperty("net.sf.jasperreports.export.xls.white.page.background", "false");
				
				// Debug
//				 Map<String,String> props =
//				 exporter.getJasperReportsContext().getProperties();
//				 for(String propName : props.keySet()){
//				 logger.info(propName.toString()+" - "+props.get(propName).toString());
//				 }

				exporter.exportReport();

				parameters.put("fileExt", "xls");
				if (auditRow != null) {
					auditRow.setUserViewable(true);
					auditRow.setFileExt(parameters.get("fileExt"));
				}
			} else if (reportFormatParameter.equalsIgnoreCase("CSV")) {
				JasperPrint jPrintFile = (JasperPrint) JRLoader.loadObjectFromFile(environment.getProperty("FILESERVER_TMPPATH") + printFile);
				JRCsvExporter exporter = new JRCsvExporter();
				File fl = new File(environment.getProperty("FILESERVER_OUTPATH") + uniqueFilename + ".csv");
				
//				SimpleWriterExporterOutput we = new SimpleWriterExporterOutput(environment.getProperty("FILESERVER_OUTPATH") + uniqueFilename + ".csv");
				exporter.setExporterInput(new SimpleExporterInput(jPrintFile));
//				exporter.setExporterOutput(we);
				exporter.setExporterOutput(new SimpleWriterExporterOutput(fl));
				SimpleCsvReportConfiguration  CsvReportConfiguration =  new SimpleCsvReportConfiguration();
				
				//CsvReportConfiguration.setPageIndex(1);
				
				exporter.setConfiguration(CsvReportConfiguration);
				// Debug
//				 Map<String,String> props =
//				 exporter.getJasperReportsContext().getProperties();
//				 for(String propName : props.keySet()){
//				 logger.info(propName.toString()+" - "+props.get(propName).toString());
//				 }

				exporter.exportReport();
				logger.info("CSV creation time: {} ms", (System.currentTimeMillis() +"- start"));

				parameters.put("fileExt", "csv");
				if (auditRow != null) {
					auditRow.setUserViewable(true);
					auditRow.setFileExt(parameters.get("fileExt"));
				}
			} else if (reportFormatParameter.equalsIgnoreCase("DOCX")) {
				JasperPrint jPrintFile = (JasperPrint) JRLoader.loadObjectFromFile(environment.getProperty("FILESERVER_TMPPATH") + printFile);
				JRDocxExporter exporter = new JRDocxExporter();

				exporter.setExporterInput(new SimpleExporterInput(jPrintFile));
				exporter.setExporterOutput(new SimpleOutputStreamExporterOutput(environment.getProperty("FILESERVER_OUTPATH") + uniqueFilename + ".docx"));
				exporter.exportReport();

				parameters.put("fileExt", "docx");
				if (auditRow != null) {
					auditRow.setUserViewable(true);
					auditRow.setFileExt(parameters.get("fileExt"));
				}
			}else if (reportFormatParameter.equalsIgnoreCase("PDF")) {
				JasperPrint jPrintFile = (JasperPrint) JRLoader.loadObjectFromFile(environment.getProperty("FILESERVER_TMPPATH") + printFile);
				JRPdfExporter exporter = new JRPdfExporter();
				
				exporter.setExporterInput(new SimpleExporterInput(jPrintFile));
				exporter.setExporterOutput(new SimpleOutputStreamExporterOutput(environment.getProperty("FILESERVER_OUTPATH") + uniqueFilename + ".pdf"));
				exporter.exportReport();

				parameters.put("fileExt", "pdf");
				if (auditRow != null) {
					auditRow.setUserViewable(true);
					auditRow.setFileExt(parameters.get("fileExt"));
				}
			}else {
				// This is an intermediate file not visible to the user so
				// override the default setting
				if (auditRow != null) {
					auditRow.setUserViewable(false);
				}
			}
			checkInterrupted("buildJasperReport-exportReport", parameters);
			buildStartEvent.setEndTime();
			SubmitReportAuditDto SubmitReportAuditDto= new SubmitReportAuditDto();
			if (auditRow != null) {
				auditRow.setReportCompleteDatetime(reportEvents.peekFirst().getEndTime().toDate());
				Date reportStart = reportEvents.peekFirst().getStartTime().toDate();
				Date reportEnd = reportEvents.peekFirst().getEndTime().toDate();
				//calculate elapsed time
				long elapsedMilliSeconds = reportEnd.getTime() - reportStart.getTime();
				commonDao.saveAPILog(methodName, params ,"Calculated Elapsed elapsedMilliSeconds" +elapsedMilliSeconds,  null);
				Time elapsedTotalTime = new Time(elapsedMilliSeconds- TimeZone.getDefault().getRawOffset());
				commonDao.saveAPILog(methodName, params ,"Calculated Elapsed Time"+elapsedTotalTime,  null);
				auditRow.setBuildElapTime(elapsedTotalTime);



				if (useOutPath && auditRow.getReportAuditId() != null) {
					//this.gtnCalculationService.saveReportAuditRow(auditRow);
					BeanUtils.copyProperties(SubmitReportAuditDto, auditRow);
					reportAudit=gtnCalculationService.saveSubmitReportAuditRow(SubmitReportAuditDto);
				}

				// TODO: will need to handle user viewerable options.
				if(uniqueFilename!=null && uniqueFilename.contains("Automation_Ingestion_Report")) {
					results.put("reportAuditId", uniqueFilename + EMPTY_STRING);
				}else if(uniqueFilename!=null && uniqueFilename.contains("Auto_Timecard_Review_Report")) {
					results.put("reportAuditId", uniqueFilename + EMPTY_STRING);
				}else {
					results.put("reportAuditId", auditRow.getReportAuditId() + EMPTY_STRING);
				}
				
			}
			checkInterrupted("buildJasperReport-end", parameters);
			results.put("reportFormat", parameters.get("fileExt"));
		} catch (JRException e) {
		logger.error(e.getMessage());
		logger.error(ExceptionUtils.getStackTrace(e));
		commonDao.saveAPILog(methodName, params ,ExceptionUtils.getStackTrace(e),  null);
		buildStartEvent.setEndTime();
		logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		ReportEvent reportError = new ReportEvent("'" + reportName + "' BUILD ERROR", new DateTime(), new DateTime());
		reportEvents.add(reportError);
		if (auditRow != null && auditRow.getReportAuditId() != null) {
			auditRow.setException(ExceptionUtils.getStackTrace(e));
			auditRow.setError(true);
		}
		logger.error(e.toString(), e);
		results.put("ERROR", e.getMessage());
	} catch (Exception e) {

		logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		logger.error(e.getMessage());
		logger.error(ExceptionUtils.getStackTrace(e));
		commonDao.saveAPILog(methodName, params ,ExceptionUtils.getStackTrace(e),  null);
		buildStartEvent.setEndTime();
		ReportEvent reportError = new ReportEvent("'" + reportName + "' BUILD ERROR", new DateTime(), new DateTime());
		reportEvents.add(reportError);
		if (auditRow != null && auditRow.getReportAuditId() != null) {
			auditRow.setException(ExceptionUtils.getStackTrace(e));
			auditRow.setError(true);
		}
		logger.error(e.getLocalizedMessage());
		results.put("ERROR", e.getMessage());
	} finally {
		try {
			if (connection != null && !connection.isClosed()) {
				connection.close();
			}
			results.put("fileName", uniqueFilename);
		} catch (Exception e) {
			logger.error(e.getMessage());
			logger.error(ExceptionUtils.getStackTrace(e));
			if (auditRow != null && auditRow.getReportAuditId() != null) {
				auditRow.setException(ExceptionUtils.getStackTrace(e));
				auditRow.setError(true);
			}
			commonDao.saveAPILog(methodName, params ,ExceptionUtils.getStackTrace(e),  null);
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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
		reportAudit.setException(auditRow.getException());
		reportAudit.setError(auditRow.isError());
		reportAudit = gtnCalculationService.saveSubmitReportAuditRow(reportAudit);
		return results;

	}
	
	
	private Map<String, String> buildCrystalReport(Map<String, String> parameters, ReportComboDto report, File baseDir,
			boolean useOutPath) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String params="InvoiceGroupId: "+CommonUtil.nullCheck(parameters.get("pInvoiceGroup_from"))+" - CheckNumber: "+CommonUtil.nullCheck(parameters.get("pCheckNumber_from"));
		commonDao.saveAPILog(methodName, "Start", "Build Crystal Report Started for: " +report.getReportName() ,  null);
		Map<String, String> results = new HashMap<String, String>();

		BufferedInputStream bis = null;
		FileOutputStream fos = null;

		String fileName = report.getFileName(); // file system name xxxx.yyy
		String reportName = report.getReportName().replaceAll("[^\\d|^\\w]", "_");

		String uniqueFilename = ReportUtil.getUniqueFilename(reportName);
		parameters.put("uniqFilename", uniqueFilename);
		parameters.put("fileExt", "pdf");
		parameters.put("pIsGtnProcess", "false");
		parameters.put("pIsGTN", "false");
		
		Map<String, String> tempParams = new HashMap<String, String>();
		Iterator<String> paramIterator = parameters.keySet().iterator();
		
		while (paramIterator.hasNext()) {
			String key = paramIterator.next();
			tempParams.put(key.toUpperCase(), parameters.get(key));
				
		}

		// Default fileExt is PDF
		String reportFormatParameter = parameters.remove("reportFormat");
		if (reportFormatParameter == null) {
			reportFormatParameter = "PDF";
		}

		parameters.put("reportName", reportName);

		// Insert initial row in the database
		ReportAuditDto auditRow = AuditReportUtil.buildInitialAuditRow(parameters);
        String existResult = submitReportDao.inprogressSubmitReportRequest(auditRow.getSecurityUserId(), auditRow.getReportId(), auditRow.getReportParams());
        if (existResult != null) {
            results.put("DUPLICATE", existResult);
            return results;
        }
		auditRow.setFileExt(reportFormatParameter.toLowerCase());
		SubmitReportAuditDto reportAudit = new SubmitReportAuditDto();
		if (useOutPath && auditRow != null) {
			BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
			BeanUtils.copyProperties(reportAudit, auditRow);
			reportAudit = gtnCalculationService.saveSubmitReportAuditRow(reportAudit);
			auditRow.setReportAuditId(reportAudit.getReportAuditId());
		}
		// Update params with the newly created id
		parameters.put("reportAuditId", auditRow.getReportAuditId() + EMPTY_STRING);

		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		ReportEvent buildStartEvent = new ReportEvent("'" + reportName + "' Build Start");
		reportEvents.add(buildStartEvent);

		File sourceFile = new File(environment.getProperty("FILESERVER_RPTPATH"), fileName);
		if (!sourceFile.exists()) {
			String message = "Report " + reportName + " cannot be found on the server in '"
					+ environment.getProperty("FILESERVER_RPTPATH") + "' "
					+ "Please be sure it has been compiled and placed on the server.";
			results.put("ERROR", message);
			return results;
		}

		Connection connection = null;
		InputStream inputStream = null;
		ReportClientDocument reportClientDocument = null;
		try {
			ReportEvent fileReadEvent = new ReportEvent(
					"'" + reportName + "' file load and build to JasperReport - JRLoader.loadObject(" + fileName + ")");
			reportEvents.add(fileReadEvent);
			fileReadEvent.setEndTime();

			Context context = new InitialContext();

			int dbConnectionNumber = report.getIsDatabaseConnection();
			Object contextConnection = null;
			if (dbConnectionNumber > 0) {
				try {
					contextConnection = context.lookup("java:comp/env/jdbc/capspaySubmitReport" + dbConnectionNumber);
				} catch (Exception e) {
					dbConnectionNumber = 0;
					if (auditRow != null && auditRow.getReportAuditId() != null) {
						// BWAuditReport.persistAuditRowError(e.getMessage(), auditRow);
						auditRow.setException(ExceptionUtils.getStackTrace(e));
						auditRow.setError(true);
					}
				}
			}
			if ((dbConnectionNumber == 0) || (contextConnection == null)) {
				contextConnection = context.lookup("java:comp/env/jdbc/capspaySubmitReport");
			}

			DataSource dataSource = (DataSource) contextConnection;
			connection = dataSource.getConnection();
			connection.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
			connection.setReadOnly(true);
			//connection.setNetworkTimeout(executorService, ApplicationConstants.REPORT_TIMEOUT_MILLISECONDS); // JTDS driver won't support this
			String schema = connection.getMetaData().getURL();
			//commonDao.saveAPILog(methodName, "getAttributes", "Connecting to database schema: " +schema,  null);
			String databaseName = schema.substring(schema.indexOf("DatabaseName"),schema.length());
			commonDao.saveAPILog(methodName, "getAttributes", "Build Crystal Report with databaseName: " +databaseName,  null);
			try {
				databaseName=databaseName.substring(databaseName.indexOf("=")+1,databaseName.indexOf(";"));
			}catch (Exception e) {
				if (auditRow != null && auditRow.getReportAuditId() != null) {
					auditRow.setException(ExceptionUtils.getStackTrace(e));
					auditRow.setError(true);
				}
			}
			checkInterrupted("buildCrystalReport-getAttributes", parameters);
			//commonDao.saveAPILog(methodName, "getAttributes", "Build Crystal Report with Schema: " +schema+" databaseName: "+databaseName ,  null);
			reportClientDocument = new ReportClientDocument();
			reportClientDocument.setReportAppServer(ReportClientDocument.inprocConnectionString);
			reportClientDocument.open(sourceFile.getAbsolutePath(), OpenReportOptions._openAsReadOnly);

			DatabaseController databaseController = reportClientDocument.getDatabaseController();

			Tables tables = databaseController.getDatabase().getTables();

			for (int i = 0; i < tables.size(); i++) {
				ITable originalTable = tables.getTable(i);
				IConnectionInfo tInfo = originalTable.getConnectionInfo();

				originalTable.setName(originalTable.getName());

				originalTable.setAlias(originalTable.getAlias());
				
				PropertyBag nuBag = new PropertyBag();
				nuBag.put("JNDI Datasource Name", "capspaySubmitReport");
				nuBag.put("JNDI Initial Context", "java:/comp/env/jdbc");
				//nuBag.put("Connection String", schema);
				nuBag.put("Trusted_Connection", "b(true)");
				nuBag.put("Integrated Security", false);
				nuBag.put("URI", "net.sourceforge.jtds.jdbc.Driver");

				//nuBag.put("Connection URL", schema);
				nuBag.put("Database Class Name", "net.sourceforge.jtds.jdbc.Driver");
				nuBag.put("Use JDBC", "false");
				nuBag.put("Server Type", "JDBC (JNDI)");
				nuBag.put("Database DLL", "crdb_jdbc.dll");
				
				tInfo.setKind(ConnectionInfoKind.SQL);
				tInfo.setAttributes(nuBag);


				String qName = originalTable.getQualifiedName();
				qName = databaseName + qName.substring(qName.indexOf("."), qName.length());
				
				// replace dbp schema to .CapsPay. schema
				if (qName.contains(".dbo.")) {
					qName = qName.replace(".dbo.", ".CapsPay.");
				} else {
					qName = qName.substring(0, qName.indexOf(".")) + ".CapsPay" + qName.substring(qName.indexOf("."));
				}
				commonDao.saveAPILog(methodName, "getQualifier", "QualifierName: " +qName ,  null);
				originalTable.setQualifiedName(qName);
				
				originalTable.setConnectionInfo(tInfo);
				databaseController.setTableLocation(originalTable, tables.getTable(i));
			}

			checkInterrupted("buildCrystalReport-setConnectionInfo", parameters);

			String printFile = uniqueFilename + ".pdf";

			SubreportController subReportController = reportClientDocument.getSubreportController();
			IStrings subreportNames = subReportController.getSubreportNames();

			for (int j = 0; j < subreportNames.size(); j++) {
				String subreportName = subreportNames.get(j);
				ISubreportClientDocument subreport = subReportController.getSubreport(subreportName);

				DatabaseController subdatabaseController = subreport.getDatabaseController();
				Tables subtables = subdatabaseController.getDatabase().getTables();
				for (int i = 0; i < subtables.size(); i++) {
					ITable originalTable = subtables.getTable(i);
					IConnectionInfo tInfo = originalTable.getConnectionInfo();

					PropertyBag nuBag = new PropertyBag();
					nuBag.put("JNDI Datasource Name", "capspaySubmitReport");
					nuBag.put("JNDI Initial Context", "java:/comp/env/jdbc");
					nuBag.put("Database Name", schema);
					nuBag.put("Database", schema);
					nuBag.put("Trusted_Connection", "b(true)");
					nuBag.put("Database Class Name", "net.sourceforge.jtds.jdbc.Driver");
					nuBag.put("Server Type", "JDBC (JNDI)");
					nuBag.put("Database DLL", "crdb_jdbc.dll");

					
					tInfo.setAttributes(nuBag);
					originalTable.setConnectionInfo(tInfo);

					String qName = originalTable.getQualifiedName();
					qName = databaseName
							+ qName.substring(qName.indexOf("."), qName.length());
					if (qName.contains(".dbo.")) {
						qName = qName.replace(".dbo.", ".CapsPay.");
					} else {
						qName = qName.substring(0, qName.indexOf(".")) + ".CapsPay" + qName.substring(qName.indexOf("."));
					}
					commonDao.saveAPILog(methodName, "getQualifier", "QualifierName for subReport: " +qName ,  null);
					originalTable.setQualifiedName(qName);

					subdatabaseController.setTableLocation(subtables.getTable(i), originalTable);
				}
			}

			ReportEvent paramFill = new ReportEvent("'" + reportName + "' read and build params");
			reportEvents.add(paramFill);
			ITable table = reportClientDocument.getDatabase().getTables().get(0);
			ParameterFieldController parameterFieldController = reportClientDocument.getDataDefController()
					.getParameterFieldController();

			for (IParameterField param : ((IProcedure) table).getParameters()) {
				String pName = param.getName();
				// All params are String at the moment... no need to coerce.
				// log.debug("Crystal report: '"+rptName+"'");

				String val = "";
				if (pName.startsWith("@")) {
					val = tempParams.get(pName.substring(1).toUpperCase());
				} else {
					val = tempParams.get(pName.toUpperCase());
				}

				if (val != null) {
					val = val.equalsIgnoreCase("true") ? "1" : val.equalsIgnoreCase("false") ? "0" : val;
					logger.debug(val + ", -- " + pName);
				} else {
					val = null;
					logger.debug("null, -- " + pName);
				}
				/**
				 * NOTE: see xi4_rasjava_apiRef_en/index.html. If setting the
				 * value for a subreport then the first parameter is the name of
				 * the subreport.
				 */
				try {
					parameterFieldController.setCurrentValue("", pName, val);
				} catch (Exception e) {
					logger.error("CRYSTAL REPORT PARAMETER ERROR:");
					logger.error("\t Report: \t" + reportClientDocument.displayName());
					logger.error("\t Param Name: \t" + pName);
					logger.error("\t Param Value: \t" + val);
					logger.error("\t Param Type: \t" + param.getType());
					if (auditRow != null && auditRow.getReportAuditId() != null) {
						// BWAuditReport.persistAuditRowError(e.getMessage(), auditRow);
						auditRow.setException(ExceptionUtils.getStackTrace(e));
						auditRow.setError(true);
					}

					try {
						parameterFieldController.setCurrentValue("", pName, "");
					} catch (Exception ex) {
						try {
							parameterFieldController.setCurrentValue("", pName, " ");
						} catch (Exception exc) {
							logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
							if (auditRow != null && auditRow.getReportAuditId() != null) {
								auditRow.setException(ExceptionUtils.getStackTrace(e));
								auditRow.setError(true);
							}
						}
							
					}
					// throw new Exception(e);
				}
			}
			paramFill.setEndTime();

			ReportEvent buildPdf = new ReportEvent("'" + reportName + "' build image to memory");
			reportEvents.add(buildPdf);
			ReportExportFormat reportExportFormat = ReportExportFormat.PDF;// Default

			ExportOptions options = new ExportOptions();

			ExcelExportFormatOptions excelOptions = null;
			if (reportFormatParameter.equalsIgnoreCase("XLS")) {
				excelOptions = new ExcelExportFormatOptions();
				excelOptions.setBaseAreaType(AreaSectionKind.detail);
				excelOptions.setExportPageBreaks(true);
				excelOptions.setExportPageAreaPairType(ExportPageAreaPairKind.forEachPage);
				reportExportFormat = ReportExportFormat.MSExcel;
				printFile = uniqueFilename + ".xls";
				parameters.put("fileExt", "xls");
				auditRow.setFileExt("xls");
			} else if (reportFormatParameter.equalsIgnoreCase("CSV")) {
				reportExportFormat = ReportExportFormat.characterSeparatedValues;
				CharacterSeparatedValuesExportFormatOptions csvOptions = new CharacterSeparatedValuesExportFormatOptions();
				csvOptions.setSeparator(",");
				csvOptions.setDelimiter("\"");
				// csvOptions.setExportMode(ICharacterSeparatedValuesExportFormatOptions.ExportMode.legacyMode);
				csvOptions.setReportSectionsOption(ExportSectionsOption.exportIsolated);
				csvOptions.setGroupSectionsOption(ExportSectionsOption.exportIsolated);
				options.setFormatOptions(csvOptions);
				printFile = uniqueFilename + ".csv";
				parameters.put("fileExt", "csv");
				auditRow.setFileExt("csv");
			}

			options.setExportFormatType(reportExportFormat);

			bis = new BufferedInputStream(reportClientDocument.getPrintOutputController().export(options), 2048);
			reportClientDocument.close();
			buildPdf.setEndTime();

			ReportEvent outputPdf = new ReportEvent("'" + reportName + "' output image to file");
			reportEvents.add(outputPdf);
			fos = new FileOutputStream(new File(baseDir.getCanonicalPath(), printFile));
			byte[] bytes = new byte[1024];
			int bytesRead;
			while ((bytesRead = bis.read(bytes)) != -1) {
				fos.write(bytes, 0, bytesRead);
			}
			fos.flush();
			outputPdf.setEndTime();
			buildStartEvent.setEndTime();

			SubmitReportAuditDto SubmitReportAuditDto = new SubmitReportAuditDto();
			if (auditRow != null) {
				auditRow.setReportCompleteDatetime(reportEvents.peekFirst().getEndTime().toDate());

				Date reportStart = reportEvents.peekFirst().getStartTime().toDate();
				Date reportEnd = reportEvents.peekFirst().getEndTime().toDate();
				//calculate elapsed time
				long elapsedMilliSeconds = reportEnd.getTime() - reportStart.getTime();
				commonDao.saveAPILog(methodName, params ,"Calculated Elapsed MilliSeconds" +elapsedMilliSeconds,  null);
				Time elapsedTotalTime = new Time(elapsedMilliSeconds- TimeZone.getDefault().getRawOffset());
				commonDao.saveAPILog(methodName, params ,"Calculated Elapsed Time"+elapsedTotalTime,  null);
				auditRow.setBuildElapTime(elapsedTotalTime);

				if (useOutPath && auditRow.getReportAuditId() != null) {
					BeanUtils.copyProperties(SubmitReportAuditDto, auditRow);
					reportAudit=gtnCalculationService.saveSubmitReportAuditRow(SubmitReportAuditDto);
				}

				// TODO: will need to handle user viewerable options.
				results.put("reportAuditId", auditRow.getReportAuditId() + EMPTY_STRING);
			}
			checkInterrupted("buildCrystalReport-end", parameters);
			results.put("reportFormat", parameters.get("fileExt"));
		} catch (JRException e) {
			logger.error(e.getMessage());
			logger.error(ExceptionUtils.getStackTrace(e));
			buildStartEvent.setEndTime();
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			ReportEvent reportError = new ReportEvent("'" + reportName + "' BUILD ERROR", new DateTime(),
					new DateTime());
			reportEvents.add(reportError);
			if (auditRow != null && auditRow.getReportAuditId() != null) {
				auditRow.setException(ExceptionUtils.getStackTrace(e));
				auditRow.setError(true);
			}
			logger.error(e.toString(), e);
			results.put("ERROR", e.getMessage());
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getMessage());
			logger.error(ExceptionUtils.getStackTrace(e));
			buildStartEvent.setEndTime();
			ReportEvent reportError = new ReportEvent("'" + reportName + "' BUILD ERROR", new DateTime(),
					new DateTime());
			reportEvents.add(reportError);
			if (auditRow != null && auditRow.getReportAuditId() != null) {
				// BWAuditReport.persistAuditRowError(e.getMessage(), auditRow);
				auditRow.setException(ExceptionUtils.getStackTrace(e));
				auditRow.setError(true);
			}
			logger.error(e.getLocalizedMessage());
			results.put("ERROR", e.getMessage());
		} finally {
			if (reportClientDocument != null) {
				try {
					reportClientDocument.close();
				} catch (Exception e) {
					logger.error("Error closing report document", e);
				}
			}
			try {
				if (connection != null && !connection.isClosed()) {
					connection.close();
				}
			} catch (Exception e) {
				logger.error(e.getMessage());
				logger.error(ExceptionUtils.getStackTrace(e));
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				if (auditRow != null && auditRow.getReportAuditId() != null) {
					auditRow.setException(ExceptionUtils.getStackTrace(e));
					auditRow.setError(true);
				}
			}
			IOUtils.closeQuietly(inputStream);
			IOUtils.closeQuietly(fos);
			IOUtils.closeQuietly(bis);
			if (logger.isDebugEnabled()) {
				logger.debug("******************* BWJasperReport.buildReport EVENTS");
				for (ReportEvent event : reportEvents) {
					logger.debug(event.getEventDescription() + " elapsed time = " + event.elapsed());
				}
				logger.debug("******************* END BWJasperReport.buildReport EVENTS");
			}
		}
		reportAudit.setException(auditRow.getException());
		reportAudit.setError(auditRow.isError());
		reportAudit = gtnCalculationService.saveSubmitReportAuditRow(reportAudit);
		commonDao.saveAPILog(methodName, "End", "Build Crystal Report Completed for: "+report.getReportName() ,  null);
		return results;
	}
	

	public  Map<String,String> buildStoredProcedureReport(Map<String, String> paramsCopy, ReportComboDto report, File baseDir, String eorExportDir, boolean usingOutPath) throws Exception {
		//logger.info("SubmitReportServiceImpl -> buildStoredProcedureReport");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		Map<String, String> results = new HashMap<String, String>();
		String params="InvoiceGroupId: "+CommonUtil.nullCheck(paramsCopy.get("pInvoiceGroup_from"))+" - CheckNumber: "+CommonUtil.nullCheck(paramsCopy.get("pCheckNumber_from"));

		String rptName = report.getReportName().replaceAll("[^\\d|^\\w]", "_");
		commonDao.saveAPILog(methodName,"BuildStoredProcedureReport", "Generating Reports : "+rptName , report.getUserId());
		
		String invGrp = paramsCopy.get("pInvoiceGroup_from");
		if ("TJ_COST_CODE_EXPORT".equals(report.getReportCode()) && invGrp != null && !invGrp.isEmpty()) {
			rptName += "_IG" + invGrp;
		}
		paramsCopy.put("reportName", rptName);
		String reportName = report.getReportName().replaceAll("[^\\d|^\\w]", "_");

		String uniqueFilename = ReportUtil.getUniqueFilename(reportName);
		
		if (report.isDiskExport() == true || report.getReportCode().startsWith("TJ_COST_CODE_EXPORT")) {
			uniqueFilename = paramsCopy.get("pInvoice_from");
			if(report.getReportCode().contains("TELEMAX") && uniqueFilename != null && uniqueFilename.length() > 6) {
				uniqueFilename = "A"+uniqueFilename.substring(uniqueFilename.length()-6);
				logger.info("Unique file name for TELEMAX : "+uniqueFilename);
			}			
		} else if (report.getReportCode().startsWith("TJ_EQUIFAXWK")) {
			if (paramsCopy.get("peor").equalsIgnoreCase("1")) {
				uniqueFilename = "17679";
			} else {
				uniqueFilename = "17697";
			}
			uniqueFilename += "_" + paramsCopy.get("pInvoiceDate_to").replaceAll("-", "").replaceAll("/", "").replaceAll(",", "")
					+ "_prodin";
		}

		paramsCopy.put("uniqFilename", uniqueFilename);
		String reportFormat = paramsCopy.get("reportFormat"); 
		if (report.isDiskExport()) {
			String expF = report.getReportFormats();
			expF = expF.trim();
			if ((expF != null) && (expF.length() <= 4)) {
				paramsCopy.remove("preportFormat");
				paramsCopy.put("preportFormat", expF);
				reportFormat = expF;
			}
		}
			
		String fileExt = reportFormat.toLowerCase();

		paramsCopy.put("fileExt", fileExt);
		commonDao.saveAPILog(methodName,"BuildStoredProcedureReport", "Print uniqueFilename with format: "+uniqueFilename+"."+fileExt , report.getUserId());
		
		// Insert initial row in the database
		SubmitReportAuditDto reportAudit = new SubmitReportAuditDto();
		ReportAuditDto auditRow = AuditReportUtil.buildInitialAuditRow(paramsCopy);
        String existResult = submitReportDao.inprogressSubmitReportRequest(auditRow.getSecurityUserId(), auditRow.getReportId(), auditRow.getReportParams());
        if (existResult != null) {
            results.put("DUPLICATE", existResult);
            return results;
        }
		if (usingOutPath && auditRow != null) {
			BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
			BeanUtils.copyProperties(reportAudit, auditRow);
			reportAudit = gtnCalculationService.saveSubmitReportAuditRow(reportAudit);
			auditRow.setReportAuditId(reportAudit.getReportAuditId());
		}
		// Update params with the newly created id
		paramsCopy.put("reportAuditId", auditRow.getReportAuditId() + EMPTY_STRING);

		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		ReportEvent buildStart = new ReportEvent("'" + rptName + "' Build Start");
		reportEvents.add(buildStart);

		/******** Build the call *****/
		String storedProcedure = report.getStoreProcedureName();
		// Validate stored procedure name to prevent SQL injection
		if (storedProcedure == null || !storedProcedure.matches("^[a-zA-Z0-9_]+$")) {
			throw new IllegalArgumentException("Invalid stored procedure name: " + storedProcedure);
		}
		ReportEvent callSproc = new ReportEvent("'" + storedProcedure + "' CALL");
		reportEvents.add(callSproc);
		StringBuffer call = new StringBuffer();
/*		call.append("{call ").append("CapsPay." + storedProcedure).append("(");*/
		call.append("Exec ").append("CapsPay." + storedProcedure+" ");
		List<String> paramKeys = new ArrayList<String>();
		Iterator<String> keyItr = paramsCopy.keySet().iterator();
		String comma = "";
		if (report.isDiskExport() == true) {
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
				
/*				if (paramKey.equals("ppRptFmt")) {
					paramKey = "pRptFmt";
				}*/
				
			}
		}
		//call.append(")}");

		Connection con = null;
		CallableStatement cs = null;
		ResultSet rs =null;
		BufferedWriter bfw = null;
		try {
			Context context = new InitialContext();

			int dbConnectorNum = report.getIsDatabaseConnection();
			Object contextConn = null;
			
			/*if (usingOutPath) {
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
			} else {*/
				if (dbConnectorNum > 0) {
					try {
						contextConn = context.lookup("java:/comp/env/jdbc/capspaySubmitReport" + dbConnectorNum);
					} catch (Exception e) {
						dbConnectorNum = 0;
					}
				}
				if ((dbConnectorNum == 0) || (contextConn == null)) {
					contextConn = context.lookup("java:/comp/env/jdbc/capspaySubmitReport");
				}
			//}
			
			DataSource dataSource = (DataSource) contextConn;
			con = dataSource.getConnection();
			con.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
			con.setReadOnly(true);
			//con.setNetworkTimeout(executorService, ApplicationConstants.REPORT_TIMEOUT_MILLISECONDS); // JTDS driver won't support this
			String oldKey = null;
			String oldVal = null;

			cs = con.prepareCall(call.toString());
			//cs.setQueryTimeout(ApplicationConstants.REPORT_TIMEOUT_SECONDS); // JTDS driver won't support this
			String key, val;
			String callParms = "";
			for (int i = 0; i < paramKeys.size(); i++) {
				key = paramKeys.get(i);
				if ("pPrintParams".equals(key)) {
					val = "1";
				} else {
					val = paramsCopy.get(key);	
				}
				
				if (key.endsWith("_from") && oldKey == null && oldVal == null && !key.contains("Client") && !key.contains("Project")) {
					oldKey = key;
					oldVal = val;
				}
				if (key.endsWith("_to") && oldKey != null && oldVal != null && StringUtils.isBlank(val) && !key.getClass().equals(Date.class) && oldKey.substring(0, oldKey.length() - 5).equals(key.substring(0, key.length() - 3))) {
					val = oldVal;
					oldKey = null;
					oldVal = null;
				}
				callParms = callParms + key + "=" + val + " ";
				
				if (val == null || val.isEmpty()) {
					cs.setNull(i + 1, Types.VARCHAR);

				} else {
					cs.setString(i + 1, val);
				}
			}

			System.err.println(callParms);
			//logger.info("The query params for telemax3: "+callParms);
			commonDao.saveAPILog(methodName,"BuildStoredProcedureReport", "The query params  : "+callParms , report.getUserId());
			checkInterrupted("buildStoredProcedureReport-callSproc", paramsCopy);
			rs = cs.executeQuery();
			callSproc.setEndTime();

			// Print results to file
			String printFile = uniqueFilename;
			if ((fileExt != null) && (!fileExt.isEmpty())) {
				printFile = uniqueFilename + "." + fileExt; // params.get("fileExt");
			}
			commonDao.saveAPILog(methodName,"BuildStoredProcedureReport", "Print result file : "+printFile , report.getUserId());
			
			//logger.info("The base directory path is: " +baseDir);
			//logger.info("Print results file is : " +printFile);
			bfw = new BufferedWriter(new FileWriter(new File(baseDir, printFile)));
			ReportEvent fileWrite = new ReportEvent("Writing to File " + printFile);
			reportEvents.add(fileWrite);
			commonDao.saveAPILog(methodName,"BuildStoredProcedureReport", "Check report format : "+reportFormat , report.getUserId());
			try {
				if("XLSX".equalsIgnoreCase(reportFormat) && rs != null){
					XSSFWorkbook workbook = new XSSFWorkbook();
					XSSFSheet sheet = workbook.createSheet(uniqueFilename);
					int rowCount = 0;
					int colCount =rs.getMetaData().getColumnCount();
					logger.info("Column count in metadata : " +colCount);
					Row header = sheet.createRow(0);
					for(int i=0;i<colCount;i++) {
						header.createCell(i).setCellValue(rs.getMetaData().getColumnName(i+1));
					}
					while (rs.next()) {
						Row dataRow = sheet.createRow(++rowCount);
						for(int j=0;j<colCount;j++) {
							String rsVal=rs.getString(j+1)+"";
							if((StringUtils.isEmpty(rsVal) || "null".equals(rsVal) || "".equals(CommonUtil.nullCheck(rsVal)))&& uniqueFilename.contains("Automation_Ingestion_Payload")) {
								rsVal="null";
							}
							dataRow.createCell(j).setCellValue(rsVal);							
						}
					}
					logger.info("Row count in metadata : " +rowCount);
					FileOutputStream out = new FileOutputStream(
							new File(environment.getProperty("FILESERVER_OUTPATH")+"/"+printFile));
					commonDao.saveAPILog(methodName,"BuildStoredProcedureReport", printFile+" Report placed in the path : "+out , report.getUserId());
					if(report.getReportCode()!=null && report.getReportCode().contains("TELEMAX")) {
						FileOutputStream outDir = new FileOutputStream(
								new File(baseDir+"/"+printFile));
						workbook.write(outDir);
						commonDao.saveAPILog(methodName,"BuildStoredProcedureReport", printFile+"Telemax report placed in the path : "+outDir , report.getUserId());
					}
					workbook.write(out);
					workbook.close();
				} else if ("XLS".equalsIgnoreCase(reportFormat) && rs != null) {
					try {
						Workbook workbook = new HSSFWorkbook();
						Sheet sheet = workbook.createSheet(uniqueFilename);
						CellStyle decimalStyle = workbook.createCellStyle();
						DataFormat format = workbook.createDataFormat();
						if(auditRow.getReportNameId().equalsIgnoreCase("Cost_Code_Export__EP_XLS_")) {
							decimalStyle.setDataFormat(format.getFormat("0.00##"));
						}
						int rowIndex = 0;
						int columnCount = rs.getMetaData().getColumnCount();
						int skipColumnIndex = 2;
						Row headerRow = sheet.createRow(rowIndex++);
						int headerColIndex = 0;
						for (int colIndex = 1; colIndex <= columnCount; colIndex++) {
							if (colIndex == skipColumnIndex && auditRow.getReportNameId().equalsIgnoreCase("Cost_Code_Export__EP_XLS_")) {
								continue; // Skip this column
							}
							Cell cell = headerRow.createCell(headerColIndex++);
							cell.setCellValue(rs.getMetaData().getColumnName(colIndex));
						}
						while (rs.next()) {
							Row row = sheet.createRow(rowIndex++);
							int dataColIndex = 0;
							for (int colIndex = 1; colIndex <= columnCount; colIndex++) {
								if (colIndex == skipColumnIndex && auditRow.getReportNameId().equalsIgnoreCase("Cost_Code_Export__EP_XLS_")	) {
									continue;
								}
								Cell cell = row.createCell(dataColIndex++);
								if (colIndex == 13 && auditRow.getReportNameId().equalsIgnoreCase("Cost_Code_Export__EP_XLS_")) {
									cell.setCellValue(Double.parseDouble(rs.getString(colIndex)));
									cell.setCellStyle(decimalStyle);
								} else {
									String value = rs.getString(colIndex);
									cell.setCellValue(value != null ? value : "");
								}
							}
						}
						int userViewable = Integer.parseInt("".equalsIgnoreCase(CommonUtil.nullCheck(paramsCopy.get("userViewable"))) ? "1" : paramsCopy.get("userViewable"));

						FileOutputStream fileOut = new FileOutputStream(new File(environment.getProperty("FILESERVER_OUTPATH")+"/"+printFile));
						commonDao.saveAPILog(methodName,"BuildStoredProcedureReport", printFile+" Report placed in the path : "+fileOut , report.getUserId());
						if(report.getReportCode()!=null && report.getReportCode().contains("TELEMAX") || userViewable == 0) {
							FileOutputStream outDir = new FileOutputStream(
									new File(baseDir+"/"+printFile));
							workbook.write(outDir);
							commonDao.saveAPILog(methodName,"BuildStoredProcedureReport", printFile+"Telemax report placed in the path : "+outDir , report.getUserId());
						}
						workbook.write(fileOut);
						commonDao.saveAPILog(methodName,"BuildStoredProcedureReport", "Check report format : "+reportFormat , report.getUserId());
						workbook.close();
					} catch (IOException e) {
						e.printStackTrace();
						commonDao.saveAPILog(methodName,"Exception", "Error while writing to XLS file: "+ExceptionUtils.getStackTrace(e),report.getUserId());
						if (auditRow != null && auditRow.getReportAuditId() != null) {
							auditRow.setException(ExceptionUtils.getStackTrace(e));
							auditRow.setError(true);
						}
						throw new IOException("Error while writing to XLS file: " + e.getMessage());
					}
				} else {
					commonDao.saveAPILog(methodName,"BuildStoredProcedureReport", "Check report format : "+reportFormat , report.getUserId());
					while (rs.next()) {
						bfw.write("CSV".equalsIgnoreCase(reportFormat) ? removeTrailingSpaces(rs.getString(1)) : rs.getString(1));
						bfw.write("\r\n");
					}
				}
			} catch (Exception e) {
				commonDao.saveAPILog(methodName,"Exception", "Exception Occured because : "+e.getMessage(),report.getUserId());
				//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				if (auditRow != null && auditRow.getReportAuditId() != null) {
					auditRow.setException(ExceptionUtils.getStackTrace(e));
					auditRow.setError(true);
				}
				commonDao.saveAPILog(methodName,"Exception", "Exception Occured because : "+ExceptionUtils.getStackTrace(e),report.getUserId());
			}
			fileWrite.setEndTime();
			buildStart.setEndTime();
			SubmitReportAuditDto SubmitReportAuditDto= new SubmitReportAuditDto();
			if (auditRow != null) {
				auditRow.setReportCompleteDatetime(reportEvents.peekFirst().getEndTime().toDate());

				Date reportStart = reportEvents.peekFirst().getStartTime().toDate();
				Date reportEnd = reportEvents.peekFirst().getEndTime().toDate();
				//calculate elapsed time
				long elapsedMilliSeconds = reportEnd.getTime() - reportStart.getTime();
				commonDao.saveAPILog(methodName, params ,"Calculated Elapsed MilliSeconds" +elapsedMilliSeconds,  null);
				Time elapsedTotalTime = new Time(elapsedMilliSeconds- TimeZone.getDefault().getRawOffset());
				commonDao.saveAPILog(methodName, params ,"Calculated Elapsed Time"+elapsedTotalTime,  null);
				auditRow.setBuildElapTime(elapsedTotalTime);

				if (usingOutPath && auditRow.getReportAuditId() != null) {
					//this.gtnCalculationService.saveReportAuditRow(auditRow);
					BeanUtils.copyProperties(SubmitReportAuditDto, auditRow);
					reportAudit=gtnCalculationService.saveSubmitReportAuditRow(SubmitReportAuditDto);
				}
			}
			results.put("reportAuditId", auditRow.getReportAuditId() + EMPTY_STRING);
			results.put("fileExt", paramsCopy.get("fileExt"));
			results.put("reportName", printFile);			

		}
		  catch (Exception e) {
			buildStart.setEndTime();
			//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			commonDao.saveAPILog(methodName,"Exception", "Exception Occured due to : "+e.getMessage(),report.getUserId());
			  if (auditRow != null && auditRow.getReportAuditId() != null) {
				  auditRow.setException(ExceptionUtils.getStackTrace(e));
				  auditRow.setError(true);
			  }
			ReportEvent reportError = new ReportEvent("'" + rptName + "' BUILD ERROR", new DateTime(), new DateTime());
			reportEvents.add(reportError);
			String msg = e.getMessage() == null ? "Error caused by " + e.toString() : e.getMessage();
			results.put("ERROR", msg);
		} finally {
			if (rs != null) {
				try {
					rs.close();
				} catch (Exception e) {
					if (auditRow != null && auditRow.getReportAuditId() != null) {
						auditRow.setException(ExceptionUtils.getStackTrace(e));
						auditRow.setError(true);
					}
					logger.error("Error closing ResultSet", e);
				}
			}
			if (cs != null) {
				try {
					cs.close();
				} catch (Exception e) {
					if (auditRow != null && auditRow.getReportAuditId() != null) {
						auditRow.setException(ExceptionUtils.getStackTrace(e));
						auditRow.setError(true);
					}
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}
			if (con != null) {
				try {
					con.close();
				} catch (Exception e) {
					if (auditRow != null && auditRow.getReportAuditId() != null) {
						auditRow.setException(ExceptionUtils.getStackTrace(e));
						auditRow.setError(true);
					}
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}
			IOUtils.closeQuietly(bfw);
		}
		reportAudit.setException(auditRow.getException());
		reportAudit.setError(auditRow.isError());
		reportAudit = gtnCalculationService.saveSubmitReportAuditRow(reportAudit);
		return results;
	 }

	private static String removeTrailingSpaces(String input) {
		Matcher matcher = trailingSpaces.matcher(input);
		String output = matcher.replaceAll(",");
		return output;
	}

	@Override
	public File displayReport(String reportName, Integer userId,Long invoiceNumber ,String requestFrom,Long eorId,HttpServletResponse response,String rptExt, PrintJobDto job,boolean fromPayroll) {
		logger.info("SubmitReportServiceImpl -> displayReport" + reportName);
		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		SubmitReportAuditDto auditRow = new SubmitReportAuditDto();
		File resultFile = null;
		String inputFilename = null;
		
		try {
			if(reportName.startsWith("caps_tc_batch") || reportName.startsWith("caps_batch_audit") || reportName.startsWith("batch_entry_audit")) {
				inputFilename = reportName;
				auditRow.setFileName(reportName.substring(0, reportName.indexOf(ApplicationConstants.STR_PERIOD)));
				auditRow.setFileExt("jprint");
			}else {
				inputFilename = reportName;
				auditRow.setFileExt("pdf");
			}
			
			logger.info("inputFilename ::  " + inputFilename);

			// Export all .jprint files to PDF if they don't already exist
			if (auditRow.getFileExt().equals("jprint")) {
				File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"), inputFilename);
				if (jprintFile.exists() && jprintFile.canRead() && jprintFile.length() != 0) {
					resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), auditRow.getFileName() + ".pdf");
					JasperExportManager.exportReportToPdfFile(jprintFile.getAbsolutePath(), resultFile.getAbsolutePath());
					response.setContentType("application/pdf");
					response.setHeader("Content-Disposition", "inline; filename=\"" + auditRow.getFileName() + ".pdf\"");
				} else {
					// Jprint file not found
					resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
				}
			} else {
				Integer reportGroupId = null;
				String clientDiskFromat = null;
				List<Integer> reportGroupIdList = gtnCalculationService.getReportGroupByInvoiceGroupId(job.getInvoiceGroupId());
				if (reportGroupIdList != null && !reportGroupIdList.isEmpty()) {
					if (reportGroupIdList.size() == 1) {
						reportGroupId = reportGroupIdList.get(0);
					}
				}
				List<ReportGroupAutomationDetailDto> automationDetail = gtnCalculationService.getReportGroupAutomationDetailList(job.getProjectId(), reportGroupId);
				for (ReportGroupAutomationDetailDto report : automationDetail) {
					if (StringUtils.isNotBlank(report.getDiskFormat())) {
						clientDiskFromat = report.getDiskFormat();
					}
				}
				String uniqueFilename = ReportUtil.getUniqueFilename(inputFilename);
				ReportComboDto clientDiskReport = submitReportDao.getReportByDiskFormat(clientDiskFromat);
				if (clientDiskReport != null && (clientDiskReport.isDiskExport() == true || clientDiskReport.getReportCode().startsWith("TJ_COST_CODE_EXPORT"))) {
					if (invoiceNumber != null && invoiceNumber > 0) {
						uniqueFilename = invoiceNumber.toString();
					} else {
						uniqueFilename = job.getInvoiceList();
						invoiceNumber = Long.parseLong(uniqueFilename);
					}
					if(clientDiskReport.getReportCode().contains("TELEMAX") && uniqueFilename != null && uniqueFilename.length() > 6) {
						uniqueFilename = "A"+uniqueFilename.substring(uniqueFilename.length()-6);
						logger.info("Unique file name for TELEMAX : "+uniqueFilename);
					}
				}
				String contentDisposition = "attachment";
				if (requestFrom != null && "btnExportPayrollUploads".equalsIgnoreCase(requestFrom)) {
					if (fromPayroll) {
						if (clientDiskReport.getReportCode().contains("TELEMAX")) {
							resultFile = new File(environment.getProperty("MOUNT_PATH") + (eorId != null && eorId.compareTo(1l) == 0 ? "caps" : "pai") + "/CLIENTDISK", uniqueFilename + "." + rptExt);
						} else {
							resultFile = new File(environment.getProperty("MOUNT_PATH") + (eorId != null && eorId.compareTo(1l) == 0 ? "caps" : "pai") + "/CLIENTDISK", invoiceNumber + "." + rptExt);
							auditRow.setFileExt(rptExt);
						}
					} else {
						resultFile = new File(environment.getProperty("MOUNT_PATH") + (eorId != null && eorId.compareTo(1l) == 0 ? "caps" : "pai") + "/CLIENTDISK", invoiceNumber + "." + rptExt);
						auditRow.setFileExt(rptExt);
					}
				}else{
					resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), inputFilename+ ".pdf");
				}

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
				} else {
					if (fromPayroll) {
						this.uploadFiletoClientdisk(job);
					} else {
						// File not found
						response.setContentType("application/text");
						response.setHeader("Content-Disposition", "inline; filename=\"error.pdf\"");
						resultFile = new File("InvalidFile");
						ReportEvent reportError = new ReportEvent("'" + inputFilename + "' Invalid FileName/Path", new DateTime(), new DateTime());
						reportEvents.add(reportError);
					}
				}
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.debug(e.toString(), e);
			ReportEvent reportError = new ReportEvent("'" + inputFilename + "' CLIENT OUTPUT ERROR", new DateTime(), new DateTime());
			reportEvents.add(reportError);
			try {
				resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
			} catch (Exception ex) {
				logger.error(ex.toString(), ex);
				logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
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
	public File displayReportNew(String tcReportName, Integer userId, String reportName,  HttpServletResponse response) {
		reportName = StringEscapeUtils.escapeHtml4(reportName);
		logger.info("Entry into displayReportNew " , reportName);
		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		SubmitReportAuditDto auditRow = new SubmitReportAuditDto();
		File resultFile = null;
		String inputFilename = null;
		try {
			if (tcReportName != null) {
				inputFilename = tcReportName;
				auditRow.setFileExt("jprint");
			} else {
				inputFilename = reportName;
				auditRow.setFileExt("pdf");
			}	
			logger.info("inputFilename ::  " + inputFilename);
			// Export all .jprint files to PDF if they don't already exist
			if (auditRow.getFileExt().equals("jprint")) {
				File jprintFile = new File(environment.getProperty("FILESERVER_TMPPATH"), inputFilename);
				if (jprintFile.exists() && jprintFile.canRead() && jprintFile.length() != 0) {
					resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), auditRow.getFileName() + ".pdf");
					JasperExportManager.exportReportToPdfFile(jprintFile.getAbsolutePath(), resultFile.getAbsolutePath());
					response.setContentType("application/pdf");
					response.setHeader("Content-Disposition", "inline; filename=\"" + URLEncoder.encode(reportName, StandardCharsets.UTF_8.toString()).replace("+"," ") + ".pdf\"");
				} else {
					// Jprint file not found
					resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
				}
			} else {
				String contentDisposition = "attachment";
				resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), inputFilename);
				if(!resultFile.exists()) {
					resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), reportName+".pdf");
				}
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
					response.setHeader("Content-Disposition", contentDisposition + "; filename=\"" + URLEncoder.encode(reportName, StandardCharsets.UTF_8.toString()).replace("+"," ") + ApplicationConstants.STR_PERIOD + fileExt + "\"");
				} else {
					// File not found
					response.setContentType("application/text");
					response.setHeader("Content-Disposition", "inline; filename=\"error.pdf\"");
					resultFile=new File("InvalidFile");
					ReportEvent reportError = new ReportEvent("'" + inputFilename + "' Invalid FileName/Path", new DateTime(), new DateTime());
					reportEvents.add(reportError);
					
				}
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.debug(e.toString(), e);
			ReportEvent reportError = new ReportEvent("'" + inputFilename + "' CLIENT OUTPUT ERROR", new DateTime(), new DateTime());
			reportEvents.add(reportError);
			try {
				resultFile = new File(environment.getProperty("FILESERVER_RPTPATH"), environment.getProperty("FILESERVER_ERRORFILE"));
			} catch (Exception ex) {
				logger.error(ex.toString(), ex);
				logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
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
		logger.info("Entry into displaySubmitReport ");
		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		SubmitReportAuditDto auditRow = new SubmitReportAuditDto();
		File resultFile = null;
		String inputFilename = null;
		boolean isCrystal = false;
		boolean isTcReport = false;
		
		try {
			if (auditReportId != null) {
				auditRow = submitReportDao.getSubmitAuditRowById(auditReportId);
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
						gtnCalculationService.saveSubmitReportAuditRow(auditRow);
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
						//auditRow.setBuildElapTime(new Time(startEvent.elapsedMilliSeconds()));
						Date reportStart = reportEvents.peekFirst().getStartTime().toDate();
						Date reportEnd = reportEvents.peekFirst().getEndTime().toDate();
						//calculate elapsed time
						long elapsedMilliSeconds = reportEnd.getTime() - reportStart.getTime();
						Time elapsedTotalTime = new Time(elapsedMilliSeconds- TimeZone.getDefault().getRawOffset());
						auditRow.setBuildElapTime(elapsedTotalTime);

						auditRow.setViewerId(userId); // who viewed the report this is a new report so it can only have been viewed once, now.
						auditRow.setViewedCount(1);

						gtnCalculationService.saveSubmitReportAuditRow(auditRow);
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
					else if (fileExt.equalsIgnoreCase("DOCX")) {
						contentDisposition = "attachment";
						response.setContentType("application/docx");
					}
					response.setHeader("Content-Disposition", contentDisposition + "; filename=\"" + auditRow.getFileName() + ApplicationConstants.STR_PERIOD + fileExt + "\"");

					if (isTcReport) {
						startEvent.setEndTime();
						auditRow.setViewedCount(auditRow.getViewedCount() + 1);
						auditRow.setViewedDatetime(startEvent.getEndTime().toDate());
						auditRow.setViewerId(userId); // who viewed the report
						gtnCalculationService.saveSubmitReportAuditRow(auditRow);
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
				logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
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
	@Transactional (propagation = Propagation.NOT_SUPPORTED)
	public PreInvoiceAuditDto generateReports(PreInvoiceAuditDto preInvoiceAudit, boolean isAutomated) throws Exception {		
		//logger.info("SubmitReportServiceImpl -> generateReports");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();		
		commonDao.saveAPILog(methodName,"GeneratingReports", "Generating Reports : " , preInvoiceAudit.getUserId());
		Long invoiceGroupId = preInvoiceAudit.getInvoiceGroupId();
		if (invoiceGroupId == null && preInvoiceAudit.getInvoiceNumber() != null) {
			invoiceGroupId = invoiceDao.getInvoiceGroupIdByInvoiceNum(preInvoiceAudit.getInvoiceNumber());
		}
		gtnCalculationService.saveInvoiceLog(invoiceGroupId, preInvoiceAudit.getUpdateUser(), "StartInvoiceReports");
		InvoiceGroupDto invoiceGroup = gtnCalculationService.getInvoiceGroupById(invoiceGroupId);
		if (invoiceGroup == null) {
			preInvoiceAudit.setErrorMessage("You must input valid Invoice Group");
			return preInvoiceAudit;
		}
		Integer eorId = preInvoiceAudit.getEorId();
		int isFinalize = 0;
		boolean isEdit = invoiceGroup.getIsFinalized()==1?false:true;
		// update invoice group status if it is generate report from the application
		
		if (!isAutomated) {
			if(!(GtnConstants.RUNNING).equalsIgnoreCase(CommonUtil.nullCheck(invoiceGroup.getStatus()))) {
			gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, GtnConstants.RUNNING);
			}
		}
	
		eorId = eorId != null && eorId != 0 ? eorId : invoiceGroup.getEorId();
		String invoiceGroupStatus = invoiceGroup.getStatus();
		//invoiceGroupStatus = isAutomated ? InvoiceGroupStatusEnum.Processed.name() : invoiceGroupStatus;
		Integer projectId = preInvoiceAudit.getProjectId();
		projectId = projectId != null ?  projectId : invoiceGroup.getProjectId();
		Integer reportGroupId = null;
		Map<String, String> parameters;
		ArrayDeque<ReportEvent> reportEvents;
		ReportAuditDto collatedAuditRow;
		String collatedName;
		boolean splitReportsByCPJN = false;
		List<String> cpjnList = null;
		if (invoiceGroupStatus != null && !invoiceGroupStatus.isEmpty() && (InvoiceGroupStatusEnum.Running.name().equals(invoiceGroupStatus)) && CommonUtil.nullCheck(preInvoiceAudit.getIsGtnContinuation())!=1) {
			preInvoiceAudit.setErrorMessage("ERROR: Invoice group " + invoiceGroupId + " is " + invoiceGroupStatus + " and cannot be re-run.");
			preInvoiceAudit.setInvoiceGroupStatus(invoiceGroupStatus);
		} else {
			preInvoiceAudit.setInvoiceGroupStatus(InvoiceGroupStatusEnum.Running.name());
			if (!isAutomated) {
				if(!(GtnConstants.RUNNING).equalsIgnoreCase(CommonUtil.nullCheck(invoiceGroup.getStatus()))) {
				gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, GtnConstants.RUNNING);
				}
			}
			if (projectId != null) {
				String errorMessage  = null;
				// Fetch report group
				if (preInvoiceAudit.getReportGroupId() == null || preInvoiceAudit.getReportGroupId() == 0) {
					List<Integer> reportGroupIdList = gtnCalculationService.getReportGroupByInvoiceGroupId(invoiceGroupId);
					if (reportGroupIdList != null && !reportGroupIdList.isEmpty()) {
						if (reportGroupIdList.size() == 1) {
							reportGroupId = reportGroupIdList.get(0);
						}else{
							errorMessage = "Print reports on invoice group " + invoiceGroupId + " has failed. Multiple Report Group found!";
						}
					}
				} else {
					reportGroupId = preInvoiceAudit.getReportGroupId();
				}
				
				if (reportGroupId == null) {
					// No report group
					if(errorMessage == null){
						errorMessage = "Print reports on invoice group " + invoiceGroupId + " has failed.  No Report Group found!";
					}
					preInvoiceAudit.setErrorMessage(errorMessage);
					commonDao.saveAPILog(methodName, "Invoice group", errorMessage ,preInvoiceAudit.getUpdateUser()+ApplicationConstants.EMPTY_STRING);

				} else {
					// Invoice has report group set up. Execute reports based on order.
					//logger.debug("reportGroupId :: " + reportGroupId + " projectId : " +  projectId);
					commonDao.saveAPILog(methodName, "Invoice group", "reportGroupId"+ reportGroupId ,preInvoiceAudit.getUpdateUser()+ApplicationConstants.EMPTY_STRING);

					List<ReportGroupAutomationDetailDto> automationDetail = gtnCalculationService.getReportGroupAutomationDetailList(projectId, reportGroupId);
					
					if (automationDetail.size() == 0) {
						// If not reports set up under report group
						errorMessage = "No reports are configured for idProject " + projectId + " - idReportGroup " + reportGroupId;
						preInvoiceAudit.setErrorMessage(errorMessage);
//						logger.error(errorMessage);
					} else {
						
						parameters = new HashMap<String, String>();
						parameters.put("reportGroupId", reportGroupId + EMPTY_STRING);
						parameters.put("idProject", projectId + EMPTY_STRING);
						parameters.put("idInvoiceGroup", invoiceGroupId + EMPTY_STRING);
						parameters.put("pInvoiceGroup_to", invoiceGroupId + EMPTY_STRING);
						parameters.put("pInvoiceGroup_from", invoiceGroupId + EMPTY_STRING);
						parameters.put("peor", invoiceGroup.getEorId() + EMPTY_STRING);
						parameters.put("pUserId", preInvoiceAudit.getUserId() + EMPTY_STRING);
						parameters.put("pPrintParams", "false");
						parameters.put("pdfOnly", "1");
						parameters.put("userViewable", "0"); // default for the reports to be built to collated
						parameters.put("reportSubmitType", "Automatic");

						String exportDirectory = preInvoiceAudit.getExportDirectory();
						
						if (StringUtils.isBlank(exportDirectory)) {
							exportDirectory = eorDao.getExportDirectoryForEor(eorId);
						}
						parameters.put("eorExportDir", exportDirectory);
						List<Object[]> consolidatedReports = submitReportDao.adjestmentConsolidatedReportInfo(invoiceGroupId);
						boolean isConsolidatedAndAdjustmentInvoice = false;
						if(consolidatedReports == null || consolidatedReports.isEmpty()) {
							List<PreInvoiceAuditDto> dataFromDbForReports = preInvoiceAuditDao.getInvoiceDataForReport(invoiceGroupId);
							String clientName = this.prepareClientName(dataFromDbForReports);
							String projectName = this.prepareProjectName(dataFromDbForReports);
							PreInvoiceAuditDto dataFromDbForReport  = null;
							if(!dataFromDbForReports.isEmpty()) {
								dataFromDbForReport  = dataFromDbForReports.get(0);
								if(dataFromDbForReports.size() > 1) {
									dataFromDbForReport.setBatchList(",");
								}
							}
							
							
							if(dataFromDbForReport.getIsFinalized() == 0) {
								collatedName = ReportUtil.getCollatedNameNew(clientName, projectName, dataFromDbForReport.getInvoiceList(), true, dataFromDbForReport.getBatchList(), invoiceGroupId);
							} else {
								isFinalize = 1;
								collatedName = ReportUtil.getCollatedNameNew(clientName, projectName, dataFromDbForReport.getInvoiceList(), false, dataFromDbForReport.getBatchList(), invoiceGroupId);
							}
						} else {
							isConsolidatedAndAdjustmentInvoice = true;
							collatedName = ReportUtil.getCollatedName(automationDetail.get(0).getProjectName(), invoiceGroupId, true);
						}
						if(collatedName.length() > 200) {
							collatedName = ReportUtil.getCollatedName(automationDetail.get(0).getProjectName(), invoiceGroupId, true);
						}
						//Updating Invoice report
						preInvoiceAudit.setInvoiceRpName(collatedName);
						
						////System.out.println("collatedName :: " + collatedName);
						// The unique name for Collated Automatic report type is the collated name
						parameters.put("uniqFilename", collatedName);
						parameters.put("fileExt", "pdf");
						parameters.put("reportName", collatedName);
						parameters.put("idProject", projectId + EMPTY_STRING);
						parameters.put("isCrystal", "0");

						// use the first report to build collate filename to begin the ReportEvents
						reportEvents = new ArrayDeque<ReportEvent>();
						ReportEvent buildStartEvent = new ReportEvent("'" + collatedName + "' Build Start");
						reportEvents.add(buildStartEvent);
						collatedAuditRow = AuditReportUtil.buildParametersToAuditRow(parameters);
                        if (preInvoiceAudit.getIsSubmitReport() == 1) {
                            collatedAuditRow.setReportId(Math.toIntExact(preInvoiceAudit.getReportId()));
                            String existResult = submitReportDao.inprogressSubmitReportRequest(collatedAuditRow.getSecurityUserId(), collatedAuditRow.getReportId(), collatedAuditRow.getReportParams());
                            if (existResult != null) {
                                preInvoiceAudit.setErrorMessage(existResult);
                                return preInvoiceAudit;
                            }
                            SubmitReportAuditDto reportAudit = new SubmitReportAuditDto();
                            BeanUtils.copyProperties(reportAudit, collatedAuditRow);
                            reportAudit = gtnCalculationService.saveSubmitReportAuditRow(reportAudit);
                            collatedAuditRow.setReportAuditId(reportAudit.getReportAuditId());
                        }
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
						
						int groupCopies = automationDetail.get(0).getIsGroupInvoiceCopies();
						
						String diskFormat="";
						String clientDiskFromat= null;

						// Iterate through all reports
						for (ReportGroupAutomationDetailDto report : automationDetail) {
							if (StringUtils.isNotBlank(report.getDiskFormat())) {
								clientDiskFromat = report.getDiskFormat();
								diskFormat=diskFormat+" , "+clientDiskFromat;
							}
							
							if (invoiceGroup.getIsFinalized() == 0  && report.getReportName().contains("Batch Entry")) {
								batchEntryAuditReports.add(report);
							}
							
							// If report is not for EDIT & IG status is pre-invoiced
							// IF report is not for INVOICE & IT status is INVOICE 
							// IF report is for CHECK PRINTING and checks are not assigned
							if ((invoiceGroup.getIsFinalized() == 0 && report.getIsEditCopies() == 1) 
									|| (invoiceGroup.getIsFinalized() == 1 && report.getIsInvoiceCopies() == 1)
									|| (report.getIsCheck() == 1 && invoiceGroup.getIsCheckNumbersAssigned() == 1)) {
								invoiceGroupReports.add(report);
							} 						
							
						}
						commonDao.saveAPILog(methodName,"GeneratingReports", "Client Disk Format : "+diskFormat , preInvoiceAudit.getUserId());
						
						if (batchEntryAuditReports.size() > 0) {
							ReportGroupAutomationDetailDto report = batchEntryAuditReports.get(0);
							String clientBatchEntryAuditName = "Client Batch Entry Audit";
							
							if (report.getReportName().contains("Features")) {
								clientBatchEntryAuditName = "Client Batch Entry Audit Features";
							}
							
							if (report.getReportName().contains("Alternate ID")) {
								clientBatchEntryAuditName = "Client Batch Entry Audit Alternate ID";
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

							// Then do InvoiceGrp reports, but if group is run-by-cpjn, skip the run-by-cpjn reports
							for (ReportGroupAutomationDetailDto invoiceGroupReport : invoiceGroupReports) {
								String fileName = "";
								parameters.put("pAggregateBy", null);
								if("TJ_CHKREGISTER_YTD".equalsIgnoreCase(CommonUtil.nullCheck(invoiceGroupReport.getReportCode()))){
									parameters.put("pAggregateBy", "Invoice");
								}

								if ((invoiceGroupReport.getIsCheck() == 0) && (!splitReportsByCPJN || (invoiceGroupReport.getIsRunByCPJN() == 0))) {

									// if(report.getIsCrystal()==1){
									// fileName =
									// buildCrystalPDF(report,params,null,null);
									// }
									try	{
										if (invoiceGroupReport.getIsCrystal() == 1) {
											if (invoiceGroupReport.getReportName().equalsIgnoreCase("Alpha Deduction Register Report (AEG)")) {
												parameters.put("pAggregateBy", "Invoice");
											}
											fileName = executorWithTimeout(
													() -> buildCrystalPDF(invoiceGroupReport, parameters, null, isAutomated), "Generate Reports -> buildCrystalPDF"
													);
										} else {
											if (invoiceGroupReport.getReportName().equalsIgnoreCase("Invoice Wage/Payroll Register (CPJ#)")) {
												parameters.put("pAggregateBy", "CPJN");
											}
											if (invoiceGroupReport.getReportName().equalsIgnoreCase("Payroll Register BMP")) {
												parameters.put("pAggregateBy", "Invoice");
											}
											if(invoiceGroupReport.getReportName().equalsIgnoreCase("Simple Check Register")) {
												parameters.put("pShowReissueDetail", "true");
												parameters.put("pShowAdjustment", "true");
											}
											
											fileName = executorWithTimeout(
													() -> buildJasperPDF(invoiceGroupReport, parameters, null, isAutomated, false), "GenerateReports -> buildJasperPDF"
											);
										}
										finalReports.put(reportOrder + fileName, invoiceGroupReport);
									} catch (Exception e) {
										commonDao.saveAPILog(methodName,"GeneratingReports", "Failed to generate report : "+e.getMessage(), null);
									//	logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
									//	logger.info(e.getLocalizedMessage());
										continue;
									}
									
									reportOrder++;

								}
							}
							
							for (ReportGroupAutomationDetailDto batchEntryAuditReport : batchEntryAuditReports) {
								try {
									final boolean isConsAdj = isConsolidatedAndAdjustmentInvoice;
									String rpName =
											executorWithTimeout(
													() -> buildJasperPDF(batchEntryAuditReport, parameters, null, isAutomated, isConsAdj ), "GenerateReports -> buildJasperPDF"
											);
									String ext = ".pdf";
									if(rpName != null && rpName.endsWith(ext)) {
										rpName = rpName.substring(0,rpName.length() - ext.length());
									}
									if(batchEntryAuditReport.getFileName() != null && batchEntryAuditReport.getFileName().toLowerCase().contains("client")) {
										//Updating Invoice report
										preInvoiceAudit.setClientBatchEntryRpName(rpName);
									} else {
										preInvoiceAudit.setBatchEntryRpName(rpName);
									}
								} catch (Exception e) {
									commonDao.saveAPILog(methodName,"GeneratingReports", "Failed to generate batchEntryAuditReport : "+e.getMessage(), null);
									//	logger.info(e.getLocalizedMessage());
									continue;
								}
							}

							/* If the report group is run-by-CPJN, and there is a list of CPJNs from the gross, then do the run-by-CPJN reports. 
							 * Copy params for same reason as by-invoice.  
							 */
							
							Map<String, String> cpjnParams = ReportUtil.cloneParams(parameters);
							if (splitReportsByCPJN && cpjnList != null && cpjnList.size() > 0) {
								for (String cpjn : cpjnList) {
									for (ReportGroupAutomationDetailDto invoiceGroupReport : invoiceGroupReports) {
										report = invoiceGroupReport;
										String fileName = "";

										// for run-by-cpjn, loop around the reports, setting the cpjn param for each.
										if (report.getIsCheck() == 0 && report.getIsRunByCPJN() == 1) {
											try {
												fileName = executorWithTimeout(
														() -> buildJasperPDF(invoiceGroupReport, cpjnParams, cpjn, isAutomated, false), "GenerateReports -> buildJasperPDF"
												);

												finalReports.put(reportOrder + fileName, invoiceGroupReport);
											} catch (Exception e) {
												logger.info(e.getLocalizedMessage());
												commonDao.saveAPILog(new Throwable().getStackTrace()[0].getMethodName(),"InvoiceGroupReport",preInvoiceAudit.getInvoiceGroupId()+" : Report generation failed"+ExceptionUtils.getStackTrace(e),null);
												continue;
											}
											reportOrder++;
										}
									}

								}
							}

							// Do check reports last
							for (ReportGroupAutomationDetailDto invoiceGroupReport : invoiceGroupReports) {
								report = invoiceGroupReport;
								String fileName = "";

								if (report.getIsCheck() == 1) {
									try {
										if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Static Pay Period")) {
											parameters.put("pReportId", "1");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic -Semi-monthly")) {
											parameters.put("pReportId","2");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly")) {
											parameters.put("pReportId","3");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Mon-Sun)")) {
											parameters.put("pReportId","4");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly2")) {
											parameters.put("pReportId","5");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly (Sat-Fri)")) {
											parameters.put("pReportId","6");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly (Thurs-Wed)")) {
											parameters.put("pReportId","7");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly (Mon-Sun)")) {
											parameters.put("pReportId","8");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Thurs-Wed)")) {
											parameters.put("pReportId","9");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly2 (Mon-Sun)")) {
											parameters.put("pReportId","10");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Sat-Fri)")) {
											parameters.put("pReportId","11");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Tues-Mon)")) {
											parameters.put("pReportId","13");
										}
										fileName =executorWithTimeout(
														() -> buildJasperPDF(invoiceGroupReport, parameters, null, isAutomated, false), "GenerateReports -> buildJasperPDF"
												);
										finalReports.put(reportOrder + fileName, invoiceGroupReport);
									} catch (Exception e) {
										logger.info(e.getLocalizedMessage());
										commonDao.saveAPILog(methodName,"InvoiceGroupReport",preInvoiceAudit.getInvoiceGroupId()+" : Report generation failed"+ExceptionUtils.getStackTrace(e),preInvoiceAudit.getUpdateUser()+"");
										continue;
									}
									reportOrder++;
								}
							}
						} catch (Exception e) {
							String msg = e.getMessage().isEmpty() ? e.toString() : e.getMessage();
							// All or nothing successful completion of all reports
							logger.error(msg, e);
							throw new RuntimeException(msg);
						} finally {
							buildReportsEvent.setEndTime();
						}

						// Build the collated PDF document.
						ReportEvent buildCollated = new ReportEvent("'" + collatedName + "' Building Collated Report");
						reportEvents.add(buildCollated);
						
						//logger.info(collatedName+ "    *************** " + environment.getProperty("FILESERVER_OUTPATH"));
						File collatedFile = new File(environment.getProperty("FILESERVER_OUTPATH"), collatedName + ".pdf");
						FileOutputStream fos = null;
						FileInputStream fis = null;
						try {
							fos = new FileOutputStream(collatedFile);
							BufferedOutputStream bos = new BufferedOutputStream(fos);
							Document collatedPDF = new Document();
							PdfCopy pdfCopy = new PdfCopy(collatedPDF, bos);
							collatedPDF.open();
							for (int gc = 0; gc < groupCopies; gc++) {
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
											//logger.info("invoiceGroupId: "+invoiceGroupId+" , User: "+ preInvoiceAudit.getUpdateUser()+" , "+ "groupCopies: "+gc+" , "+"ReportName: "+rptFileName+" , KeyName: "+keyName+"  , " +" copy: "+copy+" , page: "+page);
											}
											//logger.info("invoiceGroupId: "+invoiceGroupId+" , User: "+ preInvoiceAudit.getUpdateUser()+" , "+ "groupCopies: "+gc+" , "+"ReportName: "+rptFileName+" , KeyName: "+keyName+"  , " + " copy: "+copy);
										}
											//logger.info("invoiceGroupId: "+invoiceGroupId+" , User: "+ preInvoiceAudit.getUpdateUser()+" , "+ "groupCopies: "+gc+" , "+"ReportName: "+rptFileName+" , KeyName: "+keyName);
									}
											//logger.info("invoiceGroupId: "+invoiceGroupId+" , User: "+ preInvoiceAudit.getUpdateUser()+" , "+ "groupCopies: "+gc);
								
							}
							collatedPDF.close();
						} catch (IOException ioe) {
							preInvoiceAudit.setErrorMessage(ioe.getLocalizedMessage());
							logger.info("Exception in Class : "+ioe.getStackTrace()[1].getClassName()+" and Method : "+ioe.getStackTrace()[1].getMethodName()+" : "+ioe.getMessage());
							//preInvoiceAudit.setStatus("ERRORED");
							if (preInvoiceAudit.getIsSentToAccounting()==1) {
								gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, GtnConstants.PROCESSED);
								preInvoiceAudit.setStatus(GtnConstants.PROCESSED);
							}else if(preInvoiceAudit.getIsSentToAccounting()== 0){
								gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, GtnConstants.ERRORED);
								preInvoiceAudit.setStatus(GtnConstants.ERRORED);
							}
							submitReportDao.setInvoiceStatus(invoiceGroupId, preInvoiceAudit.getStatus());
							invoiceService.saveInvoiceMessage(preInvoiceAudit.getInvoiceGroupId(), Integer.valueOf(preInvoiceAudit.getUserId()), "SUBMIT-REPORTS", "Reports generation failed, Please rerun invoice group.");
							logger.error(ioe.toString(), ioe);
							commonDao.saveAPILog(methodName,"Exception with return", "Exception Occurred : "+"for this invoice group Id"+invoiceGroupId+" Is Sent to Accounting == " +preInvoiceAudit.getIsSentToAccounting()+ ", " +ExceptionUtils.getStackTrace(ioe), preInvoiceAudit.getUserId());
							return preInvoiceAudit;
						} catch (DocumentException e) {
							preInvoiceAudit.setErrorMessage(e.getLocalizedMessage());
							logger.info("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
							return preInvoiceAudit;
						} catch (Exception e) {
							preInvoiceAudit.setErrorMessage(e.getLocalizedMessage());
							logger.info("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
							return preInvoiceAudit;
						} finally {
							IOUtils.closeQuietly(fos);
							IOUtils.closeQuietly(fis);
							buildCollated.setEndTime();
							reportEvents.peekFirst().setEndTime();
						}
						
						// Filling the parameters
						collatedAuditRow.setReportAuditId(collatedAuditRow.getReportAuditId() != null ? collatedAuditRow.getReportAuditId() : null);
						collatedAuditRow.setReportCompleteDatetime(reportEvents.peekFirst().getEndTime().toDate());
						Date reportStart = reportEvents.peekFirst().getStartTime().toDate();
						Date reportEnd = reportEvents.peekFirst().getEndTime().toDate();
						//calculate elapsed time
						long elapsedMilliSeconds = reportEnd.getTime() - reportStart.getTime();
						commonDao.saveAPILog(methodName, "GeneratingReports" ,"Calculated Elapsed MilliSeconds" +elapsedMilliSeconds,  preInvoiceAudit.getUserId());
						Time elapsedTotalTime = new Time(elapsedMilliSeconds- TimeZone.getDefault().getRawOffset());
						commonDao.saveAPILog(methodName, "GeneratingReports" ,"Calculated Elapsed Time"+elapsedTotalTime,  preInvoiceAudit.getUserId());
						collatedAuditRow.setBuildElapTime(elapsedTotalTime);
						//collatedAuditRow.setBuildElapTime(new Time(reportEvents.peekFirst().elapsedMilliSeconds()));
						collatedAuditRow.setRemoveDatetime(null);
						// gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, GtnConstants.RUNNING);
						
	//					logger.info("invoiceGroupId : " + invoiceGroupId);
						if (preInvoiceAudit.getIsSubmitReport() == 0) {
							collatedAuditRow = gtnCalculationService.saveReportAuditRow(collatedAuditRow);
						} else {
							//#9586 Invoice Packet report - save submit audit report to get audit id
							SubmitReportAuditDto reportAudit = new SubmitReportAuditDto();
							BeanUtils.copyProperties(reportAudit, collatedAuditRow);
							reportAudit = gtnCalculationService.saveSubmitReportAuditRow(reportAudit);
							collatedAuditRow.setReportAuditId(reportAudit.getReportAuditId());
						}
			
						//submitReportDao.setInvoiceStatus(invoiceGroupId, preInvoiceAudit.getStatus());
						preInvoiceAudit.setReportAuditId(collatedAuditRow.getReportAuditId());
				if (preInvoiceAudit.getIsSubmitReport() == 0) {
							gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, GtnConstants.PROCESSED);
						}
						try {
							// Client disk export 
							if (StringUtils.isNotBlank(clientDiskFromat) && invoiceGroup.getIsFinalized() == 1 && invoiceGroup.getIsCheckNumbersAssigned() == 1) {
								this.buildExportClientDiskReport(invoiceGroup.getInvoiceGroupId(), clientDiskFromat,invoiceGroup.getEorId().longValue(),  preInvoiceAudit.getUserId());
							}
						} catch (Exception e) {
							commonDao.saveAPILog(methodName,"SubmitReportServiceImpl", "Exception Occurred : "+"for this invoice group Id"+invoiceGroupId +ExceptionUtils.getStackTrace(e), preInvoiceAudit.getUserId());
						}
					}
				}
			}
		}
		gtnCalculationService.saveInvoiceLog(invoiceGroupId, preInvoiceAudit.getUpdateUser(), "EndInvoiceReports");
		
		preInvoiceAudit.setIsFinalized(isFinalize);
		this.updateInvoiceReportName(preInvoiceAudit);
		if (!isAutomated) {
			gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, GtnConstants.PROCESSED);
		}
		return preInvoiceAudit;
	}


	@Override
	@Transactional (propagation = Propagation.NOT_SUPPORTED)
	public PreInvoiceAuditDto generateInvoicePacketReports(PreInvoiceAuditDto preInvoiceAudit, boolean isAutomated) throws Exception {
		
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String updateUser = preInvoiceAudit.getUpdateUser()+"";
		String step = "invpEmail";
		
		commonDao.saveAPILog(methodName,step,"SubmitReportImpl --> generateInvoicePacketReports  *Starts*",updateUser);
		
		Long invoiceGroupId = preInvoiceAudit.getInvoiceGroupId();
		InvoiceGroupDto invoiceGroup = gtnCalculationService.getInvoiceGroupById(invoiceGroupId);
		if (invoiceGroup == null) {
			commonDao.saveAPILog(methodName,step,"Invoice Group is null",updateUser);
			preInvoiceAudit.setErrorMessage("You must input valid Invoice Group");
			return preInvoiceAudit;
		}
		Integer eorId = preInvoiceAudit.getEorId();
	
		eorId = eorId != null && eorId != 0 ? eorId : invoiceGroup.getEorId();
		Integer projectId = preInvoiceAudit.getProjectId();
		projectId = projectId != null ?  projectId : invoiceGroup.getProjectId();
		Integer reportGroupId = null;
		Map<String, String> parameters;
		String collatedName;
		boolean splitReportsByCPJN = false;
		List<String> cpjnList = null;
			if (projectId != null) {
				// Fetch report group
				String errorMessage = null;
				if (preInvoiceAudit.getReportGroupId() == null || preInvoiceAudit.getReportGroupId() == 0) {
					List<Integer> reportGroupIdList = gtnCalculationService.getReportGroupByInvoiceGroupId(invoiceGroupId);
					if (reportGroupIdList != null && !reportGroupIdList.isEmpty()) {
						if (reportGroupIdList.size() == 1) {
							reportGroupId = reportGroupIdList.get(0);
						}else{
							errorMessage = "Print reports on invoice group " + invoiceGroupId + " has failed. Multiple Report Group found!";
						}
					}
				} else {
					reportGroupId = preInvoiceAudit.getReportGroupId();
				}
				
				if (reportGroupId == null) {
					// No report group
					if(errorMessage == null){
						errorMessage = "Print reports on invoice group " + invoiceGroupId + " has failed.  No Report Group found!";
					}
					preInvoiceAudit.setErrorMessage(errorMessage);
					commonDao.saveAPILog(methodName,step,errorMessage,updateUser);
				} else {
					// Invoice has report group set up. Execute reports based on order.
					commonDao.saveAPILog(methodName,step,"reportGroupId :: " + reportGroupId + " projectId : " +  projectId,updateUser);
					//logger.debug("reportGroupId :: " + reportGroupId + " projectId : " +  projectId);
					List<ReportGroupAutomationDetailDto> automationDetail = gtnCalculationService.getReportGroupAutomationDetailList(projectId, reportGroupId);
					
					if (automationDetail.size() == 0) {
						// If not reports set up under report group
						 errorMessage = "No reports are configured for idProject " + projectId + " - idReportGroup " + reportGroupId;
						preInvoiceAudit.setErrorMessage(errorMessage);
						commonDao.saveAPILog(methodName,step,errorMessage,updateUser);
						//logger.error(errorMessage);
					} else {
						
						parameters = new HashMap<String, String>();
						parameters.put("reportGroupId", reportGroupId + EMPTY_STRING);
						parameters.put("idProject", projectId + EMPTY_STRING);
						parameters.put("idInvoiceGroup", invoiceGroupId + EMPTY_STRING);
						parameters.put("pInvoiceGroup_to", invoiceGroupId + EMPTY_STRING);
						parameters.put("pInvoiceGroup_from", invoiceGroupId + EMPTY_STRING);
						parameters.put("peor", invoiceGroup.getEorId() + EMPTY_STRING);
						parameters.put("pUserId", preInvoiceAudit.getUserId() + EMPTY_STRING);
						parameters.put("pPrintParams", "false");
						parameters.put("pdfOnly", "1");
						parameters.put("userViewable", "0"); // default for the reports to be built to collated
						parameters.put("reportSubmitType", "Automatic");

						String exportDirectory = preInvoiceAudit.getExportDirectory();
						
						if (StringUtils.isBlank(exportDirectory)) {
							exportDirectory = eorDao.getExportDirectoryForEor(eorId);
						}
						parameters.put("eorExportDir", exportDirectory);
						List<Object[]> consolidatedReports = submitReportDao.adjestmentConsolidatedReportInfo(invoiceGroupId);
						//boolean isConsolidatedAndAdjustmentInvoice = false;
						if(consolidatedReports == null || consolidatedReports.isEmpty()) {
							List<PreInvoiceAuditDto> dataFromDbForReports = preInvoiceAuditDao.getInvoiceDataForReport(invoiceGroupId);
							String clientName = this.prepareClientName(dataFromDbForReports);
							String projectName = this.prepareProjectName(dataFromDbForReports);
							PreInvoiceAuditDto dataFromDbForReport  = null;
							if(!dataFromDbForReports.isEmpty()) {
								dataFromDbForReport  = dataFromDbForReports.get(0);
								if(dataFromDbForReports.size() > 1) {
									dataFromDbForReport.setBatchList(",");
								}
							}
							
							
							collatedName = ReportUtil.getCollatedNameNew(clientName, projectName, dataFromDbForReport.getInvoiceList(), false, dataFromDbForReport.getBatchList(), invoiceGroupId);
						} else {
//							isConsolidatedAndAdjustmentInvoice = true;
							collatedName = ReportUtil.getCollatedName(automationDetail.get(0).getProjectName(), invoiceGroupId, true);
						}
						if(collatedName.length() > 200) {
							collatedName = ReportUtil.getCollatedName(automationDetail.get(0).getProjectName(), invoiceGroupId, true);
						}
						//Updating Invoice report
						collatedName = "Auto_"+collatedName;
						preInvoiceAudit.setInvoiceRpName(collatedName);
						
						// The unique name for Collated Automatic report type is the collated name
						parameters.put("uniqFilename", collatedName);
						parameters.put("fileExt", "pdf");
						parameters.put("reportName", collatedName);
						parameters.put("idProject", projectId + EMPTY_STRING);
						parameters.put("isCrystal", "0");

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
						int groupCopies = automationDetail.get(0).getIsGroupInvoiceCopies();

						// Iterate through all reports
						for (ReportGroupAutomationDetailDto report : automationDetail) {						
							if ((invoiceGroup.getIsFinalized() == 0 && report.getIsEditCopies() == 1) 
									|| (invoiceGroup.getIsFinalized() == 1 && report.getIsInvoiceCopies() == 1)
									|| (report.getIsCheck() == 1 && invoiceGroup.getIsCheckNumbersAssigned() == 1)) {
								invoiceGroupReports.add(report);
							}
						}
						
						// Sanity check
						if (invoiceGroupReports.size() == 0) {
							String msg = "No Edit copies are configured for idProject " + projectId + " - reportGroupId " + reportGroupId;
							commonDao.saveAPILog(methodName,step,"No Edit copies are configured for idProject " + projectId + " - reportGroupId " + reportGroupId,updateUser);
							throw new RuntimeException(msg);
						}
						ReportEvent buildReportsEvent = new ReportEvent("'" + collatedName + "' Building Individual Reports");
						Map<String, ReportGroupAutomationDetailDto> finalReports = new LinkedHashMap<String, ReportGroupAutomationDetailDto>();
						int reportOrder = 5000;

						// Used to track and try/catch report problems only
						ReportGroupAutomationDetailDto report = new ReportGroupAutomationDetailDto();

						try {

							// Then do InvoiceGrp reports, but if group is run-by-cpjn, skip the run-by-cpjn reports
							for (ReportGroupAutomationDetailDto invoiceGroupReport : invoiceGroupReports) {
								String fileName = "";
								if ((invoiceGroupReport.getIsCheck() == 0) && (!splitReportsByCPJN || (invoiceGroupReport.getIsRunByCPJN() == 0))) {

									// if(report.getIsCrystal()==1){
									// fileName =
									// buildCrystalPDF(report,params,null,null);
									// }
									try	{
										if (invoiceGroupReport.getIsCrystal() == 1) {
											if (invoiceGroupReport.getReportName().equalsIgnoreCase("Alpha Deduction Register Report (AEG)")) {
												parameters.put("pAggregateBy", "Invoice");
											}
											fileName = executorWithTimeout(
													() -> buildCrystalPDF(invoiceGroupReport, parameters, null, isAutomated), "generateInvoicePacketReports -> buildCrystalPDF"
											);

										} else {
											fileName = executorWithTimeout(
													() -> buildJasperPDF(invoiceGroupReport, parameters, null, isAutomated, false), "generateInvoicePacketReports -> buildJasperPDF"
											);
										}
										finalReports.put(reportOrder + fileName, invoiceGroupReport);
									} catch (Exception e) {
										//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
										//logger.info(e.getLocalizedMessage());
										commonDao.saveAPILog(methodName,step,preInvoiceAudit.getInvoiceGroupId()+" : Report generation failed because of reason "+ExceptionUtils.getStackTrace(e),updateUser);
										continue;
									}
									
									reportOrder++;

								}
							}
							/* If the report group is run-by-CPJN, and there is a list of CPJNs from the gross, then do the run-by-CPJN reports. 
							 * Copy params for same reason as by-invoice.  
							 */
							
							Map<String, String> cpjnParams = ReportUtil.cloneParams(parameters);
							if (splitReportsByCPJN && cpjnList != null && cpjnList.size() > 0) {
								for (String cpjn : cpjnList) {
									for (ReportGroupAutomationDetailDto invoiceGroupReport : invoiceGroupReports) {
										report = invoiceGroupReport;
										String fileName = "";

										// for run-by-cpjn, loop around the reports, setting the cpjn param for each.
										if (report.getIsCheck() == 0 && report.getIsRunByCPJN() == 1) {
											try {
												fileName = executorWithTimeout(
														() -> buildJasperPDF(invoiceGroupReport, cpjnParams, cpjn, isAutomated, false), "generateInvoicePacketReports -> buildJasperPDF"
												);
												finalReports.put(reportOrder + fileName, invoiceGroupReport);
											} catch (Exception e) {
												//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
												//logger.info(e.getLocalizedMessage());
												commonDao.saveAPILog(methodName,step,preInvoiceAudit.getInvoiceGroupId()+" : Report generation failed because of reason "+e.getMessage(),updateUser);
												continue;
											}
											reportOrder++;
										}
									}

								}
							}

							// Do check reports last
							for (ReportGroupAutomationDetailDto invoiceGroupReport : invoiceGroupReports) {
								report = invoiceGroupReport;
								String fileName = "";

								if (report.getIsCheck() == 1) {
									try {
										if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Static Pay Period")) {
											parameters.put("pReportId", "1");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic -Semi-monthly")) {
											parameters.put("pReportId","2");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly")) {
											parameters.put("pReportId","3");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Mon-Sun)")) {
											parameters.put("pReportId","4");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly2")) {
											parameters.put("pReportId","5");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly (Sat-Fri)")) {
											parameters.put("pReportId","6");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly (Thurs-Wed)")) {
											parameters.put("pReportId","7");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly (Mon-Sun)")) {
											parameters.put("pReportId","8");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Thurs-Wed)")) {
											parameters.put("pReportId","9");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Biweekly2 (Mon-Sun)")) {
											parameters.put("pReportId","10");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Sat-Fri)")) {
											parameters.put("pReportId","11");
										} else if(report.getReportName().equalsIgnoreCase("Payroll Check Generic - Weekly (Tues-Mon)")) {
											parameters.put("pReportId","13");
										}
										fileName = executorWithTimeout(
												() -> buildJasperPDF(invoiceGroupReport, parameters, null, isAutomated, false), "generateInvoicePacketReports -> buildJasperPDF"
										);
										finalReports.put(reportOrder + fileName, invoiceGroupReport);
									} catch (Exception e) {
										logger.info(e.getLocalizedMessage());
										commonDao.saveAPILog(methodName,step,preInvoiceAudit.getInvoiceGroupId()+" : Report generation failed because of reason "+ExceptionUtils.getStackTrace(e),updateUser);
										continue;
									}
									reportOrder++;
								}
							}
						} catch (Exception e) {
							String msg = e.getMessage().isEmpty() ? e.toString() : e.getMessage();
							// All or nothing successful completion of all reports
							//logger.error(msg, e);
							commonDao.saveAPILog(methodName,step,msg,updateUser);
							throw new RuntimeException(msg);
						} finally {
							buildReportsEvent.setEndTime();
						}

						// Build the collated PDF document.
						ReportEvent buildCollated = new ReportEvent("'" + collatedName + "' Building Collated Report");
						
						commonDao.saveAPILog(methodName,step,"Building Collated Report",updateUser);
						
						//logger.info(collatedName+ "    *************** " + environment.getProperty("FILESERVER_OUTPATH"));
						File collatedFile = new File(environment.getProperty("FILESERVER_OUTPATH"), collatedName + ".pdf");
						FileOutputStream fos = null;
						FileInputStream fis = null;
						try {
							fos = new FileOutputStream(collatedFile);
							BufferedOutputStream bos = new BufferedOutputStream(fos);
							Document collatedPDF = new Document();
							PdfCopy pdfCopy = new PdfCopy(collatedPDF, bos);
							collatedPDF.open();
							for (int gc = 0; gc < groupCopies; gc++) {
								for (String keyName : finalReports.keySet()) {
									ReportGroupAutomationDetailDto autoRpt = finalReports.get(keyName);
									String rptFileName = keyName.substring(4);
									fis = new FileInputStream(environment.getProperty("FILESERVER_TMPPATH") + rptFileName);
									PdfReader pdfReader = new PdfReader(new BufferedInputStream(fis));
									int copies = autoRpt.getIsInvoiceCopies();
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

							commonDao.saveAPILog(methodName,step,preInvoiceAudit.getErrorMessage(),updateUser);
							//logger.error(ioe.toString(), ioe);

							return preInvoiceAudit;
						} catch (DocumentException e) {
							preInvoiceAudit.setErrorMessage(e.getLocalizedMessage());
							commonDao.saveAPILog(methodName,step,preInvoiceAudit.getErrorMessage(),updateUser);
							//logger.error(e.toString(), e);
							return preInvoiceAudit;
						} catch (Exception e) {
							preInvoiceAudit.setErrorMessage(e.getLocalizedMessage());
							commonDao.saveAPILog(methodName,step,preInvoiceAudit.getErrorMessage(),updateUser);
							//logger.error(e.toString(), e);
							return preInvoiceAudit;
						} finally {
							IOUtils.closeQuietly(fos);
							IOUtils.closeQuietly(fis);
							buildCollated.setEndTime();
						}
						commonDao.saveAPILog(methodName,step,"SubmitReportImpl --> generateInvoicePacketReports  *Ends*",updateUser);
						//logger.debug("invoiceGroupId : " + invoiceGroupId);
					}
				}
			}
		return preInvoiceAudit;
	}
	@Override
	public void updateInvoiceStatusAsQueue(Long invoiceGroupId, boolean isAutomated, Integer updatedUser, ProcessTypeEnum processTypeEnum) throws Exception {
		InvoiceGroupDto invoiceGroup = gtnCalculationService.getInvoiceGroupById(invoiceGroupId);
		if(invoiceGroup.getStatus().equals(GtnConstants.QUEUE) || invoiceGroup.getStatus().equals(GtnConstants.RUNNING)) {
			throw new Exception("Invoice is in running State in Queue");
		}
		// update invoice group status if it is generate report from the application
		if (!isAutomated) {
			gtnCalculationService.saveInvoiceLog(invoiceGroupId, updatedUser, processTypeEnum.name());
			gtnCalculationService.updateInvoiceGroupStatus(invoiceGroupId, GtnConstants.QUEUE);
		}
	}
	

	private String prepareProjectName(List<PreInvoiceAuditDto> dataFromDbForReports) {
		List<Integer> projectIds  = new ArrayList<Integer>();
		HashMap<String,String> map = new HashMap<>();
		for (PreInvoiceAuditDto preInvoiceAuditDto : dataFromDbForReports) {
			if(!map.containsKey(String.valueOf(preInvoiceAuditDto.getProjectId())) && !projectIds.contains(preInvoiceAuditDto.getProjectId())) {
				projectIds.add(preInvoiceAuditDto.getProjectId());
				map.put(String.valueOf(preInvoiceAuditDto.getProjectId()), preInvoiceAuditDto.getProjectName());
				////System.out.println(" data debug proj :: " +String.valueOf(preInvoiceAuditDto.getProjectId()) + "         " +  preInvoiceAuditDto.getProjectName());
			}
		}
		Collections.sort(projectIds);
		
		return this.commaSeperatedStringByList(projectIds, map);
	}

	private String commaSeperatedStringByList(List<Integer> clientIds, HashMap<String,String> map ) {
		String namesStr = "";
		for(Integer name : clientIds)
		{
			if(namesStr.length() > 0) {
				namesStr = namesStr+","+map.get(String.valueOf(name));
			} else {
				namesStr = namesStr+map.get(String.valueOf(name));
			}
		}
		////System.out.println("Prepared name   : " +namesStr.toString() );
		return namesStr;
	}

	private String prepareClientName(List<PreInvoiceAuditDto> dataFromDbForReports) {
		List<Integer> clientIds  = new ArrayList<Integer>();
		HashMap<String,String> map = new HashMap<>();
		for (PreInvoiceAuditDto preInvoiceAuditDto : dataFromDbForReports) {
			if(!map.containsKey(String.valueOf(preInvoiceAuditDto.getClientId()))) {
				clientIds.add(preInvoiceAuditDto.getClientId());
				map.put(String.valueOf(preInvoiceAuditDto.getClientId()), preInvoiceAuditDto.getClientName());
				////System.out.println(" data debug :: " +String.valueOf(preInvoiceAuditDto.getClientId()) + "         " +  preInvoiceAuditDto.getClientName());
			}
		}
		Collections.sort(clientIds);
		return this.commaSeperatedStringByList(clientIds, map);
	}

	private String buildJasperPDF(ReportGroupAutomationDetailDto report, Map<String, String> parameters, String cpjNum, boolean isAutomated, boolean isConsolidatedAndAdjustmentInvoice) throws Exception {
		String fileName = report.getFileName(); // file system name xxxx.yyy
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		String uniqFilename = null;
		checkInterrupted("buildJasperPDF-Start",parameters);
		if(fileName != null && fileName.toLowerCase().contains("batch") && !isConsolidatedAndAdjustmentInvoice) {
			uniqFilename = getGroupFilenameForBatchEntry(fileName, parameters.get("idInvoiceGroup"), cpjNum);
			if(uniqFilename.length() > 200) {
				uniqFilename = getGroupFilename(fileName, parameters.get("idInvoiceGroup"), cpjNum);
			}
		} else {
			uniqFilename = getGroupFilename(fileName, parameters.get("idInvoiceGroup"), cpjNum);
		}
		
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
		parameters.put("reportId", report.getReportId() + EMPTY_STRING);
		parameters.put("pIsGtnProcess", "true");
		parameters.put("pIsGTN", "true");
		parameters.put("idCrystal", "0");
		parameters.put("fileExt", "jprint");
		ReportAuditDto auditRowDto = AuditReportUtil.buildInitialAuditRow(parameters);
		// This is an intermediate file not visible to the user so override the
		// default setting
		boolean userViewable = auditRowDto.isUserViewable();
		auditRowDto.setUserViewable(false);
		auditRowDto = gtnCalculationService.saveReportAuditRow(auditRowDto);
		parameters.put("reportAuditId", auditRowDto.getReportAuditId() + EMPTY_STRING);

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
					if(reportName.equalsIgnoreCase("Monthly Union Report")) {
						if(param.getName().equalsIgnoreCase("pShowAdjustment")) {
							if("true".equalsIgnoreCase(value.trim())) {
								value="1";
							}else {
								value="0";
						}
					}
						
				}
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
				dataSource = (DataSource) context.lookup("java:comp/env/jdbc/capspaySubmitReport");
			} else {
				dataSource = (DataSource) context.lookup("java:comp/env/jdbc/capspayReport");
			}			
			con = dataSource.getConnection();

			con.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
			con.setReadOnly(true);
			//con.setNetworkTimeout(executorService, ApplicationConstants.REPORT_TIMEOUT_MILLISECONDS);// JTDS driver won't support this
			
			String printFile = uniqFilename + ".jprint";
			try {
				checkInterrupted("buildJasperPDF-BeforeFill",parameters);
				JasperFillManager.fillReportToFile(sourceFile.getAbsolutePath(), environment.getProperty("FILESERVER_TMPPATH") + printFile, fillParams, con);
			} catch (Exception e) {
				String msg = e + " during JasperFillManager.fillReportToFile() for report " + report.getReportName() + " in idReportGroup " + report.getReportGroupId();
				logger.error("************************* JASPER FILL MANAGER ERROR !!! ****************************");
				logger.error(msg);
				commonDao.saveAPILog("buildJasperPDF","Catch Block",ExceptionUtils.getStackTrace(e),parameters.get("pUserId"));
				if (auditRowDto != null && auditRowDto.getReportAuditId() != null) {
					auditRowDto.setException(ExceptionUtils.getStackTrace(e));
					auditRowDto.setError(true);
				}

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
			deleteParams.put("reportAuditId", auditRowDto.getReportAuditId() + EMPTY_STRING);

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
			File fileCheck = new File(environment.getProperty("FILESERVER_TMPPATH"), pdfFile.getName());			
			logger.info(" does "+pdfFile.getName()+" exist ? : "+fileCheck.exists());
			if(fileCheck.exists()) {
				logger.info(pdfFile.getName()+" file exists and size of the file is "+FileUtils.sizeOf(fileCheck)+" bytes");
			}
			// Delete the intermediate .jprint
			FileUtils.deleteQuietly(jprintFile);
			gtnCalculationService.removeAuditRowById(deleteParams);

			// Log the new PDF file
			auditRowDto.setCreatedOn(startPdf.getEndTime().toDate());
			//auditRowDto.setBuildElapTime(new Time(startPdf.elapsedMilliSeconds()));
			Date reportStart = jasperEvents.peekFirst().getStartTime().toDate();
			Date reportEnd = jasperEvents.peekFirst().getEndTime().toDate();
			//calculate elapsed time
			long elapsedMilliSeconds = reportEnd.getTime() - reportStart.getTime();

			Time elapsedTotalTime = new Time(elapsedMilliSeconds- TimeZone.getDefault().getRawOffset());
			auditRowDto.setBuildElapTime(elapsedTotalTime);

			checkInterrupted("buildJasperPDF-End",parameters);
			logger.info("Report Generation completed for " + reportName);
			// auditRowDto = gtnCalculationService.saveReportAuditRow(auditRowDto);
		} catch (Exception e) {
			if (auditRowDto != null && auditRowDto.getReportAuditId() != null) {
				auditRowDto.setException(ExceptionUtils.getStackTrace(e));
				auditRowDto.setError(true);
			}
			throw new RuntimeException(e);
		} finally {

			try {
				if (con != null && !con.isClosed()) {
					con.close();
				}
			} catch (Exception e) {
				logger.error(e.getMessage());
				if (auditRowDto != null && auditRowDto.getReportAuditId() != null) {
					auditRowDto.setException(ExceptionUtils.getStackTrace(e));
					auditRowDto.setError(true);
				}
				commonDao.saveAPILog(methodName,"Generate Reports",ExceptionUtils.getStackTrace(e),null);
			}

			buildStart.setEndTime();
			auditRowDto.setReportCompleteDatetime(jasperEvents.peekFirst().getEndTime().toDate());
			//auditRowDto.setBuildElapTime(new Time(jasperEvents.peekFirst().elapsedMilliSeconds()));
			Date reportStart = jasperEvents.peekFirst().getStartTime().toDate();
			Date reportEnd = jasperEvents.peekFirst().getEndTime().toDate();
			//calculate elapsed time
			long elapsedMilliSeconds = reportEnd.getTime() - reportStart.getTime();
			Time elapsedTotalTime = new Time(elapsedMilliSeconds- TimeZone.getDefault().getRawOffset());
			auditRowDto.setBuildElapTime(elapsedTotalTime);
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
		auditRowDto = gtnCalculationService.saveReportAuditRow(auditRowDto);
		return uniqFilename + ".pdf";
	}

	private String buildCrystalPDF(ReportGroupAutomationDetailDto report, Map<String, String> parameters, String cpjNum, boolean isAutomated) throws Exception {

		String fileName = report.getFileName(); 
		String uniqFilename = getGroupFilename(fileName, parameters.get("idInvoiceGroup"), cpjNum);
		parameters.put("uniqFilename", uniqFilename);
		String reportName = report.getReportName(); // name of the report
		checkInterrupted("buildCrystalPDF-Start",parameters);
		Deque<ReportEvent> crystalEvents = new ArrayDeque<ReportEvent>();
		ReportEvent buildStart = new ReportEvent("'" + reportName + "' Build Start");
		crystalEvents.add(buildStart);

		if (cpjNum != null) {
			parameters.put("pCPJob_from", cpjNum);
			parameters.put("pCPJob_to", cpjNum);
		}

		parameters.put("reportName", reportName);
		parameters.put("reportId", report.getReportId() + EMPTY_STRING);
		parameters.put("pIsGtnProcess", "true");
		parameters.put("pIsGTN", "true");
		parameters.put("idCrystal", "1");
		parameters.put("fileExt", "pdf");
		ReportAuditDto auditRowDto = AuditReportUtil.buildInitialAuditRow(parameters);
		// This is an intermediate file not visible to the user so override the
		// default setting
		auditRowDto.setUserViewable(false);
		auditRowDto = gtnCalculationService.saveReportAuditRow(auditRowDto);
		parameters.put("reportAuditId", auditRowDto.getReportAuditId()+ EMPTY_STRING);

		File sourceFile = new File(environment.getProperty("FILESERVER_RPTPATH"), fileName);
		if (!sourceFile.exists()) {
			String msg = "Report " + reportName + " cannot be found on the server. " + "Please be sure it has been compiled and placed on the server.";
			throw new FileNotFoundException(msg);
		}

		logger.info("Report Generation started for " + reportName);
		Connection con = null;
		InputStream is = null;
		ReportClientDocument reportClientDocument = null;
		FileOutputStream fos = null;
		try {
			ReportEvent fileRead = new ReportEvent("'" + reportName + "' file load and build to JasperReport - JRLoader.loadObject("+ fileName + ")");
			crystalEvents.add(fileRead);

			if (crystalSchema == null) {
				Context context = new InitialContext();
				DataSource dataSource = (DataSource) context.lookup("java:comp/env/jdbc/capspaySubmitReport");
				con = dataSource.getConnection();
				con.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
				con.setReadOnly(true);
				//con.setNetworkTimeout(executorService, ApplicationConstants.REPORT_TIMEOUT_MILLISECONDS); // JTDS driver won't support this
				crystalSchema = con.getMetaData().getURL();
			}
			reportClientDocument = new ReportClientDocument();
			reportClientDocument.setReportAppServer(ReportClientDocument.inprocConnectionString);
			reportClientDocument.open(sourceFile.getAbsolutePath(), OpenReportOptions._openAsReadOnly);
			ReportEvent paramFill = new ReportEvent("'" + reportName + "' read and build params");
			crystalEvents.add(paramFill);
			DatabaseController databaseController = reportClientDocument.getDatabaseController();
			Tables tables = databaseController.getDatabase().getTables();
			
			for (int i = 0; i < tables.size(); i++) {
				ITable originalTable = tables.getTable(i);
				IConnectionInfo tInfo = originalTable.getConnectionInfo();
				originalTable.setName(originalTable.getName());
				originalTable.setAlias(originalTable.getAlias());

				PropertyBag nuBag = new PropertyBag();
				nuBag.put("JNDI Datasource Name", "capspaySubmitReport");
				nuBag.put("JNDI Initial Context", "java:/comp/env/jdbc");
				nuBag.put("Trusted_Connection", "b(true)");
				nuBag.put("Integrated Security", false);
				nuBag.put("URI", "net.sourceforge.jtds.jdbc.Driver");
				nuBag.put("Database Class Name", "net.sourceforge.jtds.jdbc.Driver");
				nuBag.put("Use JDBC", "false");
				nuBag.put("Server Type", "JDBC (JNDI)");
				nuBag.put("Database DLL", "crdb_jdbc.dll");

				tInfo.setKind(ConnectionInfoKind.SQL);
				tInfo.setAttributes(nuBag);

				String qName = originalTable.getQualifiedName();
				qName = crystalSchema.substring(crystalSchema.lastIndexOf("=") + 1, crystalSchema.length()) + qName.substring(qName.indexOf("."), qName.length());

				// replace dbo schema to .CapsPay. schema
				if (qName.contains(".dbo.")) {
					qName = qName.replace(".dbo.", ".CapsPay.");
				} else {
					qName = qName.substring(0, qName.indexOf(".")) + ".CapsPay" + qName.substring(qName.indexOf("."));
				}

				originalTable.setQualifiedName(qName);

				originalTable.setConnectionInfo(tInfo);
				databaseController.setTableLocation(originalTable,
						tables.getTable(i));
			}
			reportClientDocument.verifyDatabase();

			ParameterFieldController parameterFieldController = reportClientDocument.getDataDefController().getParameterFieldController();
			ITable table = reportClientDocument.getDatabase().getTables().get(0);
			for (IParameterField param : ((IProcedure) table).getParameters()) {
				String pName = param.getName();
				// All params are String at the moment... no need to coerce.
				String val = parameters.get(pName);
				if (pName.startsWith("@")) {
					val = parameters.get(pName.substring(1));
				} else {
					val = parameters.get(pName);
				}
				if (val != null)
					val = val.equalsIgnoreCase("true") ? "1" : val.equalsIgnoreCase("false") ? "0" : val;

				parameterFieldController.setCurrentValue("", pName, val);
			}
			paramFill.setEndTime();
			try {
				ReportEvent buildPdf = new ReportEvent("'" + reportName+ "' build PDF image to memory");
				checkInterrupted("buildCrystalPDF-BeforeBuildPdf",parameters);
				crystalEvents.add(buildPdf);
				is = new BufferedInputStream(reportClientDocument.getPrintOutputController().export(ReportExportFormat.PDF), 2048);
				reportClientDocument.close();
				buildPdf.setEndTime();

				ReportEvent outputPdf = new ReportEvent("'" + reportName+ "' output PDF image to file");
				crystalEvents.add(outputPdf);
				String printFile = uniqFilename + ".pdf";
				fos = new FileOutputStream(environment.getProperty("FILESERVER_OUTPATH")+ printFile);
				byte[] bytes = new byte[1024];
				int bytesRead;
				while ((bytesRead = is.read(bytes)) != -1) {
					fos.write(bytes, 0, bytesRead);
				}
				fos.flush();
				outputPdf.setEndTime();
				checkInterrupted("buildCrystalPDF-End",parameters);
			} catch (Exception e) {
				if (auditRowDto != null && auditRowDto.getReportAuditId() != null) {
					auditRowDto.setException(ExceptionUtils.getStackTrace(e));
					auditRowDto.setError(true);
				}
				logger.error("Exception in class "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
		} catch (Exception e) {
			if (auditRowDto != null && auditRowDto.getReportAuditId() != null) {
				auditRowDto.setException(ExceptionUtils.getStackTrace(e));
				auditRowDto.setError(true);
			}
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}finally {
			IOUtils.closeQuietly(fos);
			if (reportClientDocument != null) {
				try {
					reportClientDocument.close();
				} catch (Exception e) {
					logger.error("Error closing report document", e);
				}
			}
			if (con != null) {
				try {
					con.close();
				} catch (Exception e) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}
		}
		auditRowDto= gtnCalculationService.saveReportAuditRow(auditRowDto);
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
			List<PointZeroDto> pointZeroDtoList = submitReportDao.getPointZeroData(batchId);
			if (pointZeroDtoList != null && pointZeroDtoList.size() > 0) {
				pointZeroFile = new File(filePath, fileName);
				FileOutputStream outputStream = new FileOutputStream(pointZeroFile.getCanonicalPath());
				for (PointZeroDto pointZeroDto : pointZeroDtoList) {
					String line = "\"" + pointZeroDto.getAicpCode() + "\",\"" + pointZeroDto.getEmployeeName() + "\",\"" + pointZeroDto.getPo() + "\",\"" + pointZeroDto.getPAndW() + "\"," + pointZeroDto.getOtBasedOnHrs() + "," + pointZeroDto.getNumDays() + "," + pointZeroDto.getDailyRate() + "," + pointZeroDto.getOt150Hrs() + "," + pointZeroDto.getOt200Hrs() + "," + pointZeroDto.getOt300Hrs() + "," + pointZeroDto.getMiscTax() + "," + pointZeroDto.getMiscNonTax() + "\n";
					outputStream.write(line.getBytes());
				}
				outputStream.close();
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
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
	
	private String getGroupFilenameForBatchEntry(String fileName, String invoiceGroupId, String cpjNum)throws Exception {
		logger.info("getGroupFilenameForBatchEntry : {} " , fileName);
		String reportNameFromDB = null;
		Long invoiceGroupIdLong = Long.parseLong(invoiceGroupId);
		if(fileName.toLowerCase().contains("client")) {
			reportNameFromDB = invoiceDao.getReportNameByInvoiceGrpId(invoiceGroupIdLong, ApplicationConstants.CLIENT_BATCH_ENTRY);
		} else {
			reportNameFromDB = invoiceDao.getReportNameByInvoiceGrpId(invoiceGroupIdLong, ApplicationConstants.BATCH_ENTRY);
		}
		
		String finalStr = null;
		if(reportNameFromDB == null || reportNameFromDB.trim().isEmpty()) {
			List<PreInvoiceAuditDto> dataFromDbForReports = preInvoiceAuditDao.getInvoiceDataForReport(invoiceGroupIdLong);
			PreInvoiceAuditDto dataFromDbForReport  = null;
			boolean isMultipleBatches = false;
			String projName = null;
			String clNam = null;
			if(!dataFromDbForReports.isEmpty()) {
				dataFromDbForReport  = dataFromDbForReports.get(0);
				projName = this.prepareProjectName(dataFromDbForReports);
				clNam = this.prepareClientName(dataFromDbForReports);
				
				if(dataFromDbForReports.size() > 1 || dataFromDbForReport.getBatchList().contains(",")) {
					isMultipleBatches = true;
				}
			}
			
			StringBuilder name = new StringBuilder(clNam.replaceAll("[^a-zA-Z0-9 ]", " "));
			String clientOrBatch = null;
			if(fileName.toLowerCase().contains("client")) {
				clientOrBatch = "_CLIENTAUDIT_";
			} else {
				clientOrBatch = "_BATCHAUDIT_";
			}
			//String finalStr = name.toString().replaceAll("[^a-zA-Z0-9 ]", " ");
			 projName = projName.replaceAll("[^a-zA-Z0-9 ]", " ");
			
			if(isMultipleBatches) {
				name.append("_").append(projName).append(clientOrBatch).append(dataFromDbForReport.getInvoiceList()).append("_").append(invoiceGroupId);
			} else {
				name.append("_").append(projName).append(clientOrBatch).append(dataFromDbForReport.getInvoiceList()).append("_").append(dataFromDbForReport.getBatchList());
			}
			//String finalStr = name.toString().replaceAll("[^\\d|^\\w]", " ");
			 finalStr = name.toString().replaceAll(" +", " ");
		} else {
			finalStr = reportNameFromDB;
		}
		
		
		return finalStr;
	}

	/************
	 * | UTILITY FUNCTIONS...
	 * 
	 * @param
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		} catch (IllegalAccessException e) {
			logger.error(e.getLocalizedMessage(), e);
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
		return null;
	}

	public Integer getReportAuditIdByFuzzyName(Integer invoiceGroupId) {
		logger.info("SubmitReportServiceImpl -> getReportAuditIdByFuzzyName");
		String reportName =  ReportCollatedNameType.EDIT.name()+"_"+invoiceGroupId;
		String fuzzyName = "%"+reportName;
		return submitReportDao.getReportAuditIdByFuzzyName(fuzzyName);
	}
	
	
	/**
	 * This method is used to fetch the adjustments consolidated files 
	 */
	@Override
	public ReportAuditDto getReportAuditDataByFuzzyName(Integer invoiceGroupId)throws Exception  {
		logger.info("SubmitReportServiceImpl -> getReportAuditDataByFuzzyName");
		String reportName =  ReportCollatedNameType.EDIT.name()+"_"+invoiceGroupId;
		String fuzzyName = "%"+reportName;
		ReportAuditDto reportAuditDto = submitReportDao.getReportAuditDataByFuzzyName(fuzzyName);
		PreInvoiceAuditDto dataFromDbForReport = this.getPreInvoiceAuditInfoByInvoiceGrp(invoiceGroupId);
		this.checkFileExistOrNot(reportAuditDto.getFileName(), invoiceGroupId, dataFromDbForReport);
		return reportAuditDto;
	}
	
	/**
	 * This method is used to check Adjustments Consolidated InvoiceData
	 */
	@Override
	public boolean IsAdjustmentsConsolidatedInvoiceData(Integer invoiceGrpId) throws Exception {
		List<Object[]> data = submitReportDao.adjestmentConsolidatedReportInfo(invoiceGrpId.longValue());
		if(data != null && !data.isEmpty()) {
			return true;
		} else {
			return false;
		}
	}
	
	/**
	 * This method is used to fetch pre-invoice display reports  
	 */
	@Override
	public Map<String, Object> getReportAuditIdByFuzzyNameForPreinvoice(String invoiceNumber, String batchNumber, Integer invoiceGroupId, String reportName) throws Exception {
		logger.info("SubmitReportServiceImpl -> getReportAuditIdByFuzzyNameForPreinvoice" + invoiceNumber +  " , " + batchNumber);

		logger.info("SubmitReportServiceImpl -> getReportAuditIdByFuzzyName" + invoiceNumber +  " , " + batchNumber);
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "fetchReport", "get report for invgrp: "+invoiceGroupId+" and batchNumber: "+batchNumber,null);
		Map<String, Object> map = new HashMap<String, Object>();
		if(reportName.equalsIgnoreCase("Pre Invoice Audit")) {
			reportName = this.prepareReportNameByType(reportName, invoiceGroupId.toString());
		}
		map.put("REPORT_NAME", reportName);
		commonDao.saveAPILog(methodName, "checkFileExistOrNot", "before checkFileExistOrNot for invgrp: "+invoiceGroupId,null);
		this.checkFileExistOrNot(reportName, invoiceGroupId, null);
		commonDao.saveAPILog(methodName, "checkFileExistOrNot", "after checkFileExistOrNot for invgrp: "+invoiceGroupId,null);
		return map;
	}
	
	private PreInvoiceAuditDto  checkFileExistOrNot(String reportNameByInvoiceGrpName, Integer invoiceGroupId, PreInvoiceAuditDto dataFromDbForReport) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "FileExistOrNot", "entry into checkFileExistOrNot : "+(reportNameByInvoiceGrpName+ ".pdf"),null);
		if(reportNameByInvoiceGrpName.contains("%")) {
			reportNameByInvoiceGrpName = reportNameByInvoiceGrpName.replace("%", "");
		}
		File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), reportNameByInvoiceGrpName+ ".pdf");
		PreInvoiceAuditDto  preInvoiceAuditDto = null;
		if (resultFile.exists() && resultFile.canRead() && resultFile.length() != 0) {
			
			commonDao.saveAPILog(methodName, "FileExistOrNot", "File exist with data "+resultFile,null);
		} else {
			commonDao.saveAPILog(methodName, "FileExistOrNot", "File not exist for invgrpid: "+invoiceGroupId,null);
			List<PreInvoiceAuditDto> dataFromDbForReports1 = preInvoiceAuditDao.getInvoiceDataForReport(invoiceGroupId.longValue());
			if(!dataFromDbForReports1.isEmpty()) {
				commonDao.saveAPILog(methodName, "FileExistOrNot", "before generating reports for invgrpId: "+invoiceGroupId,null);
				preInvoiceAuditDto = this.generateReports(dataFromDbForReports1.get(0), false);
				commonDao.saveAPILog(methodName, "FileExistOrNot", "after generating reports for invgrpId: "+invoiceGroupId,null);
			}
		}
		return preInvoiceAuditDto;
	}
	
	private PreInvoiceAuditDto getPreInvoiceAuditInfoByInvoiceGrp(Integer invoiceGroupId) throws Exception {
		List<PreInvoiceAuditDto> dataFromDbForReports = preInvoiceAuditDao.getInvoiceDataForReport(invoiceGroupId.longValue());
		PreInvoiceAuditDto dataFromDbForReport  = null;
		if(!dataFromDbForReports.isEmpty()) {
			String clientName = this.prepareClientName(dataFromDbForReports);
			String projectName = this.prepareProjectName(dataFromDbForReports);
			dataFromDbForReport  = dataFromDbForReports.get(0);
			if(dataFromDbForReports.size() > 1) {
				dataFromDbForReport.setBatchList(",");
			}
			dataFromDbForReport.setClientName(clientName);
			dataFromDbForReport.setProjectName(projectName);
		}
		return dataFromDbForReport;
	}

	/**
	 * This method is used to fetch invoice display reports  
	 */
	@Override
	public Map<String, Object> getReportAuditIdByFuzzyNameForInvoice(String invoiceNumber, String batchNumber, Integer invoiceGroupId, String reportName)throws Exception {
		Map<String, Object> map = new HashMap<String, Object>();
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		if(reportName.equalsIgnoreCase("Invoice Report")) {
			 reportName = this.prepareReportNameByType(reportName, invoiceGroupId.toString());
		 }
			map.put("REPORT_NAME", reportName);
		commonDao.saveAPILog(methodName, "checkReportFileExistOrNot", "before checkReportFileExistOrNot for invgrp:"+invoiceGroupId,null);
		this.checkFileExistOrNot(reportName, invoiceGroupId, null);
		commonDao.saveAPILog(methodName, "checkReportFileExistOrNot", "after checkReportFileExistOrNot for invgrp:"+invoiceGroupId,null);

		return map;
	}

	/**
	 * This method is used to fetch batch entry / client batch entry  display reports  old
	 */
	@Override
	public Integer getBatchEntryAuditIdByFuzzyName(Long invoiceGroupId, String reportName) {
		logger.info("SubmitReportServiceImpl -> getBatchEntryAuditIdByFuzzyName");
		String fuzzyName =  reportName.contains("Client") ? "client_batch_entry_audit%" : "batch_entry_audit%";
		fuzzyName = fuzzyName +"_edit_"+invoiceGroupId;
		return submitReportDao.getBatchEntryAuditRowByFuzzyName(fuzzyName);
	}
	
	@Override
	public ReportAuditDto getBatchEntryAuditDataByFuzzyName(Long invoiceGroupId, String reportName) throws Exception {
		System.out.println("SubmitReportServiceImpl -> getBatchEntryAuditDataByFuzzyName");	
		String fuzzyName = null;
		if(reportName.equalsIgnoreCase("Batch Entry Audit")  || reportName.equalsIgnoreCase("Client Batch Entry Audit")) {
			fuzzyName = reportName.contains("Client") ? "client_batch_entry_audit%" : "batch_entry_audit%";
			fuzzyName = fuzzyName +"_edit_"+invoiceGroupId;
		}else
		{
			fuzzyName = reportName;
		}
		Integer auditId = submitReportDao.getBatchEntryAuditRowByFuzzyName(fuzzyName);
		PreInvoiceAuditDto dataFromDbForReport = this.getPreInvoiceAuditInfoByInvoiceGrp(invoiceGroupId.intValue());
		//fuzzyName = fuzzyName.replace("%", "");
		this.checkFileExistOrNot(fuzzyName, invoiceGroupId.intValue(), dataFromDbForReport);
		ReportAuditDto reportAuditDto = new ReportAuditDto();
		reportAuditDto.setReportAuditId(auditId);
		return reportAuditDto;
	}
	/**
	 * This method is used to fetch batch entry display reports  new
	 */
	@Override
	public Map<String, Object> getBatchEntryAuditIdByFuzzyNameNew(Long invoiceGroupId, String reportName) throws Exception {
		System.out.println("SubmitReportServiceImpl -> getBatchEntryAuditIdByFuzzyNameNew");
		String fuzzyName = null;
		if(reportName.equalsIgnoreCase("Batch Entry Audit")  || reportName.equalsIgnoreCase("Client Batch Entry Audit")) {
			fuzzyName = prepareReportNameByType(reportName, invoiceGroupId.toString());
		}else
		{
			fuzzyName = reportName;
		}
		Map<String, Object> map = new HashMap<String, Object>();
		if(fuzzyName.length() > 200) {
			System.out.println("Old format file name more than 200 chars");
			String dataName =  reportName.contains("Client") ? "client_batch_entry_audit%" : "batch_entry_audit%";
			fuzzyName = getGroupFilename(dataName, String.valueOf(invoiceGroupId), null);
			map.put("REPORT_NAME", fuzzyName);
			map.put("REPORT_LENGTH_EXCEEDED", "TRUE");
		} else {
			map.put("REPORT_NAME", fuzzyName);
		}
		this.checkFileExistOrNot(fuzzyName, invoiceGroupId.intValue(), null);		
		return map;
	}
	
	public Integer getCheckStubReportId (Long checkNumber) {
		logger.info("SubmitReportServiceImpl -> getCheckStubReportId");
		return submitReportDao.getCheckStubReportId(checkNumber);
	}
	
	public Integer getReportId (String reportCode) {
		logger.info("SubmitReportServiceImpl -> getReportId");
		return submitReportDao.getReportId(reportCode);
	}
	
	
	@Override
	public void exportReportToClientDisk(List<PrintJobDto> printJobs, HttpServletResponse response, Boolean isPreInvoice) throws Exception {
		
		String userName = printJobs.get(0).getUserName();
		List<Long> invalidInvoices = new ArrayList<>();
		for (PrintJobDto job : printJobs) {
			String rptExt = "";
			Map<String, Object> map = null;
			if ("btnExportPayrollUploads".equalsIgnoreCase(job.getRequestFrom())) {
				rptExt = isDiskFormatAvailable(job.getClientId(), job.getProjectId());
			}
			if (isPreInvoice != null && isPreInvoice == true) {
				map = this.getReportAuditIdByFuzzyNameForPreinvoice(job.getInvoiceList(), job.getBatchList(), (int) job.getInvoiceGroupId(), job.getInvoiceRptName());
			} else {
				map = this.getReportAuditIdByFuzzyNameForInvoice(job.getInvoiceList(), job.getBatchList(), (int) job.getInvoiceGroupId(), job.getInvoiceRptName());
			}

			if (map != null && !map.isEmpty()) {
				File reportFile = displayReport(map.get("REPORT_NAME").toString(), job.getUserId(), job.getInvoiceNumber(), job.getRequestFrom(), job.getEorId(), response, rptExt, job, true);
				if("InvalidFile".equals(reportFile.getName())){
					invalidInvoices.add(job.getInvoiceNumber());
					continue;
				}
				File clientAuditReportFile = null;
				File clientBatchEntryAuditReportFile = null;

				if (isPreInvoice != null && isPreInvoice) {
					if (reportFile.getAbsolutePath().contains("PREINVOICE")) {
						String clientBatchEntry = reportFile.getAbsolutePath().replace("PREINVOICE", "CLIENTAUDIT");
						String batchAudit = reportFile.getAbsolutePath().replace("PREINVOICE", "BATCHAUDIT");
						clientAuditReportFile = new File(clientBatchEntry);
						clientBatchEntryAuditReportFile = new File(batchAudit);
					} else if (reportFile.getAbsolutePath().contains("INVOICE")) {
						String clientBatchEntry = reportFile.getAbsolutePath().replace("INVOICE", "CLIENTAUDIT");
						String batchAudit = reportFile.getAbsolutePath().replace("INVOICE", "BATCHAUDIT");
						clientAuditReportFile = new File(clientBatchEntry);
						clientBatchEntryAuditReportFile = new File(batchAudit);
					}

				}
				if (reportFile != null && reportFile.canRead()) {
					List<String> invoiceList = submitReportDao.getInvoiceNumberByIg(job.getInvoiceGroupId());
					try {
						File dir = null;
						if (userName != null) {
							userName = sanitizePathTraversal(userName);
						}
						String invoice = null;
						String clientAuditReportFileName = null;
						String clientBatchEntryAuditReportFileName = null;
						if (!(invoiceList.isEmpty()) && invoiceList.get(0) != null) {
							invoice = sanitizePathTraversal(invoiceList.get(0));
						}
						if (clientAuditReportFile != null && clientAuditReportFile.canRead()) {
							clientAuditReportFileName = sanitizePathTraversal(clientAuditReportFile.getName());
						}
						if (clientBatchEntryAuditReportFile != null && clientBatchEntryAuditReportFile.canRead()) {
							clientBatchEntryAuditReportFileName = sanitizePathTraversal(clientBatchEntryAuditReportFile.getName());
						}
						if (job.getEorId() == 1) {
							dir = new File(environment.getProperty("MOUNT_PATH") + "caps/" + userName);
						} else {
							dir = new File(environment.getProperty("MOUNT_PATH") + "pai/" + userName);
						}
						if (dir != null && !dir.exists()) {
							dir.mkdirs();
						}
						if (isPreInvoice != null && isPreInvoice) {
							Files.copy(reportFile.toPath(), (new File(dir.getCanonicalPath() + "/" + reportFile.getName())).toPath(), StandardCopyOption.REPLACE_EXISTING);
						} else {

							if ("btnExportPayrollUploads".equalsIgnoreCase(job.getRequestFrom())) {
                                File file = null;
                                if (reportFile.getName().contains("A")) {
                                    String fileName = reportFile.getName();
                                    String nameWithoutExtension  =  fileName.contains(".")
                                            ? fileName.substring(0, fileName.lastIndexOf('.'))
                                            : fileName;
                                     file = new File(dir.getCanonicalPath() + File.separator + nameWithoutExtension + "." + rptExt);
                                } else {
                                     file = new File(dir.getCanonicalPath() + File.separator + invoice + "." + rptExt);
                                }
								if(reportFile.exists()){
									Files.copy(reportFile.toPath(), file.toPath(), StandardCopyOption.REPLACE_EXISTING);
								}else{
									invalidInvoices.add(job.getInvoiceNumber());
								}
							} else {
								Files.copy(reportFile.toPath(), (new File(dir.getCanonicalPath() + File.separator + invoice + ".pdf")).toPath(), StandardCopyOption.REPLACE_EXISTING);
							}
						}

						if (clientAuditReportFile != null && clientAuditReportFile.canRead()) {
							Files.copy(clientAuditReportFile.toPath(), (new File(dir.getCanonicalPath() + "/" + clientAuditReportFileName)).toPath(), StandardCopyOption.REPLACE_EXISTING);
						}

						if (clientBatchEntryAuditReportFile != null && clientBatchEntryAuditReportFile.canRead()) {
							Files.copy(clientBatchEntryAuditReportFile.toPath(), (new File(dir.getCanonicalPath() + "/" + clientBatchEntryAuditReportFileName)).toPath(), StandardCopyOption.REPLACE_EXISTING);
						}

					} catch (IOException e) {
						commonDao.saveAPILog("SubmitReportServiceImpl", "exportReportToClientDisk", "IOException in exportReportToClientDisk : " + ExceptionUtils.getStackTrace(e), job.getUserId() + "");
					} catch (Exception e) {
						commonDao.saveAPILog("SubmitReportServiceImpl", "exportReportToClientDisk", "Exception in exportReportToClientDisk : " + ExceptionUtils.getStackTrace(e), job.getUserId() + "");
						throw e;
					}
				}
			}
		}
		if(!invalidInvoices.isEmpty()){
			throw new Exception("The report for the following invoices is not available in the ClientDisk folder Please regenerate:\n " +invalidInvoices.stream().map(String::valueOf).collect(Collectors.joining("\n")));
		}

	}
	
	@Override
	public void exportReportToEmail(List<PrintJobDto> printJobs, HttpServletResponse response, Boolean isPreInvoice) throws Exception {

		String userName = printJobs.get(0).getUserName();

		Multipart multipart = new MimeMultipart();
		BodyPart messageBodyPart = new MimeBodyPart();
		multipart.addBodyPart(messageBodyPart);

		StringBuffer message = new StringBuffer("The following reports are attached:");

		List<FileAttachmentDto> fileList = new ArrayList<FileAttachmentDto>();
		List<Long> invalidInvoices = new ArrayList<>();
		for (PrintJobDto job : printJobs) {
			String rptExt ="";
			if ("btnExportPayrollUploads".equalsIgnoreCase(job.getRequestFrom())) {
				rptExt = isDiskFormatAvailable(job.getClientId(), job.getProjectId());
				
			}
			Map<String, Object> map = null;
			if (isPreInvoice != null && isPreInvoice == true) {
				map = this.getReportAuditIdByFuzzyNameForPreinvoice(job.getInvoiceList(), job.getBatchList(), (int) job.getInvoiceGroupId(), job.getInvoiceRptName());
			} else {
				map = this.getReportAuditIdByFuzzyNameForInvoice(job.getInvoiceList(), job.getBatchList(), (int) job.getInvoiceGroupId(), job.getInvoiceRptName());
			}

			if (map != null && !map.isEmpty()) {
				File reportFile = displayReport(map.get("REPORT_NAME").toString(), job.getUserId(), job.getInvoiceNumber(), job.getRequestFrom(), job.getEorId(), response, rptExt, job, true);
				if("InvalidFile".equals(reportFile.getName())){
					invalidInvoices.add(job.getInvoiceNumber());
					continue;
				}
				File clientBatchEntryAuditReportFile = null;
				File batchAuditReportFile = null;
				if (isPreInvoice != null && isPreInvoice) {
					if (reportFile.getAbsolutePath().contains("PREINVOICE")) {
						String clientBatchEntry = reportFile.getAbsolutePath().replace("PREINVOICE", "CLIENTAUDIT");
						String batchAudit = reportFile.getAbsolutePath().replace("PREINVOICE", "BATCHAUDIT");
						clientBatchEntryAuditReportFile = new File(clientBatchEntry);
						batchAuditReportFile = new File(batchAudit);
					} else if (reportFile.getAbsolutePath().contains("INVOICE")) {
						String clientBatchEntry = reportFile.getAbsolutePath().replace("INVOICE", "CLIENTAUDIT");
						String batchAudit = reportFile.getAbsolutePath().replace("INVOICE", "BATCHAUDIT");
						clientBatchEntryAuditReportFile = new File(clientBatchEntry);
						batchAuditReportFile = new File(batchAudit);
					}
				}

				logger.info("Report file name :::::::::::   " + reportFile.getName());
				if (reportFile != null && reportFile.canRead()) {

					List<String> invoiceList = submitReportDao.getInvoiceNumberByIg(job.getInvoiceGroupId());
					FileAttachmentDto attachementDto = new FileAttachmentDto();
					if (isPreInvoice != null && isPreInvoice) {
						attachementDto.setFileName(reportFile.getName());
						attachementDto.setFile(reportFile);
						fileList.add(attachementDto);
						message.append("\n\t ").append(attachementDto.getFileName());
					} else {
						if ("btnExportPayrollUploads".equalsIgnoreCase(job.getRequestFrom())) {
                            if (reportFile.getName().contains("A")) {
                                String fileName = reportFile.getName();
                                String nameWithoutExtension  =  fileName.contains(".")
                                        ? fileName.substring(0, fileName.lastIndexOf('.'))
                                        : fileName;
                                attachementDto.setFileName(nameWithoutExtension + "." + rptExt);
                            } else {
                                attachementDto.setFileName(invoiceList.get(0) + "." + rptExt);
                            }
						} else {
							attachementDto.setFileName(invoiceList.get(0) + ".pdf");
						}
						attachementDto.setFile(reportFile);
						fileList.add(attachementDto);
						message.append("\n\t ").append(attachementDto.getFileName());
					}
					// For client batch entry attachment
					if (clientBatchEntryAuditReportFile != null && clientBatchEntryAuditReportFile.canRead()) {
						FileAttachmentDto clientBatchAttachementDto = new FileAttachmentDto();
						clientBatchAttachementDto.setFileName(clientBatchEntryAuditReportFile.getName());
						clientBatchAttachementDto.setFile(clientBatchEntryAuditReportFile);
						fileList.add(clientBatchAttachementDto);
						message.append("\n\t ").append(clientBatchAttachementDto.getFileName());
					}

					if (batchAuditReportFile != null && batchAuditReportFile.canRead()) {
						FileAttachmentDto batchEntryAttachementDto = new FileAttachmentDto();
						batchEntryAttachementDto.setFileName(batchAuditReportFile.getName());
						batchEntryAttachementDto.setFile(batchAuditReportFile);
						fileList.add(batchEntryAttachementDto);
						message.append("\n\t ").append(batchEntryAttachementDto.getFileName());
					}
				}
			}

		}
		if (fileList != null && !fileList.isEmpty()) {
			emailService.sendEmailWithAttachments(userName, null, "CapsPay Report Export : " + DateUtil.getCurrentDate(), message.toString(), fileList);
		}
		if(!invalidInvoices.isEmpty()){
			throw new Exception("The report for the following invoices is not available in the ClientDisk folder Please regenerate:\n " +invalidInvoices.stream().map(String::valueOf).collect(Collectors.joining("\n")));
		}
	}

	
	Map<String,String> buildSagXmlFile(Map<String, String> paramsCopy, ReportComboDto report, File baseDir, String eorExportDir, boolean useOutPath) throws Exception {
		logger.info("SubmitReportServiceImpl -> buildSagXmlFile");
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		Map<String, String> results = new HashMap<String, String>();
		String params="InvoiceGroupId: "+CommonUtil.nullCheck(paramsCopy.get("pInvoiceGroup_from"))+" - CheckNumber: "+CommonUtil.nullCheck(paramsCopy.get("pCheckNumber_from"));

		String rptName = report.getReportName().replaceAll("[^\\d|^\\w]", "_");
		
		paramsCopy.put("reportName", rptName);
		String reportName = report.getReportName().replaceAll("[^\\d|^\\w]", "_");
		String uniqueFilename = ReportUtil.getUniqueFilename(reportName);
		paramsCopy.put("uniqFilename", uniqueFilename);
		paramsCopy.put("reportFormat", "XML");
		String reportFormat = "XML"; 
		
		String fileExt = reportFormat.toLowerCase();

		paramsCopy.put("fileExt", fileExt);

		// Insert initial row in the database
		SubmitReportAuditDto reportAudit = new SubmitReportAuditDto();
		ReportAuditDto auditRow = AuditReportUtil.buildInitialAuditRow(paramsCopy);
        String existResult = submitReportDao.inprogressSubmitReportRequest(auditRow.getSecurityUserId(), auditRow.getReportId(), auditRow.getReportParams());
        if (existResult != null) {
            results.put("DUPLICATE", existResult);
            return results;
        }
        if (useOutPath && auditRow != null) {
			BeanUtilsBean.getInstance().getConvertUtils().register(false, false, 0);
			BeanUtils.copyProperties(reportAudit, auditRow);
			reportAudit = gtnCalculationService.saveSubmitReportAuditRow(reportAudit);
			auditRow.setReportAuditId(reportAudit.getReportAuditId());
		}
		// Update params with the newly created id
		paramsCopy.put("reportAuditId", auditRow.getReportAuditId() + EMPTY_STRING);

		Deque<ReportEvent> reportEvents = new ArrayDeque<ReportEvent>();
		ReportEvent buildStart = new ReportEvent("'" + rptName + "' Build Start");
		reportEvents.add(buildStart);

		/******** Build the call *****/
		String storedProcedure = "rp_sagpphp_new"; 
		
		ReportEvent callSproc = new ReportEvent("'" + storedProcedure + "' CALL");
		reportEvents.add(callSproc);
		StringBuffer call = new StringBuffer();
		
		call.append("Exec ").append("CapsPay." + storedProcedure+" ");
		List<String> paramKeys = new ArrayList<String>();
		Iterator<String> keyItr = paramsCopy.keySet().iterator();
		String comma = "";
		while (keyItr.hasNext()) {
			String paramKey = keyItr.next();
			// Sanity check
			if (paramKey.startsWith("p") && !paramKey.equals("pdfOnly")) {
				paramKeys.add(paramKey);
				call.append(comma).append("?");
				comma = ",";
			}
		}

		Connection con = null;
		CallableStatement cs = null;
		ResultSet rs = null;
		//BufferedWriter bfw = null;
		try {
			Context context = new InitialContext();

			int dbConnectorNum = report.getIsDatabaseConnection();
			Object contextConn = null;
			
			/*if (useOutPath) {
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
			} else {*/
				if (dbConnectorNum > 0) {
					try {
						contextConn = context.lookup("java:/comp/env/jdbc/capspaySubmitReport" + dbConnectorNum);
					} catch (Exception e) {
						dbConnectorNum = 0;
					}
				}
				if ((dbConnectorNum == 0) || (contextConn == null)) {
					contextConn = context.lookup("java:/comp/env/jdbc/capspaySubmitReport");
				}
			//}
			
			DataSource dataSource = (DataSource) contextConn;
			con = dataSource.getConnection();
			con.setTransactionIsolation(Connection.TRANSACTION_READ_UNCOMMITTED);
			con.setReadOnly(true);
			//con.setNetworkTimeout(executorService, ApplicationConstants.REPORT_TIMEOUT_MILLISECONDS); // JTDS driver won't support this
			String oldKey = null;
			String oldVal = null;

			cs = con.prepareCall(call.toString());
			//cs.setQueryTimeout(ApplicationConstants.REPORT_TIMEOUT_SECONDS); // JTDS driver won't support this
			String key, val;
			String callParms = "";
			
			for (int i = 0; i < paramKeys.size(); i++) {
				key = paramKeys.get(i);
				
				if ("pPrintParams".equals(key)) {
					val = "1";
				} else {
					val = paramsCopy.get(key);	
				}
				
				if (key.endsWith("_from") && oldKey == null && oldVal == null && !key.contains("Client") && !key.contains("Project")) {
					oldKey = key;
					oldVal = val;
				}
				if (key.endsWith("_to") && oldKey != null && oldVal != null && StringUtils.isBlank(val) && !key.getClass().equals(Date.class) && oldKey.substring(0, oldKey.length() - 5).equals(key.substring(0, key.length() - 3))) {
					val = oldVal;
					oldKey = null;
					oldVal = null;
				}
				callParms = callParms + key + "=" + val + " ";
				
				if (val == null || val.isEmpty()) {
					cs.setNull(i + 1, Types.VARCHAR);

				} else {
					cs.setString(i + 1, val);
				}
			}

			System.err.println(callParms);
			
			rs = cs.executeQuery();
			callSproc.setEndTime();

			// Print results to file
			String printFile = uniqueFilename;
			
			if ((fileExt != null) && (!fileExt.isEmpty())) {
				printFile = uniqueFilename + "." + fileExt; 
			}
			
			sagEcFileService.generateSAGPPHPElectronicFile(rs, eorExportDir + printFile);
			
			ReportEvent fileWrite = new ReportEvent("Writing to File " + printFile);
			reportEvents.add(fileWrite);
			
			fileWrite.setEndTime();
			buildStart.setEndTime();
			SubmitReportAuditDto SubmitReportAuditDto= new SubmitReportAuditDto();
			if (auditRow != null) {
				auditRow.setReportCompleteDatetime(reportEvents.peekFirst().getEndTime().toDate());
				Date reportStart = reportEvents.peekFirst().getStartTime().toDate();
				Date reportEnd = reportEvents.peekFirst().getEndTime().toDate();
				//calculate elapsed time
				long elapsedMilliSeconds = reportEnd.getTime() - reportStart.getTime();
				commonDao.saveAPILog(methodName, params ,"Calculted Elapsed Millseconds" +elapsedMilliSeconds, null );
				Time elapsedTotalTime = new Time(elapsedMilliSeconds- TimeZone.getDefault().getRawOffset());
				commonDao.saveAPILog(methodName, params ,"Calculted Elapsed Time"+elapsedTotalTime,  null);
				auditRow.setBuildElapTime(elapsedTotalTime);

				if (useOutPath && auditRow.getReportAuditId() != null) {
					BeanUtils.copyProperties(SubmitReportAuditDto, auditRow);
					reportAudit=gtnCalculationService.saveSubmitReportAuditRow(SubmitReportAuditDto);
				}
			}
			results.put("reportAuditId", auditRow.getReportAuditId() + EMPTY_STRING);
			results.put("fileExt", paramsCopy.get("fileExt"));


		}catch (Exception e) {
			buildStart.setEndTime();
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			ReportEvent reportError = new ReportEvent("'" + rptName + "' BUILD ERROR", new DateTime(), new DateTime());
			reportEvents.add(reportError);
			if (auditRow != null && auditRow.getReportAuditId() != null) {
				auditRow.setException(ExceptionUtils.getStackTrace(e));
				auditRow.setError(true);
			}
			String msg = e.getMessage() == null ? "Error caused by " + e.toString() : e.getMessage();
			results.put("ERROR", msg);
		} finally {
			if (rs != null) {
				try {
					rs.close();
				} catch (Exception e) {
					if (auditRow != null && auditRow.getReportAuditId() != null) {
						auditRow.setException(ExceptionUtils.getStackTrace(e));
						auditRow.setError(true);
					}
					logger.error("Error closing ResultSet", e);
				}
			}
			if (cs != null) {
				try {
					cs.close();
				} catch (Exception e) {
					if (auditRow != null && auditRow.getReportAuditId() != null) {
						auditRow.setException(ExceptionUtils.getStackTrace(e));
						auditRow.setError(true);
					}
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}
			if (con != null) {
				try {
					con.close();
				} catch (Exception e) {
					if (auditRow != null && auditRow.getReportAuditId() != null) {
						auditRow.setException(ExceptionUtils.getStackTrace(e));
						auditRow.setError(true);
					}
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				}
			}
		}
		reportAudit.setException(auditRow.getException());
		reportAudit = gtnCalculationService.saveSubmitReportAuditRow(reportAudit);
		return results;
		
	}
	
	@Override
	public void updateBatchInvoiceOffice(Long invoiceGroupId) throws Exception {
		logger.info("SubmitReportServiceImpl -> updateBatchInvoiceOffice" + " Invoice Group Id " +invoiceGroupId);
		submitReportDao.updateBatchInvoiceOffice(invoiceGroupId);
	}
	
	public String getBatchEntryAuditReportName(Integer projectId) {
		logger.info("SubmitReportServiceImpl -> getBatchEntryAuditReportName" + " Project Id " +projectId);
		return submitReportDao.getBatchEntryAuditReportName(projectId);
	}
	
	public GtnCalculationService getGtnCalculationService() {
		return gtnCalculationService;
	}

	public void setGtnCalculationService(GtnCalculationService gtnCalculationService) {
		this.gtnCalculationService = gtnCalculationService;
	}
	
	@Override
	public void updateDDEffectiveDateInInvoiceGroup(Long invoiceGroupId)throws Exception {
		commonDao.saveAPILog("SubmitReportServiceImpl", "updateDDEffectiveDateInInvoiceGroup", "entry into updateDDEffectiveDateInInvoiceGroup for invgrp: "+invoiceGroupId,null);
		submitReportDao.updateDDEffectiveDate(invoiceGroupId);
	}

	@Override
	public String fetchFileReferenceIdByCheckNumber(String checkNumber, Integer eorEmployeeId) {
		return submitReportDao.fetchFileReferenceIdByCheckNumber(checkNumber, eorEmployeeId);
	}
	
	
	@Override
	public void saveErrorLogData(ScheduleErrorLog fmsErrorLog, String scheduleJob) {
		Map<String, String> params = new HashMap<String, String>();
		params.put("keyValue", fmsErrorLog.getKeyValue());
		params.put("errorMessage", fmsErrorLog.getErrorMessage());
		params.put("scheduleJobName", scheduleJob);
		scheduleErrorLogDao.saveErrorLogData(fmsErrorLog, params);
	}
	 
	
	@Override
	public int updateInvoiceReportName(PreInvoiceAuditDto preInvoiceAudit) {
		if(preInvoiceAudit.getIsFinalized() == 1) {
			return invoiceDao.updateInvoiceReportName(preInvoiceAudit.getInvoiceGroupId(),
					preInvoiceAudit.getInvoiceRpName(),
					ApplicationConstants.INVOICE,
					preInvoiceAudit.getBatchEntryRpName(),
					preInvoiceAudit.getClientBatchEntryRpName(), preInvoiceAudit.getUserId());
		} else {
			return invoiceDao.updateInvoiceReportName(preInvoiceAudit.getInvoiceGroupId(),
					preInvoiceAudit.getInvoiceRpName(),
					ApplicationConstants.ALL,
					preInvoiceAudit.getBatchEntryRpName(),
					preInvoiceAudit.getClientBatchEntryRpName(),preInvoiceAudit.getUserId());
		}
		
	}
	
	public String sanitizePathTraversal(String filename) {
	  	Path p = Paths.get(filename);
	  	return p.getFileName().toString();
	}
	@Override
	public List<String> getFilesByInvoiceIds(List<PrintJobDto> printJobs) {
		List<String> files = new ArrayList<String>();
		List<Long> invalidInvoices = new ArrayList<>();
		for (PrintJobDto printJobDto : printJobs) {
			try {
				String reportName = printJobDto.getInvoiceRptName();
				if(reportName.equalsIgnoreCase("Invoice Report")) {
					reportName = this.prepareReportNameByType(reportName, String.valueOf(printJobDto.getInvoiceGroupId()));
				}
				if(reportName.equalsIgnoreCase("Pre Invoice Audit")) {
					reportName = this.prepareReportNameByType(reportName, String.valueOf(printJobDto.getInvoiceGroupId()));
				}
				File resultFile;
				if (printJobDto.getRequestFrom() != null && "btnExportPayrollUploads".equalsIgnoreCase(printJobDto.getRequestFrom())) {
					String rptExt = "";
					rptExt = isDiskFormatAvailable(printJobDto.getClientId(),printJobDto.getProjectId());
					Integer reportGroupId = null;
					String clientDiskFromat = null;
					List<Integer> reportGroupIdList = gtnCalculationService.getReportGroupByInvoiceGroupId(printJobDto.getInvoiceGroupId());
					if (reportGroupIdList != null && !reportGroupIdList.isEmpty()) {
						if (reportGroupIdList.size() == 1) {
							reportGroupId = reportGroupIdList.get(0);
						}
					}
					List<ReportGroupAutomationDetailDto> automationDetail = gtnCalculationService.getReportGroupAutomationDetailList(printJobDto.getProjectId(), reportGroupId);
					for (ReportGroupAutomationDetailDto report : automationDetail) {
						if (StringUtils.isNotBlank(report.getDiskFormat())) {
							clientDiskFromat = report.getDiskFormat();
						}
					}
					String uniqueFilename = ReportUtil.getUniqueFilename(reportName);
					ReportComboDto clientDiskReport = submitReportDao.getReportByDiskFormat(clientDiskFromat);
					if (clientDiskReport.isDiskExport() == true || clientDiskReport.getReportCode().startsWith("TJ_COST_CODE_EXPORT")) {
						uniqueFilename = printJobDto.getInvoiceNumber().toString();
						if(clientDiskReport.getReportCode().contains("TELEMAX") && uniqueFilename != null && uniqueFilename.length() > 6) {
							uniqueFilename = "A"+uniqueFilename.substring(uniqueFilename.length()-6);
							logger.info("Unique file name for TELEMAX : "+uniqueFilename);
						}
					}
					if (clientDiskReport.getReportCode().contains("TELEMAX")) {
						resultFile = new File(environment.getProperty("MOUNT_PATH") + (printJobDto.getEorId() == 1 ? "caps" : "pai") + "/CLIENTDISK", uniqueFilename + "." + rptExt);
					} else {
						resultFile = new File(environment.getProperty("MOUNT_PATH") + (printJobDto.getEorId() == 1 ? "caps" : "pai") + "/CLIENTDISK", printJobDto.getInvoiceNumber() + "." + rptExt);
					}
					if(!resultFile.exists()) {
						this.uploadFiletoClientdisk(printJobDto);
					}
				} else {
					resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), reportName + ".pdf");
					// If report not found in directory generating again
					if (!resultFile.exists()) {
						PreInvoiceAuditDto  preInvoiceAuditDto = null;
						List<PreInvoiceAuditDto> dataFromDbForReports1 = preInvoiceAuditDao.getInvoiceDataForReport(printJobDto.getInvoiceGroupId());
						if(!dataFromDbForReports1.isEmpty()) {
							preInvoiceAuditDto = this.generateReports(dataFromDbForReports1.get(0), true);
						}
						resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), preInvoiceAuditDto.getInvoiceRpName() + ".pdf");
					}
				}
                if(resultFile.exists()){
					files.add(resultFile.getName());
				}

			} catch (Exception e) {
				commonDao.saveAPILog("SubmitReportServiceImpl", "getFilesByInvoiceIds", "Exception in getFilesByInvoiceIds : "+ExceptionUtils.getStackTrace(e),printJobDto.getUserId()+"");
				throw new RuntimeException(e.getMessage());
			}			
		}
		if(!invalidInvoices.isEmpty()){
			files.add("The report for the following invoices is not available in the ClientDisk folder Please regenerate:\n " +invalidInvoices.stream().map(String::valueOf).collect(Collectors.joining("\n")));
		}
		return files;
	}
	
	@Override
	public String zipAllReportFiles(boolean isPreinvoice, String userId, List<String> files,String requestFrom,Long eorId) throws Exception {
		String zipFileName = EMPTY_STRING;
		FileOutputStream fos = null;
		ZipOutputStream zos = null;
		try {
			if (!isPreinvoice) {
				zipFileName = "Invoice_"+ userId + "_" + DateTime.now().toString("yyyyMMddHHmmss") +".zip";
			} else {
				zipFileName = "Pre-Invoice_"+ userId + "_" + DateTime.now().toString("yyyyMMddHHmmss") +".zip";
			}

			String path="";
			if(!isPreinvoice && "btnExportPayrollUploads".equalsIgnoreCase(requestFrom)) {
				path=environment.getProperty("MOUNT_PATH") + (eorId!=null && eorId.compareTo(1l)==0? "caps":"pai")+"/CLIENTDISK/";
			}else{
				path=environment.getProperty("FILESERVER_OUTPATH");
			}
			fos = new FileOutputStream(path + zipFileName);
			zos = new ZipOutputStream(fos);
			for (int i = 0; i < files.size(); i++) {
				if(files.get(i) != null && !files.get(i).isEmpty()) {
					File file = new File(path, files.get(i));
					CommonUtil.addReportsToZipFile(files.get(i), file, zos);
				}
			}
			zos.close();
			fos.close();
		} catch (Exception e) {
			throw new Exception("Error while uploading file");
		}
		return zipFileName;
	}
	
	@Override
	public Map<String, Object> checkReportFileExistOrNot(String invoiceNumber, String batchNumber,
			Integer invoiceGroupId, String reportName)throws Exception {
		Map<String, Object> map = new HashMap<String, Object>();
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "checkReportFileExistOrNot", "enter checkReportFileExistOrNot for invgrp: "+invoiceGroupId,null);
		if(reportName != null && reportName.equalsIgnoreCase("Invoice Report")) {
			this.prepareReportNameByType(reportName, invoiceGroupId.toString());
		}
		File resultFile = new File(environment.getProperty("FILESERVER_OUTPATH"), reportName+ ".pdf");
		commonDao.saveAPILog(methodName, "checkReportFileExistOrNot", "after checkReportFileExistOrNot for invgrp: "+resultFile,null);
		if (resultFile.exists() && resultFile.canRead() && resultFile.length() != 0) {
			commonDao.saveAPILog(methodName, "checkReportFileExistOrNot", "file exists for invgrp: "+invoiceGroupId+" that is "+resultFile,null);
			map.put("REPORT_NAME", reportName);
			return map;
		}else {
			commonDao.saveAPILog(methodName, "checkReportFileExistOrNot", "file does not exists "+resultFile,null);
			return null;
		}
	}
	private String prepareReportNameByType(String type, String invoiceGroupId)throws Exception {
		logger.info("prepareReportNameByType : {} " , type);
		Long invoiceGroupIdLong = Long.parseLong(invoiceGroupId);
		String reportName = null;
			List<PreInvoiceAuditDto> dataFromDbForReports = preInvoiceAuditDao.getInvoiceDataForReport(invoiceGroupIdLong);
			PreInvoiceAuditDto dataFromDbForReport  = null;
			boolean isMultipleBatches = false;
			String projName = null;
			String clNam = null;
			if(!dataFromDbForReports.isEmpty()) {
				dataFromDbForReport  = dataFromDbForReports.get(0);
				projName = this.prepareProjectName(dataFromDbForReports);
				clNam = this.prepareClientName(dataFromDbForReports);
				
				if(dataFromDbForReports.size() > 1 || dataFromDbForReport.getBatchList().contains(",")) {
					isMultipleBatches = true;
				}
			}
			
			StringBuilder name = new StringBuilder(clNam.replaceAll("[^a-zA-Z0-9 ]", " "));
			String clientOrBatch = null;
			if(type.equalsIgnoreCase("Invoice Report") ) {
				return ReportUtil.getCollatedNameNew(dataFromDbForReport.getClientName(), dataFromDbForReport.getProjectName(), dataFromDbForReport.getInvoiceList(), false, dataFromDbForReport.getBatchList(), Long.parseLong(invoiceGroupId));
			}
			if(type.equalsIgnoreCase("Pre Invoice Audit") )  {
				return ReportUtil.getCollatedNameNew(dataFromDbForReport.getClientName(), dataFromDbForReport.getProjectName(), dataFromDbForReport.getInvoiceList(), true, dataFromDbForReport.getBatchList(), Long.parseLong(invoiceGroupId));
				
			}
			if(type.equalsIgnoreCase("Client Batch Entry Audit")) {
				clientOrBatch = "_CLIENTAUDIT_";
			} 
			if (type.equalsIgnoreCase("Batch Entry Audit")){
				clientOrBatch = "_BATCHAUDIT_";
			}
			 projName = projName.replaceAll("[^a-zA-Z0-9 ]", " ");
			
			if(isMultipleBatches) {
				name.append("_").append(projName).append(clientOrBatch).append(dataFromDbForReport.getInvoiceList()).append("_").append(invoiceGroupId);
			} else {
				name.append("_").append(projName).append(clientOrBatch).append(dataFromDbForReport.getInvoiceList()).append("_").append(dataFromDbForReport.getBatchList());
			}
			reportName = name.toString().replaceAll(" +", " ");
		
		return reportName;
	}
	/**
	 * This method is used to prepare report name for consolidate batches
	 */
	@Override
	public Map<String, Object> prepareReportNameForConsolidate(Integer invoiceGroupId)throws Exception  {
		logger.info("SubmitReportServiceImpl -> prepareReportNameForConsolidate");
		Map<String, Object> map = new HashMap<String, Object>();
		String reportName =  ReportCollatedNameType.EDIT.name()+"_"+invoiceGroupId;
		this.checkFileExistOrNot(reportName, invoiceGroupId, null);
		map.put("REPORT_NAME", reportName);
		return map;
	}

	@Override
	public void updateBatchInvoiceOfficeDDEffectiveDate(List<Long> invoiceGroups) {
		logger.info("SubmitReportServiceImpl -> updateBatchInvoiceOfficeDDEffectiveDate");
		submitReportDao.updateBatchInvoiceOfficeDDEffectiveDate(invoiceGroups);
		
	}

	@Override
	public void updateInvoiceStatusAsQueue(List<Long> invoiceGroupIds, boolean isAutomated, Integer updatedUser,
			ProcessTypeEnum processTypeEnum) throws Exception {
		if(!"".equals(StringUtils.join(invoiceGroupIds, ','))) {
		List<String> invoiceGrpStatus = gtnCalculationService.getInvoiceGroupsStatus(StringUtils.join(invoiceGroupIds, ','));
		for(String status:invoiceGrpStatus) {
			if(status.equalsIgnoreCase(GtnConstants.QUEUE) || status.equalsIgnoreCase(GtnConstants.RUNNING)) {
				throw new Exception("Invoice is in running State in Queue");
			}
		}
		// update invoice group status if it is generate report from the application
		if (!isAutomated) {
			for(long invoiceGroupId:invoiceGroupIds) {
				gtnCalculationService.saveInvoiceLog(invoiceGroupId, updatedUser, processTypeEnum.name());
			}
			
			gtnCalculationService.updateInvoiceGroupsStatus(invoiceGroupIds);
		}
		}
	}
	
	@Override
	public List<Long> getInvoiceGroupIdsByProcessStatus(List<Long> invoiceGroupIds) throws Exception{
		
		List<Long> invcGrpIds=gtnCalculationService.getInvoiceGroupIdsByProcessStatus(invoiceGroupIds);
		for(Long invcGroupids:invcGrpIds)
		{
			invoiceGroupIds.remove(invcGroupids);
		}
		return invoiceGroupIds;
	}
	
	@Override
	public Map<String, String> fetchFileReferenceIdByCheckNum(String checkNumber) {
		return submitReportDao.fetchFileReferenceIdByCheckNum(checkNumber);
		
	}

	@Override
	public List<Map<String, String>> getCheckNumbersBasedOnParams(String sscn, String startDate, String endDate) throws Exception {
		return submitReportDao.getCheckNumbersBasedOnParams(sscn,startDate,endDate);
	}

	public String  isDiskFormatAvailable(final Integer clientId,final Integer projectId) throws Exception {
		 Map<String, Object> result = new HashMap<>();
		 String fileExt = "";
				 result=submitReportDao.isDiskFormatAvailable(clientId,projectId);
		 if(result==null){
			 throw new RuntimeException("Disc format must be setup for clients");
		 }else{
			 if (result.get("isDiskFormatAvailable") != null && !"1".equals(result.get("isDiskFormatAvailable").toString())){
				throw new RuntimeException("Disc format must be setup for clients");
			}
		 }
		 if(result.get("rptFormat") != null){
			 fileExt = result.get("rptFormat").toString();
		 }
		return fileExt;
	}

	void uploadFiletoClientdisk(PrintJobDto job) throws Exception {
		Integer reportGroupId = null;
		String clientDiskFromat= null;
		PreInvoiceAuditDto preInvoiceAudit = new PreInvoiceAuditDto();
		preInvoiceAudit.setUserId(job.getUserId()+"");
		List<Integer> reportGroupIdList = gtnCalculationService.getReportGroupByInvoiceGroupId(job.getInvoiceGroupId());
		if (reportGroupIdList != null && !reportGroupIdList.isEmpty()) {
			if (reportGroupIdList.size() == 1) {
				reportGroupId = reportGroupIdList.get(0);
			}
		}
		List<ReportGroupAutomationDetailDto> automationDetail = gtnCalculationService.getReportGroupAutomationDetailList(job.getProjectId(), reportGroupId);
		for (ReportGroupAutomationDetailDto report : automationDetail) {
			if (StringUtils.isNotBlank(report.getDiskFormat())) {
				clientDiskFromat = report.getDiskFormat();
			}
		}
		InvoiceGroupDto invoiceGroup = gtnCalculationService.getInvoiceGroupById(job.getInvoiceGroupId());
		this.buildExportClientDiskReport(invoiceGroup.getInvoiceGroupId(), clientDiskFromat, job.getEorId(), job.getUserId()+"");
	}

	@Override
	public void buildExportClientDiskReport(Long invoiceGroupId, String clientDiskFromat, Long eorId,String userId) throws Exception {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		List<String> invoiceList  = submitReportDao.getInvoiceNumberByIg(invoiceGroupId);
		Map<String, String> parameters = new HashMap<String, String>();
		String exportDirectory = null;
		ReportComboDto clientDiskReport = submitReportDao.getReportByDiskFormat(clientDiskFromat);
		if (clientDiskReport != null) {
			commonDao.saveAPILog(methodName,"SubmitReportServiceImpl", "Client Disk Report with Format : "+clientDiskReport.getReportFormats() , clientDiskReport.getUserId());
			exportDirectory = eorDao.getExportDirectoryForEor(Math.toIntExact(eorId));
			File eorExportDir = new File(exportDirectory);
			File baseDir;
			baseDir = new File(eorExportDir,clientDiskReport.getExportDirectory());
			clientDiskReport.setDiskExport(true);
			for (String invoiceNumber : invoiceList) {
				parameters.put("pInvoice_from", invoiceNumber);
				parameters.put("pInvoiceGroup_from", invoiceNumber);
				parameters.put("peor", eorId + EMPTY_STRING);
				parameters.put("pInvoice_to", invoiceNumber);
				parameters.put("reportFormat", clientDiskReport.getReportFormats());
				parameters.put("userViewable" , "0");
				parameters.put("pRptFmt", clientDiskReport.getReportFormats());
				parameters.put("fileExt", "pdf");
				commonDao.saveAPILog(methodName,"SubmitReportServiceImpl", "Entered into buildStoredProcedureReport : "+invoiceGroupId , userId);
				buildStoredProcedureReport(parameters, clientDiskReport, baseDir, exportDirectory, true);
			}
		} else {
			commonDao.saveAPILog(methodName,"SubmitReportServiceImpl", "Client Disk Report not found for Client Disk Fromat : "+clientDiskFromat, userId);
		}
	}

	@Override
	@Transactional(readOnly = true)
	public File hotBudgetReport(Long batchId, Long invoiceGroupId,Long invoiceNumber, Integer isTcRequest, HttpServletResponse response) {
		logger.info("SubmitReportServiceImpl -> hotBudgetReport");
		File hotBudgetFile = null;
		try {
			// Determine file name based on request type
			String fileName;
			if (isTcRequest == 1) {
				fileName = String.format("Hot Budget_Batch %s.csv", batchId);
			} else {
				fileName = CommonUtil.nullCheck(batchId) == 0
						? String.format("Hot Budget_Invoice Group ID %s.csv", invoiceGroupId)
						: String.format("Hot Budget_Invoice Number %s.csv", invoiceNumber);
			}

			String filePath = environment.getProperty("FILESERVER_TMPPATH");
			List<HotBudgetDto> hotBudgetDtoList = submitReportDao.getHotBudgetData(batchId, invoiceGroupId);

			if (hotBudgetDtoList != null && !hotBudgetDtoList.isEmpty()) {
				hotBudgetFile = new File(filePath, fileName);

				// Use try-with-resources for automatic resource management
				try (BufferedWriter writer = Files.newBufferedWriter(
						hotBudgetFile.toPath(),
						StandardCharsets.UTF_8)) {

					for (HotBudgetDto hotBudgetDto : hotBudgetDtoList) {
						String line = buildCsvLine(hotBudgetDto);
						writer.write(line);
						writer.newLine();
					}
				}
			}
		} catch (Exception e) {
			logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName()
					+ " and Method : " + e.getStackTrace()[1].getMethodName()
					+ " : " + e.getMessage());
			logger.error(e.getLocalizedMessage());
		}
		return hotBudgetFile;
	}

	/**
	 * Builds a CSV line from HotBudgetDto object.
	 * Each field is quoted and comma-separated.
	 *
	 * @param hotBudgetDto the DTO containing budget data
	 * @return CSV formatted string
	 */
	private String buildCsvLine(HotBudgetDto hotBudgetDto) {
		StringJoiner joiner = new StringJoiner(",");
		joiner.add("\"" + hotBudgetDto.getAicpCode() + "\"")
			  .add("\"" + hotBudgetDto.getEmployeeName() + "\"")
			  .add("\"" + hotBudgetDto.getPo() + "\"")
			  .add("\"" + hotBudgetDto.getPAndW() + "\"")
			  .add("\"" + hotBudgetDto.getOtBasedOnHrs() + "\"")
			  .add("\"" + hotBudgetDto.getNumDays() + "\"")
			  .add("\"" + hotBudgetDto.getDailyRate() + "\"")
			  .add("\"" + hotBudgetDto.getOt150Hrs() + "\"")
			  .add("\"" + hotBudgetDto.getOt200Hrs() + "\"")
			  .add("\"" + hotBudgetDto.getOt250Hrs() + "\"")
			  .add("\"" + hotBudgetDto.getOt300Hrs() + "\"")
			  .add("\"" + hotBudgetDto.getMiscTax() + "\"")
			  .add("\"" + hotBudgetDto.getMiscNonTax() + "\"");
		return joiner.toString();
	}
}