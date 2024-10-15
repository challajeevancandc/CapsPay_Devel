package com.capspay.quartz.schedule;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.List;
import java.util.ResourceBundle;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Component;

import com.capspay.dao.common.CommonDao;
import com.capspay.dao.eor.EorDao;
import com.capspay.dao.eor.InvoiceDao;
import com.capspay.dto.client.CodClientEmailDto;
import com.capspay.model.system.ScheduleErrorLog;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.EmailService;

import jj2000.j2k.codestream.HeaderInfo.COD;

import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Component("automateSendCODClientEmailService")
public class AutomateSendCODClientEmailService {
	private static final Logger logger = LoggerFactory.getLogger(AutomateSendCODClientEmailService.class);

	@Autowired
	Environment environment;
	
	@Autowired
	InvoiceDao invoiceDao;
	
	@Autowired
	EmailService emailService;
	
	@Autowired
	CommonDao commonDao;

	@Autowired
	EorDao eorDao;
	
	public void sendCODClientEmails() {
		commonDao.saveScheduleJobLog(EMPTY_STRING, "COD_Cl_Email", "Email sending process STARTED");
		try {
			String scheduleJob = ScheduleErrorLog.FR_FOLLOW_UP_JOB;
			String interval = new SimpleDateFormat("HH:mm").format(Calendar.getInstance().getTime());
			
			int isCheckIntervalEnabled = 0;
			String emailStatus = "";
			isCheckIntervalEnabled = CommonUtil.nullCheck(eorDao.fetchScheduleJobIntervalDetails(interval,scheduleJob));
			if(isCheckIntervalEnabled == 1) {
				List<CodClientEmailDto> CodClientEmailDetails = invoiceDao.getCodClientEmailDetails();
				if(CodClientEmailDetails != null) {
					commonDao.saveScheduleJobLog(EMPTY_STRING, "COD_Cl_Email", "Total "+CodClientEmailDetails.size()+" list of detail found");
					for(CodClientEmailDto details : CodClientEmailDetails){
						String invoiceGroupId = String.valueOf(details.getinvoiceGroupId());
						if((EMPTY_STRING.equalsIgnoreCase(CommonUtil.nullCheck(details.getFrFirstFollowedUpOn())) && CommonUtil.nullCheck(details.getFrFollowedUpCount()) == 0
								&& details.getAchDebitedHours() >= CommonUtil.nullCheck(details.getFrFirstFollowUpHours()))){
							commonDao.saveScheduleJobLog(invoiceGroupId, "COD_Cl_Email", "Ready to send First FR Email.");
							emailStatus = sendMail(details);
							if(emailStatus.contains("Break")){
								break;
							}
							if(emailStatus.contains("successfully")) {
								invoiceDao.updateFrFirstFollowUp(details.getinvoiceGroupId());
							}
							commonDao.saveScheduleJobLog(invoiceGroupId, "COD_Cl_Email",emailStatus.substring(0, emailStatus.length()>100?99:emailStatus.length()));
						}else if((CommonUtil.nullCheck(details.getFrFirstFollowedUpOn())  != null && CommonUtil.nullCheck(details.getFrFollowedUpCount()) >= 1
								&& details.getFrFirstFollowedUpOnHours() >= CommonUtil.nullCheck(details.getFrFirstFollowUpHours()))){
							int sentEmailCount = details.getFrFollowedUpCount() - 1;
							commonDao.saveScheduleJobLog(invoiceGroupId, "COD_Cl_Email", "Ready to send FR Email for count time " + sentEmailCount );
							emailStatus = sendMail(details);
							if(emailStatus.contains("Break")){
								break;
							}
							if(emailStatus.contains("successfully")) {
								invoiceDao.updateFrFollowUp(details.getinvoiceGroupId());
							}
							commonDao.saveScheduleJobLog(invoiceGroupId, "COD_Cl_Email", emailStatus.substring(0, emailStatus.length()>100?99:emailStatus.length()));
						}
					}
				} else {
					commonDao.saveScheduleJobLog(EMPTY_STRING, "COD_Cl_Email", "No list found to send mail");
				}
			}else {
				commonDao.saveScheduleJobLog(EMPTY_STRING, "COD_Cl_Email", "Schedule job interval is not enabled.");
			}
			
		}catch(Exception e) {
			
			commonDao.saveScheduleJobLog(EMPTY_STRING, "COD_Cl_Email",e.getMessage());
		}
		
	}
	

	public String sendMail(CodClientEmailDto details) {
		String emailStatus = "";
		String batchnumber = CommonUtil.nullCheck(details.getBatchId());
	try {
		
		String toAddress = details.getEmailRecipients();
		Boolean checkEmailAddress = toAddress.isEmpty();
		String ccAddress = details.getCoEmail();
		ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
		String serverEnvironment = resource.getString("serverEnvironment");
		String clientName = details.getClientName();
		String project = details.getProjectName();
		String workPeriod = details.getWorkPeriod();
		String invoiceNumber = details.getInvoiceNumber();
		BigDecimal totalinvoiceAmmount = details.getInvoiceAmount();
		String subject = "";
		StringBuilder message = new StringBuilder();
		String environmentName = "";
		if (!"PROD".equals(serverEnvironment)) {
			environmentName = serverEnvironment + " - ";
		}
		
		  if(environmentName.contains("${siteEnv}") ) { 
			  emailStatus = "Break"; 
			  return emailStatus; 
		  }
		 
		if(toAddress != null && !toAddress.isEmpty() && !checkEmailAddress) {
			String[]emailAddress = toAddress.split(",");
			StringBuilder email = new StringBuilder();
			final String PATTERN = "^[_A-Za-z0-9-\\+]+(\\.[_A-Za-z0-9-]+)*@[A-Za-z0-9-]+(\\.[A-Za-z0-9]+)*(\\.[A-Za-z]{2,})$";
			Pattern pattern = Pattern.compile(PATTERN);
			for(int i=0; i<=emailAddress.length-1; i++) {
				Matcher matcher = pattern.matcher(emailAddress[i].trim());
				if(matcher.matches()){
					email.append(i==0 ? emailAddress[i] : ",").append(emailAddress[i]);
				  }
			}
			if(email.toString().isEmpty()) {
				emailStatus = batchnumber+" No valid Email Address Avaliable";
				return emailStatus;
			}
			details.setEmailRecipients(email.toString());
			toAddress = details.getEmailRecipients();
		}else {
			emailStatus = batchnumber+" Email Address not avaliable";
			return emailStatus;
		}
		if(details.getInvoiceNumber().contains(",")) {
			subject = environmentName+"Payment Due Notification ";
		}else {
			subject = environmentName+"Payment Due Notification for Invoice "+details.getInvoiceNumber() ;
		}
		
		message.append("Hello Client, Please advise us on the payment status of the following approved pending invoice:" );
		message.append("\n\nClient Name			: ").append(clientName);
		message.append("\nProject				: ").append(project);
		message.append("\nBatch Number			: ").append(batchnumber);
		message.append("\nWork Dates			: ").append(workPeriod);
		message.append("\nInvoice Number			: ").append(invoiceNumber);
		message.append("\nTotal Invoice Amount		: ").append(totalinvoiceAmmount);
		message.append("\n\nShould you have any question about the invoice amount or need a copy of the invoice, please do not hesitate to contact your payroll coordinator, copied here.\r\n"
				+ "Thank you in advance for your time, we look forward to hearing from you soon!");
		message.append("\n\nThanks\nCapsPay Team");
			emailService.sendEmail(toAddress, ccAddress, subject, message.toString());
			emailStatus = batchnumber+" Email successfully sent";
			return emailStatus;
		} catch(Exception e){
			emailStatus = batchnumber+" Failed sending Email";
			return emailStatus;
		}
	
	}
}