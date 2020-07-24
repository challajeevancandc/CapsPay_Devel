package com.capspay.dto.projects;

import java.io.Serializable;

public class ETCProjectAdminDataDto implements Serializable {

	private static final long serialVersionUID = 6157484434310543402L;
	
	private String projectadminemail;	
	private String ccaddress;
	private String subject;
	
	public String getProjectadminemail() {
		return projectadminemail;
	}
	public void setProjectadminemail(String projectadminemail) {
		this.projectadminemail = projectadminemail;
	}
	public String getCcaddress() {
		return ccaddress;
	}
	public void setCcaddress(String ccaddress) {
		this.ccaddress = ccaddress;
	}
	public String getSubject() {
		return subject;
	}
	public void setSubject(String subject) {
		this.subject = subject;
	}
	
}
