/**
 * 
 */
package com.capspay.util.aws;

import java.util.HashMap;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.amazonaws.auth.DefaultAWSCredentialsProviderChain;
import com.amazonaws.regions.Regions;
import com.amazonaws.services.sns.AmazonSNS;
import com.amazonaws.services.sns.AmazonSNSClientBuilder;
import com.amazonaws.services.sns.model.MessageAttributeValue;
import com.amazonaws.services.sns.model.PublishRequest;
import com.capspay.controller.gtn.GtnController;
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

	public SNSSendMessage(String topicArn, String region) {
		super();
		this.topicArn = topicArn;
		this.region = region;
	}

	@Override
	public boolean sendToQueue(String obj, String type, Priority priority, String invoiceGroupId) throws Exception {
		try {
			logger.debug("Sent To Queue has started ");
			Map<String, MessageAttributeValue> messageAttributes = new HashMap<>();
			MessageAttributeValue messageAttributeValue = new MessageAttributeValue();
			messageAttributeValue.setDataType(String.class.getSimpleName());
			messageAttributeValue.setStringValue(type);
			
			messageAttributes.put(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE, messageAttributeValue);
			logger.debug("The Message Attribute Value :" + messageAttributeValue);
			if(ApplicationConstants.QUEUE_TYPE_TIMECARD.equals(type) && invoiceGroupId.contains("_")) {
				MessageAttributeValue msgAttrProject = new MessageAttributeValue();
				msgAttrProject.setDataType(String.class.getSimpleName());
				msgAttrProject.setStringValue(invoiceGroupId.split("_")[0]);
				logger.debug("The Message Attribute Project :" + msgAttrProject);
				MessageAttributeValue msgAttrPackageTrackingId = new MessageAttributeValue();
				msgAttrPackageTrackingId.setDataType(String.class.getSimpleName());
				msgAttrPackageTrackingId.setStringValue(invoiceGroupId.split("_")[1]);
				logger.debug("The Message Attribute Package ID :" + msgAttrPackageTrackingId);
				messageAttributes.put(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_PROJECT, msgAttrProject);
				messageAttributes.put(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_PACKAGE_ID, msgAttrPackageTrackingId);
			}else {
				MessageAttributeValue messageAttributeValueInvGrp = new MessageAttributeValue();
				messageAttributeValueInvGrp.setDataType(String.class.getSimpleName());
				messageAttributeValueInvGrp.setStringValue(invoiceGroupId);
				logger.debug("The Message Attribute Invoice Group :" + messageAttributeValueInvGrp);
				messageAttributes.put(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_INVGRP, messageAttributeValueInvGrp);		
			}
			
			Regions regions = Regions.fromName(region);
			logger.debug("Region :" + regions);
			AmazonSNS awsSNS = AmazonSNSClientBuilder.standard().withCredentials(new DefaultAWSCredentialsProviderChain())
					.withRegion(regions)
					.build();
			if(awsSNS.listTopics().getTopics() == null || awsSNS.listTopics().getTopics().isEmpty()) {
				return false;
			}
			PublishRequest publishReq = new PublishRequest()
					.withTopicArn(topicArn)
					.withMessage(obj).withMessageAttributes(messageAttributes);
			awsSNS.publish(publishReq);
			logger.debug("The publish request :" + publishReq);
			return true;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			return false;
		}
	}
}
