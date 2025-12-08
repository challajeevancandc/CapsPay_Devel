package com.capspay.controller;

import com.capspay.dao.common.CommonDao;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.StringUtils;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import org.apache.commons.lang3.StringEscapeUtils;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.ResponseStatus;

import java.nio.file.Path;
import java.nio.file.Paths;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.Map;

public class ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(ErrorHandlingController.class);
	@Autowired
	CommonDao commonDao;
	@ExceptionHandler({Exception.class, SQLException.class, NullPointerException.class})
	@ResponseStatus(value = HttpStatus.BAD_REQUEST)
	public String handleAllException(Exception ex) {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		logger.error("Error message : " + ex.getMessage());
		logger.error("Exception in Class : "+ex.getStackTrace()[1].getClassName()+" and Method : "+ex.getStackTrace()[1].getMethodName()+" : "+ex.getMessage());
		commonDao.saveAPILog(methodName,"Exception", "Exception Occured due to : "+ExceptionUtils.getStackTrace(ex),null);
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

    @ExceptionHandler(MethodArgumentNotValidException.class)
    @ResponseStatus(value = HttpStatus.BAD_REQUEST)
    @ResponseBody
    public ResponseEntity<Map<String, String>> handleValidationExceptions(MethodArgumentNotValidException ex) {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        logger.error("Validation error in method: " + methodName);

        Map<String, String> errors = new HashMap<>();
        ex.getBindingResult().getAllErrors().forEach((error) -> {
            String fieldName = ((FieldError) error).getField();
            String errorMessage = error.getDefaultMessage();
            errors.put(fieldName, errorMessage);
        });

        return new ResponseEntity<>(errors, HttpStatus.BAD_REQUEST);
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
