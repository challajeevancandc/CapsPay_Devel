package com.capspay.service.common.impl;


import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Service;

import com.amazonaws.services.sqs.AmazonSQS;
import com.amazonaws.services.sqs.AmazonSQSClientBuilder;
import com.amazonaws.services.sqs.model.PurgeQueueRequest;
import com.capspay.service.common.MessageQueueService;
import com.capspay.utils.ApplicationConstants;

@Service
public class MessageQueueServiceImpl  implements MessageQueueService {

	private static final Logger logger = LoggerFactory.getLogger(MessageQueueServiceImpl.class);
	
	
	
	@Autowired
	Environment environment;
	
	@Override
	public boolean purgeAll(String status) {
		final AmazonSQS sqs = AmazonSQSClientBuilder.standard()
		        .withRegion(environment.getProperty("AWS_REGION"))
		        .withCredentials(new com.amazonaws.auth.DefaultAWSCredentialsProviderChain())
		        .build();
		if(status == null) {
			status = "ALL";
		}
		
		if(status.equals("ALL") || status.equals(ApplicationConstants.QUEUE_TYPE_GTN)) {
			PurgeQueueRequest   purgeQueueRequestGtn= new PurgeQueueRequest();
			purgeQueueRequestGtn.setQueueUrl(environment.getProperty("GTN_QUEUE_URL"));
			sqs.purgeQueue(purgeQueueRequestGtn);
		}
		if(status.equals("ALL") || status.equals(ApplicationConstants.QUEUE_TYPE_RPT)) {
			PurgeQueueRequest   purgeQueueRequestForReport= new PurgeQueueRequest();
			purgeQueueRequestForReport.setQueueUrl(environment.getProperty("REPORT_QUEUE_URL"));
			sqs.purgeQueue(purgeQueueRequestForReport);
		}
		
		if(status.equals("ALL") || status.equals(ApplicationConstants.QUEUE_TYPE_CHKPRINT)) {
			PurgeQueueRequest   purgeQueueRequestCheck= new PurgeQueueRequest();
			purgeQueueRequestCheck.setQueueUrl(environment.getProperty("CHECK_QUEUE_URL"));
			sqs.purgeQueue(purgeQueueRequestCheck);
		}
		
		if(status.equals("ALL") || status.equals(ApplicationConstants.QUEUE_TYPE_INVOICE)) {
			PurgeQueueRequest   purgeQueueRequestCheck= new PurgeQueueRequest();
			purgeQueueRequestCheck.setQueueUrl(environment.getProperty("INVOICE_QUEUE_URL"));
			sqs.purgeQueue(purgeQueueRequestCheck);
		}
		if(status.equals("ALL") || status.equals(ApplicationConstants.QUEUE_TYPE_TIMECARD)) {
			PurgeQueueRequest   purgeQueueRequestCheck= new PurgeQueueRequest();
			purgeQueueRequestCheck.setQueueUrl(environment.getProperty("TIMECARD_QUEUE_URL"));
			sqs.purgeQueue(purgeQueueRequestCheck);
		}
		if(status.equals("ALL") || status.equals(ApplicationConstants.QUEUE_TYPE_PAIDGROSS)) {
			PurgeQueueRequest   purgeQueueRequestCheck= new PurgeQueueRequest();
			purgeQueueRequestCheck.setQueueUrl(environment.getProperty("PAID_GROSS_QUEUE_URL"));
			sqs.purgeQueue(purgeQueueRequestCheck);
		}
		if(status.equals("ALL") || status.equals(ApplicationConstants.QUEUE_TYPE_SUBMIT_REPORT)) {
			PurgeQueueRequest   purgeQueueRequestCheck= new PurgeQueueRequest();
			purgeQueueRequestCheck.setQueueUrl(environment.getProperty("SUBMIT_REPORT_QUEUE_URL"));
			sqs.purgeQueue(purgeQueueRequestCheck);
		}
		if(status.equals("ALL") || status.equals(ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST)) {
			PurgeQueueRequest   purgeQueueRequestCheck= new PurgeQueueRequest();
			purgeQueueRequestCheck.setQueueUrl(environment.getProperty("EXTERNAL_REQUEST_QUEUE_URL"));
			sqs.purgeQueue(purgeQueueRequestCheck);
		}
		return false;
	}
}