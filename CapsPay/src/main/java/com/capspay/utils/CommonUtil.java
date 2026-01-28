package com.capspay.utils;

import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.io.UnsupportedEncodingException;
import java.math.BigDecimal;
import java.text.ParseException;
import java.text.SimpleDateFormat;

import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.ObjectNode;
import com.symmetry.ste.TaxCalculation;
import org.apache.commons.lang3.StringUtils;
import java.time.LocalDate;
import java.time.Period;
import java.util.Calendar;
import java.util.Date;
import java.util.List;
import java.util.Map;
import java.util.ResourceBundle;
import java.util.regex.Pattern;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.jcraft.jsch.ChannelSftp;
import com.jcraft.jsch.JSch;
import com.jcraft.jsch.JSchException;
import com.jcraft.jsch.Session;
import com.jcraft.jsch.SftpException;

public class CommonUtil {
	private static final Logger logger = LoggerFactory.getLogger(CommonUtil.class);
    public static final ObjectMapper mapper = new ObjectMapper();
    public static final Exception invalidParams=new Exception("Invalid request parameters");
	
	public static String Decrypt(String str) {
		if (str == null) str = "";
		str = ("undefined".equalsIgnoreCase(str) || "null".equalsIgnoreCase(str)) ? "" : str;
		try {
			int key = 146;
			int pos = 0;
			String ostr = "";
			while (pos < str.length()) {
				ostr = ostr + fromCharCode(key ^ str.charAt(pos));
				pos += 1;
			}
			return ostr;
		} catch (Exception ex) {
			return ex.getMessage();
		}
		
	}
	
	public static String fetchLongTimeFromCookie(String str) {
		String num = str.split("BO3")[1];
		StringBuilder strBuilder =new StringBuilder();
		for (int i = 0; i < num.length(); i++) {
			if(i== 0 || (i%2 == 0)) {
				strBuilder.append(num.charAt(i));
			}
		}
		return strBuilder.toString();
	}
	
	private static String fromCharCode(int... codePoints) {
		StringBuilder builder = new StringBuilder(codePoints.length);
		for (int codePoint : codePoints) {
			builder.append(Character.toChars(codePoint));
		}
		return builder.toString();
	}
	
	public static void eraseCookie(HttpServletRequest req, HttpServletResponse resp) throws UnsupportedEncodingException {
	    Cookie[] cookies = req.getCookies();
	    if (cookies != null)
	        for (Cookie cookie : cookies) {
	            cookie.setValue("");
	            cookie.setPath("/");
	            cookie.setMaxAge(0);
	            resp.addCookie(cookie);
	        }
	}
	
	public static String convertObjectToStr(Object obj) throws JsonProcessingException {
		return mapper.writeValueAsString(obj);
	}
	
	public static boolean validateBankRoutingNumber(String strBankRoute) {
		int bankRoutingDigit, sum=0;
		char[] bankRoute;
		if(strBankRoute.length() > 9) {
			return false;
		}
		sum=0;
		bankRoute=strBankRoute.toCharArray();
		for(int i=0 ; i<bankRoute.length; i++) {
			sum+=Integer.parseInt(bankRoute[i]+"");
		}
		bankRoutingDigit = Integer.parseInt(strBankRoute.substring(0, 2));
		if(sum%10 != 0 && !((bankRoutingDigit >= 0 && bankRoutingDigit <= 12) || (bankRoutingDigit >= 21 && bankRoutingDigit <= 32) 
				|| (bankRoutingDigit >= 61 && bankRoutingDigit <= 72) || bankRoutingDigit == 80)) {
			return false;
		}
		Integer bankRouteCheckSum = 3 * (Integer.parseInt("" + strBankRoute.charAt(0)) + Integer.parseInt("" + strBankRoute.charAt(3)) + Integer.parseInt("" + strBankRoute.charAt(6))) + 7 * (Integer.parseInt("" + strBankRoute.charAt(1)) + Integer.parseInt("" + strBankRoute.charAt(4)) + Integer.parseInt("" + strBankRoute.charAt(7)))
				+ ((Integer.parseInt("" + strBankRoute.charAt(2)) + Integer.parseInt("" + strBankRoute.charAt(5)) + Integer.parseInt("" + strBankRoute.charAt(8))));

		if (bankRouteCheckSum != 0 && bankRouteCheckSum % 10 == 0) {
			return true;
		} else {
			return false;
		}
	}
	
	//For SSH Connection using JSCH
	public static Session createSSHSession(String hostName, Integer sftpPort, String userName, String password, Integer count) {
		JSch jsch = new JSch();
        Session session = null;
        try {
        	logger.info("JSCH: createSSHSession Start Connecting to SSH");
            session = jsch.getSession(userName, hostName, sftpPort);
            session.setConfig(ApplicationConstants.SFTP_HOST_KEY, "no");
            session.setPassword(password);
            session.connect();
            logger.info("JSCH: Created SSH Connection");
        } catch (JSchException e) {
        	logger.error("Error in createSSHSession "+  e.getMessage());
        	count = count + 1;
        	try {
	        	if (count == 1) {
	        		logger.debug("JSCH: Trying to reconnect SSH host after 30 seconds");
	        		Thread.sleep(30000L);
	        		session = createSSHSession(hostName, sftpPort, userName, password, count);
	        	}
        	} catch (Exception ex) {
        		logger.error("JSCH: error while creating SSH Session" + ex.getMessage());
        	}
        }
		return session;
	}
	
	public static ChannelSftp createSFTPChannel(Session session) throws JSchException {
		ChannelSftp sftpChannel = null;
		try {
			logger.info("JSCH: createSFTPChannel Start Connecting to SFTP Channel");
			sftpChannel = (ChannelSftp) session.openChannel("sftp");
			sftpChannel.connect();
			logger.info("JSCH: Created SFTP Channel");
		} catch(JSchException e) {
			logger.error("JSCH: Failed to connect SFTP Channel:" + e.getMessage());
			throw e;
		}
		return sftpChannel;
	}
	
	public static void checkFileExist(ChannelSftp sftpChannel, String fileName, String fileOutPath) throws SftpException {
		try {
			logger.info("JSCH: checkFileExist File exists and accessing to read : "+ fileName);
            sftpChannel.get(fileOutPath + fileName, fileOutPath);
            logger.info("JSCH: File exists and saved in tmp directory - "+fileName);
        } catch (SftpException e) {
        	logger.error(fileName+" - JSCH: Error while reading file : " + e.getMessage());
        }
	}
	
	public static void closeSSHConnection(Session session, ChannelSftp sftpChannel)throws Exception {
		logger.info("JSCH: closeSSHConnection Closing all SSH connections");
		sftpChannel.exit();
        session.disconnect();
        logger.info("JSCH: Closed all SSH connections");
	}
	
	public static String appName() {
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
          case "INT-UAT":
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
        return appName;
    }
	public static String nullCheck(String value) 
	{
		value=value+"";
		return "null".equalsIgnoreCase(value.trim()) ? "" : value.trim();
	}
	public static Integer nullCheck(Integer value) 
	{
		return value == null ? 0 : value;
	}
	public static Long nullCheck(Long value) 
	{
		return value == null ? 0 : value;
	}

	public static BigDecimal nullCheck(BigDecimal value) {
		return  value == null ? BigDecimal.ZERO.setScale(2) : value;
	}
	
	public static boolean isNullOrEmpty(final Map<?, ?> m) {
	    return m == null || m.isEmpty();
	}
	
	public static StringBuilder getFilterParams(String filterParam) {
		StringBuilder filterParams = new StringBuilder();
		if (filterParam != null && !filterParam.isEmpty()) {

			List<Filter> filterList = JsonUtil.getJsonFilterObject(filterParam);
				filterParams.append(" 1 = 1 ");
			for (Filter filter : filterList) {
				if ("lastName".equals(filter.getProperty())) {
					if(StringUtils.isNotEmpty(filterParams+""))
					filterParams.append(" AND lastName LIKE '%" + filter.getValue() + "%'");
					else
					filterParams.append(" lastName LIKE '%" + filter.getValue() + "%'");
				} else if ("firstName".equals(filter.getProperty())) {
					if(StringUtils.isNotEmpty(filterParams+""))
					filterParams.append(" AND firstName LIKE '%" + filter.getValue() + "%'");
					else
						filterParams.append("firstName LIKE '%" + filter.getValue() + "%'");
				} else if ("ssn".equals(filter.getProperty()) || "maskedSsn".equals(filter.getProperty())) {
					if(!CommonUtil.nullCheck(filterParams+"").isEmpty())
					filterParams.append(" AND ssn LIKE '%" + filter.getValue() + "%'");
					else
					filterParams.append(" ssn LIKE '%" + filter.getValue() + "%'");
				} else if ("unionId".equals(filter.getProperty())) {
					if(!CommonUtil.nullCheck(filterParams+"").equals(""))
					filterParams.append(" AND unionId LIKE '%" + filter.getValue() + "%'");
					else
					filterParams.append("AND unionId LIKE '%" + filter.getValue() + "%'");
				} else if ("scheduleCode".equals(filter.getProperty())) {
					if(!CommonUtil.nullCheck(filterParams+"").equals(""))
					filterParams.append(" AND scheduleCode LIKE '%" + filter.getValue() + "%'");
					else
					filterParams.append("scheduleCode LIKE '%" + filter.getValue() + "%'");
				} else if ("occupationCode".equals(filter.getProperty())) {
					if(!CommonUtil.nullCheck(filterParams+"").equals(""))
					filterParams.append(" AND occupationCode LIKE '%" + filter.getValue() + "%'");
					else
					filterParams.append("occupationCode LIKE '%" + filter.getValue() + "%'");
				} else if ("employeeType".equals(filter.getProperty())) {
					if(!CommonUtil.nullCheck(filterParams+"").equals(""))
					filterParams.append(" AND employeeType LIKE '%" + filter.getValue() + "%'");
					else
					filterParams.append("employeeType LIKE '%" + filter.getValue() + "%'");
				} else if ("corporationName".equals(filter.getProperty())) {
					if(!CommonUtil.nullCheck(filterParams+"").equals(""))
					filterParams.append(" AND corporationName LIKE '%" + filter.getValue() + "%'");
					else
					filterParams.append("corporationName LIKE '%" + filter.getValue() + "%'");
				}
			}
		}
		else {
			filterParams.append(" 1 = 1 ");
		}
		return filterParams;
	}
	//Adding Files to Zip
	public static void addReportsToZipFile(String fileName, File file, ZipOutputStream zos) throws FileNotFoundException, IOException {
		FileInputStream fis = new FileInputStream(file);
		ZipEntry zipEntry = new ZipEntry(fileName);
		zos.putNextEntry(zipEntry);

		byte[] bytes = new byte[1024];
		int length;
		while ((length = fis.read(bytes)) >= 0) {
			zos.write(bytes, 0, length);
		}
		zos.closeEntry();
		fis.close();
	}
	
	public static Boolean dateCheck (String date) {
		boolean valid = true;        
		try {
			LocalDate.parse(date);
		}catch (Exception e) {
            valid = false;
        }        
        return valid;        
	}
	
	public static Boolean birthDateCheckForHundredYears (String birthDate) {
		boolean invalidBirthDate = false;        
		SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
		Date dob;
		try {
			dob = sdf.parse(birthDate);
			String dtOfBirth=sdf.format(dob);			
			String currentDate = sdf.format(new Date());
			LocalDate todayDate = LocalDate.parse(currentDate);
			LocalDate birthday = LocalDate.parse(dtOfBirth);
			Period p = Period.between(birthday, todayDate);
			if(p.getYears()>100 || (p.getYears()==100 && (p.getMonths()>0||p.getDays()>0))) {
				invalidBirthDate = true; 
			} else if(birthday.isAfter(todayDate)) {
				invalidBirthDate = true; 
			} 
		} catch (ParseException e) {
			// TODO Auto-generated catch block
			invalidBirthDate = true;
		}		  
        return invalidBirthDate;        
	}
	
	public static String checkSSNIsValidOrNot (String ssn) {
		String errorSSNText = ApplicationConstants.EMPTY_STRING;		
		if(ApplicationConstants.EMPTY_STRING.equals(CommonUtil.nullCheck(ssn))) {
			errorSSNText+= "'SSN' is a required field";		
		}else {
			if ((ssn.length()!=9 || !Pattern.matches("\\d{9}", ssn))
					|| ssn.equals("123-45-6789")  || ssn.equals("123456789")) {
				errorSSNText += errorSSNText.length()>0 ? " | Invalid 'SSN'" : "Invalid 'SSN'" ;
			}else if (ssn.substring(0, 3).equals("000") || ssn.substring(0, 3).equals("666")) {
				errorSSNText += errorSSNText.length()>0 ? " | 'SSN' should not contain 000/666 at 1-3 position" : "'SSN' should not contain 000/666 at 1-3 position" ;
			}else if (ssn.substring(3, 5).equals("00")) {
				errorSSNText += errorSSNText.length()>0 ? " | 'SSN' should not contain 00 at 4-5 position" : "'SSN' should not contain 00 at 4-5 position" ;
			}else if (ssn.substring(5, 9).equals("0000")){
				errorSSNText += errorSSNText.length()>0 ? " | 'SSN' should not contain 0000 at 6-9 position" : "'SSN' should not contain 0000 at 6-9 position" ;
			}else if(ssn.startsWith("9")){
				errorSSNText += errorSSNText.length()>0 ? " | 'Employee cannot be saved with SSN starts with 9" : "Employee cannot be saved with SSN starts with 9" ;
			}
		}
		return errorSSNText;
	}
	
	public static boolean beforeAndAfterDateCheck (String givenDate, Integer dateDifference, String compareDifference){
		SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
		Boolean value = false;
		Date givenDt = null, checkDiffDate = null, todaysDate = new Date();
		try {
			givenDt = sdf.parse(givenDate);
			Calendar cal = Calendar.getInstance();
			if(compareDifference.equalsIgnoreCase("Month")){
				cal.add(Calendar.MONTH, dateDifference);
				checkDiffDate = cal.getTime();
			}else if(compareDifference.equalsIgnoreCase("Date")){
				cal.add(Calendar.DATE, dateDifference);
				checkDiffDate = cal.getTime();
			}
			if(givenDt.after(todaysDate)) {
				if(givenDt.after(checkDiffDate)){
					value = false;
				}else {
					value = true;
				}
			}else if(givenDt.before(todaysDate)) {
				if(givenDt.before(checkDiffDate)) {
					value = false;
				}else {
					value = true;
				}
			}
			return value;
		} catch (ParseException e) {
			// TODO Auto-generated catch block
			return value;
		}		
	}
   //Added for default value assignment
	public static <T> T assignDefaultValue(T value, T defaultValue) {
		return (value != null) ? value : defaultValue;
	}

	public static void checkConcurrencyControl(Integer dtoUpdateCount, Integer dbUpdateCount) throws Exception {
		if (!nullCheck(dtoUpdateCount).equals(nullCheck(dbUpdateCount))) {
			throw new Exception(ApplicationConstants.CONCURRENCY_ERROR);
		}
	}


	public static String encryptData(String str) {
		str = (str == null) ? "" : str;
		try {
			int key = 146;
			int pos = 0;
			String ostr = "";
			while (pos < str.length()) {
				ostr = ostr + fromCharCode(str.charAt(pos) ^ key);
				pos += 1;
			}

			return ostr;
		} catch (Exception ex) {
			logger.error("Error in encryptData : " + ex.getMessage());
			return "";
		}
	}


	// Safe method with type checking and casting
	public static <T> T handleNull(Object value, Class<T> clazz) {
		if (value == null) {
			return null;  // If value is null, return null
		}

		if (clazz.isInstance(value)) {
			return clazz.cast(value);  // Safely cast to the desired type
		} else {
			throw new IllegalArgumentException("Expected value of type " + clazz.getName() + " but got " + value.getClass().getName());
		}
	}

	public static String buildTaxJson(List<TaxCalculation> taxList) {
		String taxDataJson = "";
		try {
			ObjectMapper mapper = new ObjectMapper();
			ArrayNode arrayNode = mapper.createArrayNode();

			for (TaxCalculation obj : taxList) {
				ObjectNode node = mapper.createObjectNode();
				node.put("locationCode", obj.getLocationCode());
				node.put("uniqueTaxID", obj.getUniqueTaxID());
				node.put("description", obj.getDescription());
				node.put("taxAmt", obj.getTaxAmt().toString());
				node.put("grossWages", obj.getGrossWages().toString());
				node.put("subjectWages", obj.getSubjectWages().toString());
				node.put("grossSubjectWages", obj.getGrossSubjectWages().toString());
				arrayNode.add(node);
			}
			 taxDataJson = mapper.writerWithDefaultPrettyPrinter()
					.writeValueAsString(arrayNode);

		} catch (Exception e) {
			logger.error("Error converting TaxCalculation to JSON: " + e.getMessage());
		}
		return taxDataJson;
    }

	public static boolean isValidDirectory(String dir) {
		// Reject directory traversal patterns like '../', '..\', or absolute paths
		if (dir.contains("../") || dir.contains("..\\") || dir.equals("..")) {
			return false;
		}
		// Reject absolute paths (e.g., starts with '/' or 'C:\')
		if (dir.startsWith("/") || dir.startsWith("\\") || dir.matches("^[A-Za-z]:\\\\.*")) {
			return false;
		}
		return true;
	}
}