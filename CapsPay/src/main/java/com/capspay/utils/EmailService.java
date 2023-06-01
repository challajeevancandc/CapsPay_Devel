package com.capspay.utils;

import java.util.List;

import javax.mail.internet.MimeMessage;

import org.apache.commons.lang.StringUtils;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Service;

import com.capspay.dao.common.CommonDao;
import com.capspay.dto.gtn.FileAttachmentDto;


@Service ("emailService")
public class EmailService {

	@Autowired
	private JavaMailSender mailSender;
	
	@Autowired
	CommonDao commonDao;
	
	private static final Logger logger = LoggerFactory.getLogger(EmailService.class);

	
	public void sendEmail(String toAddresses,  String ccAddresses, String subject, String message) {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		commonDao.saveAPILog(methodName, "GTN", "sendEmail",null);
		try {
			SimpleMailMessage smm = new SimpleMailMessage();
			
			smm.setTo(toAddresses.split(ApplicationConstants.STR_COMMA));
			smm.setFrom(ApplicationConstants.FROM_ADDRESS);
			
			if (ccAddresses != null && !ccAddresses.isEmpty()) {
				smm.setCc(ccAddresses.split(ApplicationConstants.STR_COMMA));
			}
			
			smm.setSubject(subject);
			smm.setText(message);
			mailSender.send(smm);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			 commonDao.saveAPILog(methodName, "GTN", "Exception Message : "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
			logger.error(e.getMessage());
		}
		
	}
	
	public void sendEmailWithAttachments(String toAddresses,  String ccAddresses, String subject, String textMessage, List<FileAttachmentDto> fileList) {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();	
		try {
			
			 MimeMessage message = mailSender.createMimeMessage();
			 
			 MimeMessageHelper helper = new MimeMessageHelper(message, true);
			
			 helper.setTo(toAddresses.split(ApplicationConstants.STR_COMMA));
			 helper.setFrom(ApplicationConstants.FROM_ADDRESS);
			
			if (ccAddresses != null && !ccAddresses.isEmpty()) {
				helper.setCc(ccAddresses.split(ApplicationConstants.STR_COMMA));
			}
			
			helper.setSubject(subject);
			helper.setText(textMessage);
			
			if (fileList != null && !fileList.isEmpty()) {
				for (FileAttachmentDto fileAttachmentDto : fileList) {
					
					if (StringUtils.isNotBlank(fileAttachmentDto.getFileName())) {
						helper.addAttachment(fileAttachmentDto.getFileName(), fileAttachmentDto.getFile());	
					} else {
						helper.addAttachment(fileAttachmentDto.getFile().getName(), fileAttachmentDto.getFile());
					}
				}
			}
			
			mailSender.send(message);
				
			commonDao.saveAPILog(methodName, "SendInvoicePacketEmail", "Email has been sent ", null);
		} catch (Exception e) {			
			commonDao.saveAPILog(methodName, "SendInvoicePacketEmail", "Failed to send email | "+"Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), null);
		}
		
	}
	
	public void sendEmailInHTMLFormat(String toAddresses,  String ccAddresses, String subject, String textMessage) {
		try {
			 MimeMessage message = mailSender.createMimeMessage();
			 
			 MimeMessageHelper helper = new MimeMessageHelper(message, true);
			
			 helper.setTo(toAddresses.split(ApplicationConstants.STR_COMMA));
			 helper.setFrom(ApplicationConstants.FROM_ADDRESS);
			
			if (ccAddresses != null && !ccAddresses.isEmpty()) {
				helper.setCc(ccAddresses.split(ApplicationConstants.STR_COMMA));
			}
			
			helper.setSubject(subject);
			helper.setText(textMessage, true);
			
			mailSender.send(message);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.error(e.getMessage());
		}
	}
	
	public void setMailSender(JavaMailSender mailSender) {
		this.mailSender = mailSender;
	}

}
