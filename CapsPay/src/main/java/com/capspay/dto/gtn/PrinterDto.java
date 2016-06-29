package com.capspay.dto.gtn;

import java.io.Serializable;

import com.capspay.utils.PrinterType;

public class PrinterDto implements Serializable {
	
	private static final long serialVersionUID = 5786849909917283650L;
	
	private String name;
	private PrinterType type;
	
	public String getName() {
		return name;
	}
	public void setName(String name) {
		this.name = name;
	}
	public PrinterType getType() {
		return type;
	}
	public void setType(PrinterType type) {
		this.type = type;
	}	
	
}