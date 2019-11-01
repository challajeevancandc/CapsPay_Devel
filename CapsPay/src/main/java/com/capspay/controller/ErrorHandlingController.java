package com.capspay.controller;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.ResponseStatus;

import com.capspay.utils.StringUtils;
import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;

public class ErrorHandlingController {
	
	@ExceptionHandler(Exception.class)
	@ResponseBody
	@ResponseStatus(value = HttpStatus.BAD_REQUEST)
	public String handleException(Exception e) {
		e.printStackTrace();
		return e.getLocalizedMessage();
	}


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
			System.out.println("Instance of list");
			T myObjects = mapper.readValue(str, clazz);
			return myObjects;
		} catch (Exception e) {
			e.printStackTrace();
		} 
		return null;
	}
}
