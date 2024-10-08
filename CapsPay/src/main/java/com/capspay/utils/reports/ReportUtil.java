package com.capspay.utils.reports;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.math.BigDecimal;
import java.security.InvalidParameterException;
import java.security.SecureRandom;
import java.sql.Timestamp;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import org.apache.commons.io.FilenameUtils;
import org.apache.commons.io.IOUtils;
import org.joda.time.DateTime;
import org.joda.time.format.DateTimeFormat;
import org.joda.time.format.DateTimeFormatter;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.PropertySource;
import org.springframework.core.env.Environment;

import com.capspay.model.reports.ReportAudit;
import com.itextpdf.text.Document;
import com.itextpdf.text.DocumentException;
import com.itextpdf.text.pdf.PdfCopy;
import com.itextpdf.text.pdf.PdfReader;

@PropertySource("file:///var/capspay/login.properties")
public class ReportUtil {

	public static final Logger logger = LoggerFactory.getLogger(ReportUtil.class);

	@Autowired
	private static Environment environment;

	private static SimpleDateFormat simpleDateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss.SSS");

	public static Object typeParameter(Class<?> type, String name, String value) {
		if (value == null) {
			return null;
		}
		if (type.equals(String.class)) {
			return value;
		}
		value = value.trim();
		if(value.isEmpty()){
			return null;
		}
		if (type.equals(Boolean.class)) {
			return Boolean.valueOf(value);
		}
		if (type.equals(Byte.class)) {
			return Byte.valueOf(value);
		}
		if (type.equals(Double.class)) {
			return Double.valueOf(value);
		}
		if (type.equals(Float.class)) {
			return Float.valueOf(value);
		}
		if (type.equals(Integer.class)) {
			return Integer.valueOf(value);
		}
		if (type.equals(Long.class)) {
			return Long.valueOf(value);
		}
		if (type.equals(Short.class)) {
			return Short.valueOf(value);
		}
		if (type.equals(BigDecimal.class) || type.equals(Number.class)) {
			return new BigDecimal(value);
		}
		// Date, Timestamp are expected to come in the format yyyy-mm-dd
		// hh:mm:ss.000
		if (type.equals(Date.class)) {
			Date date = null;
			try {
				date = simpleDateFormat.parse(value);
			} catch (Exception e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
			return date;
		}
		if (type.equals(Timestamp.class)) {
			Date date = null;
			try {
				date = simpleDateFormat.parse(value);
			} catch (Exception e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			}
			Timestamp ts = new Timestamp(date.getTime());
			return ts;
		}
		throw new InvalidParameterException("Parameter '" + name + "' can not be converted to a " + type.getName());
	}

	public static DateTimeFormatter uniqueTime = DateTimeFormat.forPattern("yyyy-MM-dd_HH-mm-ss");

	public static String getUniqueFilename(String name) {
		name = FilenameUtils.getBaseName(name) + "_" + uniqueTime.print(new DateTime()) + "_" + new SecureRandom().nextInt(1000);
		return name;
	}

	public static String getCollatedName(String name, Long invoiceGroupId, boolean isConsolidate) {
		StringBuilder colName = new StringBuilder(name.replaceAll("[^\\d|^\\w]", "_"));

		if (isConsolidate) {
			colName.append("_").append("EDIT").append("_").append(invoiceGroupId);
		} else {
			colName.append("_").append("INVOICE").append("_").append(invoiceGroupId);
		}
		return colName.toString();
	}
	
	public static String getCollatedNameNew(String clNmae , String name, String invoiceNumber, boolean isConsolidate, String batchNumber, Long invoiceGroupId) {
		StringBuilder colName = new StringBuilder();
		String invoiceStatus = null;
		name = name.toString().replaceAll("[^a-zA-Z0-9 ]", " ");
		if (isConsolidate) {
			invoiceStatus = "PREINVOICE";
		} else {
			invoiceStatus = "INVOICE";
		}
		if(invoiceNumber.contains(",")) {
			invoiceNumber = invoiceNumber.split(",")[0];
		}
		clNmae = clNmae.toString().replaceAll("[^a-zA-Z0-9 ]", " ");
		if(batchNumber.contains(",")) {
			colName.append(clNmae).append("_").append(name).append("_").append(invoiceStatus).append("_").append(invoiceNumber).append("_").append(invoiceGroupId);
		} else {
			colName.append(clNmae).append("_").append(name).append("_").append(invoiceStatus).append("_").append(invoiceNumber).append("_").append(batchNumber);
		}
		
		String finalStr = colName.toString().replaceAll(" +", " ");
		System.out.println(finalStr);
		return finalStr;
	}

	public static Map<String, String> cloneParams(Map<String, String> parameters) {
		Map<String, String> clone = new LinkedHashMap<String, String>();
		for (String key : parameters.keySet())
			clone.put(key, parameters.get(key));
		return clone;
	}

	public static String collateReportsAsOne(List<ReportAudit> reports) {
		StringBuilder invoiceGroups = new StringBuilder();
		for (ReportAudit report : reports) {
			invoiceGroups.append(report.getInvoiceGroupId()).append("_");
		}
		File collatedFile = new File(environment.getProperty("FILESERVER_OUTPATH"), "CollatedFile_" + invoiceGroups.toString() + ".pdf");
		FileOutputStream fileOutputStream = null;
		FileInputStream fileInputStream = null;
		try {
			fileOutputStream = new FileOutputStream(collatedFile);
			BufferedOutputStream bufferedOutputStream = new BufferedOutputStream(fileOutputStream);
			Document collatedPDF = new Document();
			PdfCopy pdfCopy = new PdfCopy(collatedPDF, bufferedOutputStream);
			collatedPDF.open();
			for (ReportAudit report : reports) {
				String reportFileName = report.getFileName() + "." + report.getFileExt();
				fileInputStream = new FileInputStream(environment.getProperty("FILESERVER_TMPPATH") + reportFileName);
				PdfReader pdfReader = new PdfReader(new BufferedInputStream(fileInputStream));
				int numberOfPages = pdfReader.getNumberOfPages();
				for (int page = 0; page < numberOfPages;) {
					pdfCopy.addPage(pdfCopy.getImportedPage(pdfReader, ++page));
				}
			}
			collatedPDF.close();
		} catch (IOException ioe) {
			logger.error(ioe.toString(), ioe);
			return null;
		} catch (DocumentException e) {
			logger.error(e.toString(), e);
			return null;
		} catch (Exception e) {
			logger.error(e.toString(), e);
			return null;
		} finally {
			IOUtils.closeQuietly(fileOutputStream);
			IOUtils.closeQuietly(fileInputStream);
		}
		if (collatedFile.lastModified() == 0)
			return null;
		return collatedFile.getName();
	}

}
