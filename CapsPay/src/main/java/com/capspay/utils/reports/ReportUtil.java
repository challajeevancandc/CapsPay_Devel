package com.capspay.utils.reports;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.math.BigDecimal;
import java.security.InvalidParameterException;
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

@PropertySource("file:///C:/var/capspay/login_new.properties")
public class ReportUtil {
	
	public static final Logger logger = LoggerFactory.getLogger(ReportUtil.class);
	
	@Autowired
	private static Environment environment;
	
	private static SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss.SSS");
	
	public static Object typeParameter(Class<?> type, String name, String value) {
		if (value == null) {
			return null;
		}
		if (type.equals(String.class)) {
			return value;
		}
		value=value.trim();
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
		//Date, Timestamp are expected to come in the format yyyy-mm-dd hh:mm:ss.000
		if (type.equals(Date.class)) {
			Date date = null;
			try{
				date = sdf.parse(value);
			}
			catch(Exception e){ e.printStackTrace(); }
			return date;
		}
		if (type.equals(Timestamp.class)) {
			Date date = null;
			try{
				date = sdf.parse(value);
			}
			catch(Exception e){ e.printStackTrace(); }
			Timestamp ts = new Timestamp(date.getTime());
			return ts;
		}
		throw new InvalidParameterException("Parameter '"+name+"' can not be converted to a "+type.getName());
	}
	
	
	public static DateTimeFormatter uniqTime = DateTimeFormat.forPattern("yyyy-MM-dd_HH-mm-ss");
	public static String getUniqFilename(String name){
		name = FilenameUtils.getBaseName(name)+"_"+uniqTime.print(new DateTime());
		return name;
	}
	
	
	/*public static String getCollatedName(String name,GTNData data){
		StringBuffer colName = new StringBuffer(name.replaceAll("[^\\d|^\\w]","_"));
		
		if(data.isRunBillingForBatch() || data.isRunBillingByInvGrp()){
			colName.append("_").append(BWReportCollatedNameType.BATCH.name())
				.append("_").append(data.getIdBatch());
		}
		else if(data.isConsolidate()){
			colName.append("_").append(BWReportCollatedNameType.EDIT.name())
				.append("_").append(data.getIdInvoiceGroup());
		}
		else{
			colName.append("_").append(BWReportCollatedNameType.INVOICE.name())
				.append("_").append(data.getIdInvoiceGroup());
		}
		return colName.toString();
	}
*/
	
	public static Map<String,String> cloneParams(Map<String,String> params){
		Map<String,String> clone = new LinkedHashMap<String,String>();
		for(String key : params.keySet())
			clone.put(key,params.get(key));
		return clone;
	}
	
	public static String collateReportsAsOne(List<ReportAudit> reports){
		StringBuffer invGrps = new StringBuffer();
		for(ReportAudit report : reports){
			invGrps.append(report.getInvoiceGroupId()).append("_");
		}
		File collatedFile = new File(environment.getProperty("FILESERVER_OUTPATH"),"CollatedFile_"+invGrps.toString()+".pdf");
		FileOutputStream fos = null;
		FileInputStream fis = null;
		try{
			fos = new FileOutputStream(collatedFile);
			BufferedOutputStream bos = new BufferedOutputStream(fos);
			Document collatedPDF = new Document();
			PdfCopy pdfCopy = new PdfCopy(collatedPDF,bos);
			collatedPDF.open();
			for(ReportAudit report : reports){
				String rptFileName = report.getFileName()+"."+report.getFileExt();
				fis = new FileInputStream(environment.getProperty("FILESERVER_TMPPATH")+rptFileName);
				PdfReader pdfReader = new PdfReader(new BufferedInputStream(fis));
				int numPages = pdfReader.getNumberOfPages();
				for(int page = 0; page < numPages; ) {
					pdfCopy.addPage(pdfCopy.getImportedPage(pdfReader, ++page));
				}
			}
			collatedPDF.close();
		}
		catch(IOException ioe){
			logger.error(ioe.toString(),ioe);
			return null;
		} 
		catch (DocumentException e) {
			logger.error(e.toString(),e);
			return null;
		}
		catch (Exception e) {
			logger.error(e.toString(),e);
			return null;
		}
		finally{
			IOUtils.closeQuietly(fos);
			IOUtils.closeQuietly(fis);
		}
		if(collatedFile.lastModified()==0)
			return null;
		return collatedFile.getName();
	}
	

}
