/**
 * 
 */
package com.capspay.util.aws;

import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.capspay.dto.common.ExternalRequestDto;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;

import com.amazonaws.auth.DefaultAWSCredentialsProviderChain;
import com.amazonaws.regions.Regions;
import com.amazonaws.services.sns.AmazonSNS;
import com.amazonaws.services.sns.AmazonSNSClientBuilder;
import com.amazonaws.services.sns.model.MessageAttributeValue;
import com.amazonaws.services.sns.model.PublishRequest;
import com.amazonaws.services.sns.model.PublishResult;
import com.capspay.dao.common.CommonDao;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.utils.ApplicationConstants;

/**
 * @author vyella
 *
 */
public class SNSSendMessage extends CommonProducer {
	private static final Logger logger = LoggerFactory.getLogger(SNSSendMessage.class);

	String topicArn;
	String region;
	
	@Autowired
	CommonDao commonDao;

	public SNSSendMessage(String topicArn, String region) {
		super();
		this.topicArn = topicArn;
		this.region = region;
	}
	

	@Override
	public boolean sendToQueue(String obj, String type, Priority priority, String invoiceGroupId, String timecardHeaderId) throws Exception {
			String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			ObjectMapper mapper = new ObjectMapper();
			Long payrollInputId = 0L;
			Integer updateUser = 0;
			//logger.debug("Sent To Queue has started ");
			if (ApplicationConstants.QUEUE_TYPE_PAIDGROSS.equalsIgnoreCase(type)) {
				commonDao.saveAPILog(methodName, type, "Sent To Queue has started for Timecard HeaderId:" + timecardHeaderId, null);
			} else if (ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST.equalsIgnoreCase(type)) {
				List<ExternalRequestDto> automationEmployeeData = mapper.readValue(obj, mapper.getTypeFactory().constructCollectionType(List.class, ExternalRequestDto.class));
				payrollInputId = automationEmployeeData.get(0).getUpdatePayrollInputId() != null ? automationEmployeeData.get(0).getUpdatePayrollInputId() : 0L;
				updateUser = automationEmployeeData.get(0).getUpdateUser() != null ? automationEmployeeData.get(0).getUpdateUser() : 0;
				commonDao.saveAPILog(methodName, type, "Sent To Queue has started for payrollInputId : " +  payrollInputId, updateUser != null ? updateUser.toString() : null);
			} else {
				commonDao.saveAPILog(methodName, type, "Sent To Queue has started for inv grp id:" + invoiceGroupId, null);
			}
			Map<String, MessageAttributeValue> messageAttributes = new HashMap<>();
			MessageAttributeValue messageAttributeValue = new MessageAttributeValue();
			messageAttributeValue.setDataType(String.class.getSimpleName());
			messageAttributeValue.setStringValue(type);
			
			messageAttributes.put(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE, messageAttributeValue);
			//logger.debug("The Message Attribute Value :" + messageAttributeValue);
			if (ApplicationConstants.QUEUE_TYPE_PAIDGROSS.equalsIgnoreCase(type)) {
				commonDao.saveAPILog(methodName, type, "The Message Attribute Value for Timecard HeaderId: "+ timecardHeaderId +" is: "+ messageAttributeValue, null);
			} else if (ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST.equalsIgnoreCase(type)) {
				commonDao.saveAPILog(methodName, type, "The Message Attribute Value for payrollInputId : "+ payrollInputId +" is: "+ messageAttributeValue, updateUser != null ? updateUser.toString() : null);
			} else {
				commonDao.saveAPILog(methodName, type, "The Message Attribute Value for inv grp id: "+ invoiceGroupId +" is: "+ messageAttributeValue, "");
			}
			if(ApplicationConstants.QUEUE_TYPE_TIMECARD.equals(type) && invoiceGroupId.contains("_")) {
				MessageAttributeValue msgAttrProject = new MessageAttributeValue();
				msgAttrProject.setDataType(String.class.getSimpleName());
				msgAttrProject.setStringValue(invoiceGroupId.split("_")[0]);
				//logger.debug("The Message Attribute Project :" + msgAttrProject);
				commonDao.saveAPILog(methodName, type, "The Message Attribute Project for inv grp id: "+ invoiceGroupId +" is: "+msgAttrProject, null);
				MessageAttributeValue msgAttrPackageTrackingId = new MessageAttributeValue();
				msgAttrPackageTrackingId.setDataType(String.class.getSimpleName());
				msgAttrPackageTrackingId.setStringValue(invoiceGroupId.split("_")[1]);
				//logger.debug("The Message Attribute Package ID :" + msgAttrPackageTrackingId);
				commonDao.saveAPILog(methodName, type, "The Message Attribute Package ID  for inv grp id: "+ invoiceGroupId +" is: "+msgAttrPackageTrackingId, null);
				messageAttributes.put(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_PROJECT, msgAttrProject);
				messageAttributes.put(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_PACKAGE_ID, msgAttrPackageTrackingId);
			} else if(ApplicationConstants.QUEUE_TYPE_PAIDGROSS.equals(type)) {
				MessageAttributeValue messageAttributeHeaderValue = new MessageAttributeValue();
				messageAttributeHeaderValue.setDataType(String.class.getSimpleName());
				messageAttributeHeaderValue.setStringValue(timecardHeaderId);
				messageAttributes.put(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_PAIDGROSS, messageAttributeHeaderValue);
			} else if(ApplicationConstants.QUEUE_TYPE_SUBMIT_REPORT.equals(type)) {
				MessageAttributeValue messageAttributeHeaderValue = new MessageAttributeValue();
				messageAttributeHeaderValue.setDataType(String.class.getSimpleName());
				messageAttributeHeaderValue.setStringValue(invoiceGroupId);
				messageAttributes.put(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_SUBMITREPORT, messageAttributeHeaderValue);
			} else if(ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST.equals(type)) {
				MessageAttributeValue messageAttributeHeaderValue = new MessageAttributeValue();
				messageAttributeHeaderValue.setDataType(String.class.getSimpleName());
				messageAttributeHeaderValue.setStringValue(payrollInputId.toString());
				messageAttributes.put(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_EXTERNALREQUEST, messageAttributeHeaderValue);
			} else {
				MessageAttributeValue messageAttributeValueInvGrp = new MessageAttributeValue();
				messageAttributeValueInvGrp.setDataType(String.class.getSimpleName());
				messageAttributeValueInvGrp.setStringValue(invoiceGroupId);
				//logger.debug("The Message Attribute Invoice Group :" + messageAttributeValueInvGrp);
				commonDao.saveAPILog(methodName, type, "The Message Attribute Invoice Group :" + messageAttributeValueInvGrp.getStringValue(), null);
				messageAttributes.put(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_INVGRP, messageAttributeValueInvGrp);		
			}
			
			Regions regions = Regions.fromName(region);
			//logger.debug("Region :" + regions);
			if (ApplicationConstants.QUEUE_TYPE_PAIDGROSS.equalsIgnoreCase(type)) {
				commonDao.saveAPILog(methodName, type, "The Region for Timecard for TimecardHeaderid: "+timecardHeaderId +" is: "+ regions, null);
			} else if (ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST.equalsIgnoreCase(type)) {
				commonDao.saveAPILog(methodName, type, "The Region for External Request for payrollInputId: "+payrollInputId +" is: "+ regions, updateUser != null ? updateUser.toString() : null);
			} else {
				commonDao.saveAPILog(methodName, type, "The Region for Invoice Group for inv grp id: "+invoiceGroupId +" is: "+ regions, null);
			}
			AmazonSNS awsSNS = AmazonSNSClientBuilder.standard().withCredentials(new DefaultAWSCredentialsProviderChain())
					.withRegion(regions)
					.build();
			if(awsSNS.listTopics().getTopics() == null || awsSNS.listTopics().getTopics().isEmpty()) {
				return false;
			}
			PublishRequest publishReq = new PublishRequest()
					.withTopicArn(topicArn)
					.withMessage(obj).withMessageAttributes(messageAttributes);
			if (ApplicationConstants.QUEUE_TYPE_PAIDGROSS.equalsIgnoreCase(type)) {
				commonDao.saveAPILog(methodName, "PublishMessage", "The publish request for Timecard HeaderId: "+timecardHeaderId +" is: "+ publishReq, null);
			} else if (ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST.equalsIgnoreCase(type)) {
				commonDao.saveAPILog(methodName, "PublishMessage", "The publish request for payrollInputId : "+payrollInputId +" is: "+ publishReq, updateUser != null ? updateUser.toString() : null);
			} else {
				commonDao.saveAPILog(methodName, "PublishMessage", "The publish request for inv grp id: "+invoiceGroupId +" is: "+ publishReq, null);
			}

			PublishResult publishResult = awsSNS.publish(publishReq);
			if (ApplicationConstants.QUEUE_TYPE_PAIDGROSS.equalsIgnoreCase(type)) {
				commonDao.saveAPILog(methodName, "PublishResponse", "The message id for Timecard HeaderId: "+timecardHeaderId +" is: "+ publishResult.getMessageId(), null);
			} else if (ApplicationConstants.QUEUE_TYPE_EXTERNAL_REQUEST.equalsIgnoreCase(type)) {
				commonDao.saveAPILog(methodName, "PublishResponse", "The message id for payrollInputId : "+payrollInputId +" is: "+ publishResult.getMessageId(), updateUser != null ? updateUser.toString() : null);
			} else {
				commonDao.saveAPILog(methodName, "PublishResponse", "The message id for inv grp id: "+invoiceGroupId +" is: "+ publishResult.getMessageId(), null);
			}

			return true;
		} catch (Exception e) {
			//logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			commonDao.saveAPILog(methodName, type, "Exception Message for id: "+(invoiceGroupId == null ? timecardHeaderId : invoiceGroupId)+": "+e.getStackTrace()[1].getClassName()+" and Method :"+e.getStackTrace()[1].getMethodName()+":"+e.getMessage(), null);
			return false;
		}
	}
}
