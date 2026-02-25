package com.capspay.controller;

import java.io.IOException;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.SQLException;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import org.apache.catalina.connector.ClientAbortException;
import org.apache.commons.lang3.StringEscapeUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.orm.jpa.JpaSystemException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseStatus;

import com.capspay.dao.common.CommonDao;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.StringUtils;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;

public class ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(ErrorHandlingController.class);
	@Autowired
	CommonDao commonDao;
	@ExceptionHandler({Exception.class, SQLException.class, NullPointerException.class})
	public String handleAllException(Exception ex, HttpServletRequest request, HttpServletResponse response) throws IOException {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();

		// Client disconnected before the response was written — do not attempt to write
		// a response body; doing so produces a second broken-pipe and hides the real error.
		if (ex instanceof ClientAbortException
				|| (ex.getCause() != null && ex.getCause() instanceof ClientAbortException)) {
			logger.warn("CLIENT DISCONNECTED [{}] uri={} rootCause={}",
					methodName, request.getRequestURI(), ExceptionUtils.getRootCauseMessage(ex));
			return null;
		}

		// JPA commit failures are server errors, not client errors — log them clearly.
		if (ex instanceof JpaSystemException
				|| ExceptionUtils.getRootCauseMessage(ex).contains("Unable to commit")) {
			logger.error("JPA COMMIT FAILURE [{}] uri={} rootCause={}",
					methodName, request.getRequestURI(), ExceptionUtils.getRootCauseMessage(ex), ex);
			commonDao.saveAPILog(methodName, "JPA_COMMIT_FAILURE",
					"JPA commit failed: " + ExceptionUtils.getStackTrace(ex), null);
			response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, ApplicationConstants.INTERNAL_ERROR);
			return null;
		}

		logger.error("Error message : " + ex.getMessage());
		logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
		commonDao.saveAPILog(methodName,"Exception", "Exception Occured due to : "+ExceptionUtils.getStackTrace(ex),null);

		response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
		if(ex.getMessage() == null
				|| ex.getMessage().equals("null")
				|| ex.getMessage().toLowerCase().contains("exception")
				|| ex.getMessage().toLowerCase().contains("unexpected")
				|| ex.getMessage().contains("Required request parameter")
				|| ex.getMessage().contains("Transaction silently rolled back")) {
			return ApplicationConstants.INTERNAL_ERROR;
		}
		return ex.getLocalizedMessage();
	}

	public String escapeHtml(String str) {
		return StringEscapeUtils.escapeHtml4(str);
	}
	
	public String sanitizePathTraversal(String filename) {
	  	Path p = Paths.get(filename);
	  	return p.getFileName().toString();
	}
	
	/**
	 * Removing all symbols from sql strings
	 * @param str
	 * @return
	 */
	public static String escapeSQL(String str) {
		str = str.replaceAll("[^a-zA-Z0-9#]", "");
		return str;
	}
	
	
	public String unescapeHtml(String str) {
		return StringEscapeUtils.unescapeHtml4(str);
	}

	/*******  Below changes for encoding post body in CapsPay 
	 * @throws Exception *************/
	public static <T> T encodeClass(Class<T> clazz, T t) throws RuntimeException {
		ObjectMapper mapper = new ObjectMapper();
		mapper.registerModule(new JavaTimeModule()); // Support Java 8 date/time types
		try {
			String str = mapper.writeValueAsString(t);
			str = StringUtils.htmlspecialcharsEncode(str);
			T result = mapper.readValue(str, clazz);
			return result;
		} catch (Exception e) {
			throw new RuntimeException(e.getMessage());
		} 
	}
	
	public  <T> T encodeClassList(TypeReference<T> clazz, T t) {
		ObjectMapper mapper = new ObjectMapper();
		mapper.registerModule(new JavaTimeModule()); // Support Java 8 date/time types
		try {
			String str = mapper.writeValueAsString(t);
			str = StringUtils.htmlspecialcharsEncode(str);
			T myObjects = mapper.readValue(str, clazz);
			return myObjects;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		} 
		return null;
	}
	
	public static <T> T decodeClass(Class<T> clazz, T t) {
		ObjectMapper mapper = new ObjectMapper();
		mapper.registerModule(new JavaTimeModule()); // Support Java 8 date/time types
		try {
			String str = mapper.writeValueAsString(t);
			str = StringUtils.htmlspecialcharsEncode(str);
			T result = mapper.readValue(str, clazz);
			return result;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		} 
		return null;
	}
	/******* Changes for encoding post body in CapsPay end here*************/
	
}
