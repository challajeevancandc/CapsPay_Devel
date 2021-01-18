package com.capspay.utils;

import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.itextpdf.text.pdf.PdfStructTreeController.returnType;
import com.jcraft.jsch.ChannelSftp;
import com.jcraft.jsch.JSch;
import com.jcraft.jsch.JSchException;
import com.jcraft.jsch.Session;
import com.jcraft.jsch.SftpException;

public class CommonUtil {
	public static final ObjectMapper mapper = new ObjectMapper();

	static final ObjectMapper mapper = new ObjectMapper();
public class CommonUtil {
	private static final Logger logger = LoggerFactory.getLogger(CommonUtil.class);
    static final ObjectMapper mapper = new ObjectMapper();
	public static String Decrypt(String str) {
		if (str == null) str = "";
		str = (str == "undefined" || str == "null") ? "" : str;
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
		if(strBankRoute.length() > 9) {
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
            session = jsch.getSession(userName, hostName, sftpPort);
            session.setConfig(ApplicationConstants.SFTP_HOST_KEY, "no");
            session.setPassword(password);
            session.connect();
        } catch (JSchException e) {
        	logger.info(e.getLocalizedMessage());
        	count = count + 1;
        	try {
	        	if (count == 1) {
	        		logger.info("Trying to reconnect SSH host after 30 seconds");
	        		Thread.sleep(30000L);
	        		session = createSSHSession(hostName, sftpPort, userName, password, count);
	        	}
        	} catch (Exception ex) {
        		logger.info(ex.getLocalizedMessage());
        	}
        }
		return session;
	}
	
	public static ChannelSftp createSFTPChannel(Session session) throws JSchException {
		ChannelSftp sftpChannel = null;
		try {
			sftpChannel = (ChannelSftp) session.openChannel("sftp");
			sftpChannel.connect();
		} catch(JSchException e) {
			logger.info("Failed to connect SFTP Channel:" + e.getLocalizedMessage());
		}
		return sftpChannel;
	}
	
	public static void checkFileExist(ChannelSftp sftpChannel, String fileName, String fileOutPath) {
		try {
        	String path = null;
    		try {
    			path = sftpChannel.ls(fileName).toString();
    		} catch (SftpException e) {
    			if (e.id == ChannelSftp.SSH_FX_NO_SUCH_FILE) {
    				logger.info("File not exists: " + e.getLocalizedMessage());
    			}
    		}
    		if (path != null) {
                if (path.contains(fileName)) {
                	logger.info("File exists and accessing to read");
                    sftpChannel.get(fileOutPath + fileName, fileOutPath);
                    logger.info("File exists and saved in tmp");
                }
    		}
        } catch (SftpException e) {
        	logger.info(e.getLocalizedMessage());
        }
	}
	
	public static void closeSSHConnection(Session session, ChannelSftp sftpChannel) {
		sftpChannel.exit();
        session.disconnect();
	}
}