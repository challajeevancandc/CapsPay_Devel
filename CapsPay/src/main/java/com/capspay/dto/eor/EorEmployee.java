package com.capspay.dto.eor;

import java.io.Serializable;

import org.codehaus.jackson.annotate.JsonProperty;

public class EorEmployee implements Serializable {

		private static final long serialVersionUID = 7566433583258245470L;
		@JsonProperty
		private String ssn;
		@JsonProperty
		private Integer w2PaperlessOptIn;
		@JsonProperty
		private Integer userId;
		
		
		public String getSsn() {
			return ssn;
		}
		public void setSsn(String ssn) {
			this.ssn = ssn;
		}
		
		public Integer getUserId() {
			return userId;
		}
		public void setUserId(Integer userId) {
			this.userId = userId;
		}
		public Integer getW2PaperlessOptIn() {
			return w2PaperlessOptIn;
		}
		public void setW2PaperlessOptIn(Integer w2PaperlessOptIn) {
			this.w2PaperlessOptIn = w2PaperlessOptIn;
		}				
}
