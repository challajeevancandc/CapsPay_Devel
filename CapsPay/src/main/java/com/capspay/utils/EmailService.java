package com.capspay.utils;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.mail.MailSender;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.stereotype.Service;


@Service ("emailService")
public class EmailService {

	@Autowired
	private MailSender mailSender;
	
	private static final Logger logger = LoggerFactory.getLogger(EmailService.class);

	
	public void sendEmail(String toAddresses,  String ccAddresses, String subject, String message) {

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
			e.printStackTrace();
			logger.error(e.getMessage());
		}
		
	}
	
	public void setMailSender(MailSender mailSender) {
		this.mailSender = mailSender;
	}

}
