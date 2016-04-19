package com.capspay.utils.reports;

public class InvalidPrinterException extends Exception {
	private static final long serialVersionUID = 8567247849982034835L;
	
	private String message = "";
	
	public InvalidPrinterException(String message){
		this.message=message;
	}
	
	@Override
	public String getMessage(){
		return message;
	}
}
