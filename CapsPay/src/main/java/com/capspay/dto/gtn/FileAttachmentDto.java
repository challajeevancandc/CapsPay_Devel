package com.capspay.dto.gtn;

import java.io.File;
import java.io.Serializable;

public class FileAttachmentDto implements Serializable {

	private static final long serialVersionUID = 1L;

	String fileName;
	File file;

	public String getFileName() {
		return fileName;
	}

	public void setFileName(String fileName) {
		this.fileName = fileName;
	}

	public File getFile() {
		return file;
	}

	public void setFile(File file) {
		this.file = file;
	}

}
