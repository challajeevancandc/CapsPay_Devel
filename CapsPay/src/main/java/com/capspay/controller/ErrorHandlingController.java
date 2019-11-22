package com.capspay.controller;

import java.sql.SQLException;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.ResponseStatus;

import com.capspay.utils.StringUtils;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

public class ErrorHandlingController {
	
	
	@ExceptionHandler({Exception.class, SQLException.class, NullPointerException.class})
	@ResponseStatus(value = HttpStatus.BAD_REQUEST)
	@ResponseBody
	public ErrorResponseVO handleAllException(Exception ex) {
		System.out.println("InSide handleAllException " + ex.getMessage());
		ex.printStackTrace();
		ErrorResponseVO vo = new ErrorResponseVO();
		if(ex.getMessage() == null 
				|| ex.getMessage().equals("null") 
				|| ex.getMessage().toLowerCase().contains("exception") 
				|| ex.getMessage().toLowerCase().contains("unexpected")) {
			vo.setMessage(HttpStatus.INTERNAL_SERVER_ERROR.name());
			return vo;
		}
		vo.setMessage(ex.getLocalizedMessage());
		return vo;
	}
	
	
	
	
	/*******  Below changes for encoding post body in CapsPay *************/
	public static <T> T encodeClass(Class<T> clazz, T t) {
		ObjectMapper mapper = new  ObjectMapper();
		try {
			String str = mapper.writeValueAsString(t);
			str = StringUtils.htmlspecialcharsEncode(str);
			T result = mapper.readValue(str, clazz);
			return result;
		} catch (Exception e) {
			e.printStackTrace();
		} 
		return null;
	}
	
	public  <T> T encodeClassList(TypeReference<T> clazz, T t) {
		ObjectMapper mapper = new  ObjectMapper();
		try {
			String str = mapper.writeValueAsString(t);
			str = StringUtils.htmlspecialcharsEncode(str);
			T myObjects = mapper.readValue(str, clazz);
			return myObjects;
		} catch (Exception e) {
			e.printStackTrace();
		} 
		return null;
	}
	/******* Changes for encoding post body in CapsPay end here*************/
	
	private class ErrorResponseVO {
		private String message;

		public String getMessage() {
			return message;
		}

		public void setMessage(String message) {
			this.message = message;
		}
	}
}
