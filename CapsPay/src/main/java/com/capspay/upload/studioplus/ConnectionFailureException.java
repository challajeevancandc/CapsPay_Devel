package com.capspay.upload.studioplus;

public class ConnectionFailureException extends Exception{
	
	private static final long serialVersionUID = 1L;
	
	private String message = "";
	
	public ConnectionFailureException(String message){
		this.message=message;
	}
	
	@Override
	public String getMessage(){
		return message;
	}

}
