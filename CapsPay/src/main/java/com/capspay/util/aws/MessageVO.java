package com.capspay.util.aws;

import java.io.Serializable;
import java.util.Map;

import com.fasterxml.jackson.annotation.JsonProperty;

public class MessageVO implements Serializable {

	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;
	
	@JsonProperty("Type")	
	private String Type;
	@JsonProperty("MessageId")
	private String MessageId;
	@JsonProperty("TopicArn")
	private String TopicArn;
	@JsonProperty("Message")
	private String Message;
	@JsonProperty("Timestamp")
	private String Timestamp;
	@JsonProperty("SignatureVersion")
	private String SignatureVersion;
	@JsonProperty("Signature")
	private String Signature;
	@JsonProperty("SigningCertURL")
	private String SigningCertURL;
	@JsonProperty("UnsubscribeURL")
	private String UnsubscribeURL;
	@JsonProperty("MessageAttributes")
	private Map<String, TypeVO> MessageAttributes;
	@JsonProperty("Subject")
	private String Subject;
	
	


	// Getter Methods 

	public String getType() {
		return Type;
	}

	public String getMessageId() {
		return MessageId;
	}

	public String getTopicArn() {
		return TopicArn;
	}

	public String getMessage() {
		return Message;
	}

	public String getTimestamp() {
		return Timestamp;
	}

	public String getSignatureVersion() {
		return SignatureVersion;
	}

	public String getSignature() {
		return Signature;
	}

	public String getSigningCertURL() {
		return SigningCertURL;
	}

	public String getUnsubscribeURL() {
		return UnsubscribeURL;
	}

	// Setter Methods 

	public void setType(String Type) {
		this.Type = Type;
	}

	public void setMessageId(String MessageId) {
		this.MessageId = MessageId;
	}

	public void setTopicArn(String TopicArn) {
		this.TopicArn = TopicArn;
	}

	public void setMessage(String Message) {
		this.Message = Message;
	}

	public void setTimestamp(String Timestamp) {
		this.Timestamp = Timestamp;
	}

	public void setSignatureVersion(String SignatureVersion) {
		this.SignatureVersion = SignatureVersion;
	}

	public void setSignature(String Signature) {
		this.Signature = Signature;
	}

	public void setSigningCertURL(String SigningCertURL) {
		this.SigningCertURL = SigningCertURL;
	}

	public void setUnsubscribeURL(String UnsubscribeURL) {
		this.UnsubscribeURL = UnsubscribeURL;
	}

	public Map<String, TypeVO> getMessageAttributes() {
		return MessageAttributes;
	}

	public void setMessageAttributes(Map<String, TypeVO> messageAttributes) {
		MessageAttributes = messageAttributes;
	}

	public String getSubject() {
		return Subject;
	}

	public void setSubject(String subject) {
		Subject = subject;
	}

}
